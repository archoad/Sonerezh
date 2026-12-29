import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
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
  await library.load();
  await navidrome.load();
  await offline.load();
  final locator = TrackLocator(
    library: library,
    navidrome: navidrome,
    offline: offline,
  );

  // audio_service n'existe pas sous Windows : le gestionnaire y fonctionne
  // seul, sans intégration au système.
  final handler = Platform.isWindows
      ? SonerezhAudioHandler()
      : await AudioService.init(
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
    final file = await writeArtworkFile(artworkDirectory, ref, artwork.load);
    return file != null && Platform.isAndroid ? androidArtworkUri(file) : file;
  }

  final player = PlayerController(
    resolveUri: locator.audioUri,
    handler: handler,
    artworkFile: artworkUri,
  );
  final carLibrary = MediaLibrary(
    catalog: catalog,
    play: player.playQueue,
    artworkUri: Platform.isAndroid || Platform.isIOS ? artworkUri : null,
  );
  handler.library = carLibrary;
  carPlay = Platform.isIOS ? CarPlayBridge(carLibrary) : null;
  await carPlay?.start();

  runApp(
    AppScope(
      library: library,
      navidrome: navidrome,
      offline: offline,
      browser: browser,
      player: player,
      artwork: artwork,
      child: const SonerezhApp(),
    ),
  );

  // Le catalogue existant s'affiche tout de suite ; l'analyse incrémentale
  // le met à jour ensuite.
  await browser.refresh();
  unawaited(library.scan());
  // En mode hors ligne, aucun appel au serveur.
  if (!offline.enabled) unawaited(navidrome.sync());
}

const _storage = MethodChannel('io.archoad.sonerezh/storage');

Future<void> _excludeFromBackup(String path) async {
  try {
    await _storage.invokeMethod<void>('excludeFromBackup', path);
  } on PlatformException {
    // Sans exclusion, les téléchargements partent dans la sauvegarde iCloud.
  }
}

class SonerezhApp extends StatelessWidget {
  const SonerezhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      theme: sonerezhTheme(Brightness.light),
      darkTheme: sonerezhTheme(Brightness.dark),
      home: const LibraryPage(),
    );
  }
}
