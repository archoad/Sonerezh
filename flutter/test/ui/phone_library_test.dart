import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sonerezh/src/browser/browser_controller.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/library/library_controller.dart';
import 'package:sonerezh/src/navidrome/navidrome_controller.dart';
import 'package:sonerezh/src/navidrome/subsonic_client.dart';
import 'package:sonerezh/src/offline/offline_controller.dart';
import 'package:sonerezh/src/player/audio_handler.dart';
import 'package:sonerezh/src/player/player_controller.dart';
import 'package:sonerezh/src/tags/track_tags.dart';
import 'package:sonerezh/src/ui/app_scope.dart';
import 'package:sonerezh/src/ui/artwork_cache.dart';
import 'package:sonerezh/src/ui/phone/phone_library.dart';
import 'package:sonerezh/src/ui/library_page.dart';
import 'package:sonerezh/src/ui/strings.dart';

import '../support/fake_navidrome.dart';

void main() {
  testWidgets(
    'Navidrome vide : réglages accessibles et nouvelle synchronisation',
    (tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final db = CatalogDatabase(NativeDatabase.memory());
      final browser = BrowserController(db);
      final server = FakeNavidrome();
      final navidrome = NavidromeController(
        catalog: db,
        store: _NoStore(),
        clientFactory: (_) => server.client(),
      );
      final folder = Directory.systemTemp.createTempSync('empty_library_');
      addTearDown(() => folder.deleteSync(recursive: true));
      final offline = OfflineController(
        catalog: db,
        navidrome: navidrome,
        directory: folder,
        preferences: SharedPreferencesAsync(),
      );
      await tester.runAsync(() async {
        await navidrome.load();
        await navidrome.connect('music.example.org', server.apiKey);
        await navidrome.sync();
        await browser.refresh();
      });
      final player = PlayerController(
        resolveUri: (_, {verify = true}) => null,
        handler: SonerezhAudioHandler(),
      );
      await tester.pumpWidget(
        AppScope(
          browser: browser,
          library: LibraryController(
            catalog: db,
            preferences: SharedPreferencesAsync(),
          ),
          navidrome: navidrome,
          offline: offline,
          player: player,
          artwork: ArtworkCache((_) async => null),
          child: const MaterialApp(home: LibraryPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(S.emptyServer), findsOneWidget);
      expect(find.text(S.navidrome), findsOneWidget);
      server.requests.clear();
      await tester.runAsync(() async {
        await tester.tap(find.text(S.rescan));
        await navidrome.sync();
      });
      await tester.pumpAndSettle();
      expect(server.requests.any((r) => r.path.endsWith('search3')), isTrue);
      await tester.tap(find.text(S.navidrome));
      await tester.pumpAndSettle();
      expect(find.text(S.navidromeDisconnect), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    },
  );

  testWidgets('navigation téléphone : genre → compositeurs → … → album', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final db = CatalogDatabase(NativeDatabase.memory());
    final browser = BrowserController(db);
    final library = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
    );
    final navidrome = NavidromeController(catalog: db, store: _NoStore());
    final player = PlayerController(
      resolveUri: (_, {verify = true}) => null,
      handler: SonerezhAudioHandler(),
    );
    await tester.runAsync(() async {
      for (final (i, title) in ['Toccata', 'Fugue'].indexed) {
        await db.upsertTrack(
          source: TrackSource.local,
          sourceId: '$i',
          tags: TrackTags(
            title: title,
            genres: const ['Classique Orgue'],
            composers: const ['Bach'],
            albumArtist: 'Alain',
            album: 'Toccatas',
            durationMs: 60000 * (i + 1),
            format: 'mp3',
            bitrateKbps: 320,
          ),
        );
      }
      await db.upsertTrack(
        source: TrackSource.local,
        sourceId: 'harpe',
        tags: const TrackTags(
          title: 'Follets',
          genres: ['Classique Harpe'],
          album: 'Divers',
        ),
      );
      await browser.refresh();
    });

    await tester.pumpWidget(
      AppScope(
        library: library,
        navidrome: navidrome,
        offline: OfflineController(
          catalog: db,
          navidrome: navidrome,
          directory: Directory.systemTemp,
          preferences: SharedPreferencesAsync(),
        ),
        browser: browser,
        player: player,
        artwork: ArtworkCache((_) async => null),
        child: const MaterialApp(home: Scaffold(body: PhoneLibrary())),
      ),
    );

    Future<void> tap(String text) async {
      await tester.runAsync(() async {
        await tester.tap(find.text(text).last);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
    }

    expect(find.text('Tous les genres'), findsNothing);
    expect(find.byTooltip('Lire Classique Orgue'), findsOneWidget);

    // Tri décroissant, puis cartes ; les deux choix sont mémorisés.
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Classique Harpe'), lessThan(top('Classique Orgue')));
    await tester.tap(find.byTooltip('Trier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nom, de Z à A'));
    await tester.pumpAndSettle();
    expect(top('Classique Orgue'), lessThan(top('Classique Harpe')));
    await tester.tap(find.byTooltip('Afficher en cartes'));
    await tester.pumpAndSettle();
    expect(find.byType(SliverGrid), findsOneWidget);
    expect(find.byTooltip('Lire Classique Orgue'), findsOneWidget);
    final preferences = SharedPreferencesAsync();
    expect(await preferences.getBool('genres.cards'), isTrue);
    expect(await preferences.getBool('genres.descending'), isTrue);

    // Recherche sans accents ni casse, puis ouverture d'un album.
    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    Future<void> search(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    await search('zzz');
    expect(find.text('Aucun résultat'), findsOneWidget);
    await search('toccatàs');
    await tap('Toccatas');
    expect(find.text('MP3 320kbps'), findsNWidgets(2));
    await tester.tap(find.byType(BackButtonIcon));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap('Classique Orgue');
    expect(find.text('Bach'), findsOneWidget);
    expect(find.byTooltip('Lire Bach'), findsOneWidget);
    expect(find.byTooltip('Lire Tous les compositeurs'), findsOneWidget);
    expect(
      find.byTooltip(
        'Lire Tous les compositeurs, albums dans un ordre aléatoire',
      ),
      findsOneWidget,
    );
    // Affichage propre à cette page : liste, malgré les cartes des genres.
    expect(find.byTooltip('Afficher en cartes'), findsOneWidget);

    // La recherche se limite au genre ouvert.
    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    expect(find.text('Dans Classique Orgue'), findsOneWidget);
    await search('follets');
    expect(find.text('Aucun résultat'), findsOneWidget);
    await search('harpe');
    expect(find.text('Aucun résultat'), findsOneWidget);
    await search('bach');
    expect(find.text('Compositeurs'), findsOneWidget);
    expect(find.text('Morceaux'), findsOneWidget);
    // Ouvrir un interprète garde le genre ; au retour, la page retrouve
    // sa sélection.
    await search('alain');
    await tap('Alain');
    expect(browser.genre, 'Classique Orgue');
    expect(browser.artist, const NamedArtist('Alain'));
    expect(find.text('Tous les albums'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(browser.genre, 'Classique Orgue');
    expect(browser.artist, isNull);
    expect(find.text('Bach'), findsOneWidget);
    await tap('Bach');
    expect(find.text('Alain'), findsOneWidget);
    expect(find.text('Tous les interprètes'), findsOneWidget);
    expect(find.byTooltip('Lire Alain'), findsOneWidget);
    await tap('Alain');
    expect(find.text('Toccatas'), findsOneWidget);
    expect(find.text('Alain · 3 min'), findsOneWidget);
    expect(find.byTooltip('Lire Toccatas'), findsOneWidget);
    expect(
      find.byTooltip('Lire Toccatas dans un ordre aléatoire'),
      findsOneWidget,
    );
    expect(find.byTooltip('Trier'), findsOneWidget);
    await tester.tap(find.byTooltip('Afficher en cartes'));
    await tester.pumpAndSettle();
    expect(find.byType(SliverGrid), findsOneWidget);
    expect(find.text('Alain · 3 min'), findsOneWidget);
    expect(await preferences.getBool('albums.cards'), isTrue);
    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    expect(find.text('Dans Classique Orgue › Bach › Alain'), findsOneWidget);
    await search('fugue');
    expect(find.text('Albums'), findsNothing);
    expect(find.text('Fugue'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    await tap('Toccatas');
    // Ligne de l'album : durée totale et nombre de morceaux.
    expect(find.text('3:00'), findsOneWidget);
    // « 2 » morceaux, et le numéro du second.
    expect(find.text('2'), findsNWidgets(2));
    expect(find.text('Fugue'), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);
    expect(find.text('MP3 320kbps'), findsNWidgets(2));

    // Les boutons d’un album distant doivent passer à la ligne
    // même avec le texte agrandi sur les petits écrans.
    await tester.runAsync(() async {
      for (final i in [0, 1]) {
        await db.upsertTrack(
          source: TrackSource.navidrome,
          sourceId: 's$i',
          tags: TrackTags(
            title: 'Piste $i',
            genres: const ['Classique Orgue'],
            composers: const ['Bach'],
            albumArtist: 'Alain',
            album: 'Toccatas',
            durationMs: 2250000,
          ),
        );
      }
      await db.deleteSource(TrackSource.local);
      await browser.refresh();
    });
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final width in [320.0, 360.0, 375.0, 390.0, 430.0]) {
      tester.view.physicalSize = Size(width, 844);
      for (final scale in [1.0, 1.3, 1.5]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        // Les titres défilants peuvent animer la page indéfiniment.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('1:15:00'), findsOneWidget);
        expect(find.byIcon(Icons.download_outlined), findsOneWidget);
      }
    }
    await tester.runAsync(db.close);
  });
}

class _NoStore implements NavidromeStore {
  @override
  Future<SubsonicCredentials?> read() async => null;

  @override
  Future<void> write(SubsonicCredentials credentials) async {}

  @override
  Future<void> clear() async {}
}
