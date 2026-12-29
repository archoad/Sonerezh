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

void main() {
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
      resolveUri: (_) => null,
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
          ),
        );
      }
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

    expect(find.text('Tous les genres'), findsOneWidget);
    await tap('Classique Orgue');
    expect(find.text('Bach'), findsOneWidget);
    await tap('Bach');
    expect(find.text('Alain'), findsOneWidget);
    await tap('Alain');
    expect(find.text('Toccatas'), findsOneWidget);
    expect(find.text('Alain · 3 min'), findsOneWidget);
    await tap('Toccatas');
    expect(find.text('2 morceaux, 3 min'), findsOneWidget);
    expect(find.text('Fugue'), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);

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
