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
import 'package:sonerezh/src/ui/desktop/browser_columns.dart';

void main() {
  testWidgets('colonnes : « Tous », libellés inconnus, filtre au clic', (
    tester,
  ) async {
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
      await db.upsertTrack(
        source: TrackSource.local,
        sourceId: '1',
        tags: const TrackTags(
          genres: ['Classique Orgue'],
          composers: ['Bach'],
          albumArtist: 'Alain',
          album: 'Toccatas',
        ),
      );
      await db.upsertTrack(
        source: TrackSource.local,
        sourceId: '2',
        tags: const TrackTags(album: 'Sans tags'),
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
        child: const MaterialApp(home: Scaffold(body: BrowserColumns())),
      ),
    );

    expect(find.text('Tous (2 genres)'), findsOneWidget);
    expect(find.text('Genre inconnu'), findsOneWidget);
    expect(find.text('Compositeur inconnu'), findsOneWidget);
    expect(find.text('Tous (2 albums)'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Classique Orgue'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();

    expect(browser.genre, 'Classique Orgue');
    expect(find.text('Tous (1 compositeur)'), findsOneWidget);
    expect(find.text('Compositeur inconnu'), findsNothing);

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
