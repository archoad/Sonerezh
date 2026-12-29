import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/browser/browser_controller.dart';
import 'src/catalog/catalog_database.dart';
import 'src/library/library_controller.dart';
import 'src/library/library_location.dart';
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
  final library = LibraryController(
    catalog: catalog,
    preferences: SharedPreferencesAsync(),
    location: LibraryLocation.forPlatform(),
    onCatalogChanged: browser.refresh,
  );
  await library.load();

  // audio_service n'existe pas sous Windows : le gestionnaire y fonctionne
  // seul, sans intégration au système.
  final handler = Platform.isWindows
      ? SonerezhAudioHandler()
      : await AudioService.init(
          builder: SonerezhAudioHandler.new,
          config: const AudioServiceConfig(
            androidNotificationChannelId: 'io.archoad.sonerezh.playback',
            androidNotificationChannelName: 'Lecture',
          ),
        );

  final artwork = ArtworkCache();
  final artworkDirectory = p.join(
    (await getTemporaryDirectory()).path,
    'artwork',
  );
  final player = PlayerController(
    resolvePath: library.pathOf,
    handler: handler,
    artworkFile: (path) =>
        writeArtworkFile(artworkDirectory, path, artwork.load),
  );

  runApp(
    AppScope(
      library: library,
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
