import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/browser/browser_controller.dart';
import 'src/car/carplay_bridge.dart';
import 'src/car/media_library.dart';
import 'src/catalog/catalog_database.dart';
import 'src/library/library_controller.dart';
import 'src/library/library_location.dart';
import 'src/library/track_locator.dart';
import 'src/navidrome/navidrome_controller.dart';
import 'src/offline/offline_controller.dart';
import 'src/player/audio_handler.dart';
import 'src/player/player_controller.dart';
import 'src/ui/app_scope.dart';
import 'src/ui/artwork_cache.dart';
import 'src/ui/library_page.dart';
import 'src/ui/splash_screen.dart';
import 'src/ui/strings.dart';
import 'src/ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final catalog = CatalogDatabase.open();
  final browser = BrowserController(catalog);
  CarPlayBridge? carPlay;
  void catalogChanged() {
    browser.refresh();
    carPlay?.catalogChanged();
  }

  final library = LibraryController(
    catalog: catalog,
    preferences: SharedPreferencesAsync(),
    location: LibraryLocation.forPlatform(),
    onCatalogChanged: catalogChanged,
  );
  final navidrome = NavidromeController(
    catalog: catalog,
    store: const SecureNavidromeStore(),
    onCatalogChanged: catalogChanged,
  );
  final offline = OfflineController(
    catalog: catalog,
    navidrome: navidrome,
    directory: Directory(
      p.join((await getApplicationSupportDirectory()).path, 'offline'),
    ),
    preferences: SharedPreferencesAsync(),
    excludeFromBackup: Platform.isIOS ? _excludeFromBackup : null,
    onCatalogChanged: catalogChanged,
  );

  navidrome.removeOfflineFiles = offline.deleteFiles;
  navidrome.clearDownloads = offline.removeAll;
  await library.load();
  // Sous iOS, la clé attend le déverrouillage du téléphone si CarPlay a
  // lancé l'appli avant : le reste démarre sans elle.
  final preferences = SharedPreferencesAsync();
  final freshInstall = await preferences.getBool(_installedKey) != true;
  if (freshInstall) await preferences.setBool(_installedKey, true);
  final navidromeLoaded = navidrome.load(freshInstall: freshInstall);
  await offline.load();
  final locator = TrackLocator(
    library: library,
    navidrome: navidrome,
    offline: offline,
  );

  // Sous Windows, just_audio_windows lit et audio_service_win alimente les
  // contrôles multimédia du système (SMTC), qui exigent l'identifiant de
  // canal.
  final handler = await AudioService.init(
    builder: SonerezhAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'io.archoad.sonerezh.playback',
      androidNotificationChannelName: 'Lecture',
      androidNotificationIcon: 'drawable/ic_stat_sonerezh',
      androidBrowsableRootExtras: MediaLibrary.rootExtras,
    ),
  );

  final artwork = ArtworkCache(locator.loadArtwork);
  final artworkDirectory = p.join(
    (await getTemporaryDirectory()).path,
    'artwork',
  );
  // Sous Android, le système et Android Auto lisent les pochettes par
  // ArtworkProvider : ils n'ont pas accès aux fichiers de l'appli.
  Future<Uri?> artworkUri(String ref) async {
    final cacheKey = ref.startsWith('navidrome:')
        ? '${navidrome.server}:$ref'
        : '${library.root}:$ref';
    final file = await writeArtworkFile(
      artworkDirectory,
      cacheKey,
      (_) => artwork.load(ref),
    );
    return file != null && Platform.isAndroid ? androidArtworkUri(file) : file;
  }

  final player = PlayerController(
    resolveUri: locator.audioUri,
    handler: handler,
    artworkFile: artworkUri,
  );
  navidrome.onSessionEnding = () async {
    artwork.clear();
    await player.clearRemote();
  };
  offline.onStreamingDisabled = () => player.clearRemote(streamsOnly: true);
  final carLibrary = MediaLibrary(
    catalog: catalog,
    play: player.playQueue,
    artworkUri: Platform.isAndroid || Platform.isIOS ? artworkUri : null,
  );
  handler.library = carLibrary;
  carPlay = Platform.isIOS
      ? CarPlayBridge(
          MediaLibrary(
            catalog: catalog,
            play: player.playQueue,
            artworkUri: artworkUri,
            withArtists: false,
          ),
        )
      : null;
  await carPlay?.start();

  final ready = ValueNotifier(false);
  runApp(
    AppScope(
      library: library,
      navidrome: navidrome,
      offline: offline,
      browser: browser,
      player: player,
      artwork: artwork,
      child: SonerezhApp(ready: ready),
    ),
  );

  // L'écran de démarrage reste affiché pendant la mise à jour, pour que la
  // bibliothèque apparaisse complète ; au-delà du délai (serveur lent ou
  // injoignable), le catalogue existant s'affiche et elle continue.
  Future<void> syncNavidrome() async {
    await navidromeLoaded;
    // En mode hors ligne, aucun appel au serveur.
    if (!offline.enabled) await navidrome.sync();
  }

  try {
    await Future.wait([browser.refresh(), library.scan(), syncNavidrome()])
        .then((_) => browser.refresh())
        .timeout(_startupLimit);
  } on TimeoutException {
    // La mise à jour se termine en arrière-plan.
  } catch (error, stack) {
    // Une erreur imprévue ne doit pas bloquer l'écran de démarrage ni
    // passer inaperçue : elle est signalée, et l'appli s'affiche.
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack, library: 'démarrage'),
    );
  } finally {
    ready.value = true;
  }
}

/// Attente maximale de l'écran de démarrage.
const _startupLimit = Duration(seconds: 10);

const _storage = MethodChannel('io.archoad.sonerezh/storage');

/// Marque posée à la première exécution (voir `NavidromeController.load`).
const _installedKey = 'app.installed';

Future<void> _excludeFromBackup(String path) async {
  // Le contrôleur suspend les téléchargements si l’exclusion échoue.
  await _storage.invokeMethod<void>('excludeFromBackup', path);
}

class SonerezhApp extends StatelessWidget {
  const SonerezhApp({super.key, required this.ready});

  /// Vrai quand la bibliothèque peut s'afficher.
  final ValueListenable<bool> ready;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      theme: sonerezhTheme(Brightness.light),
      home: ValueListenableBuilder(
        valueListenable: ready,
        builder: (_, ready, _) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: ready ? const LibraryPage() : const SplashScreen(),
        ),
      ),
    );
  }
}
