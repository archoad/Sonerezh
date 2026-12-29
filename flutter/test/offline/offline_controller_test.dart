import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/library/library_controller.dart';
import 'package:sonerezh/src/library/track_locator.dart';
import 'package:sonerezh/src/navidrome/navidrome_controller.dart';
import 'package:sonerezh/src/navidrome/subsonic_client.dart';
import 'package:sonerezh/src/offline/offline_controller.dart';
import 'package:sonerezh/src/tags/track_tags.dart';

import '../support/fake_navidrome.dart';

void main() {
  late Directory dir;
  late CatalogDatabase db;
  late FakeNavidrome server;
  late NavidromeController navidrome;
  late OfflineController offline;
  late TrackLocator locator;
  final excluded = <String>[];

  Future<List<TrackRow>> rows() async => [
    for (final t in await db.tracksFor(const BrowseFilter())) t.row,
  ];

  /// Attend la fin de la file de téléchargement.
  Future<void> settle() async {
    while (offline.pendingCount > 0) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    dir = Directory.systemTemp.createTempSync('offline_');
    db = CatalogDatabase(NativeDatabase.memory());
    server = FakeNavidrome();
    server.songs.addAll([
      navidromeSong('s1', title: 'Toccata'),
      navidromeSong('s2', title: 'Fugue', coverArt: 'mf-2'),
    ]);
    final store = _MemoryStore()
      ..saved = SubsonicCredentials(
        server: Uri.parse('https://music.example.org'),
        apiKey: 'cle-valide',
      );
    navidrome = NavidromeController(
      catalog: db,
      store: store,
      clientFactory: (c) => SubsonicClient(c, httpClient: server.httpClient),
    );
    excluded.clear();
    offline = OfflineController(
      catalog: db,
      navidrome: navidrome,
      directory: Directory('${dir.path}/offline'),
      preferences: SharedPreferencesAsync(),
      excludeFromBackup: (path) async => excluded.add(path),
    );
    navidrome.removeOfflineFiles = offline.deleteFiles;
    await navidrome.load();
    await offline.load();
    await navidrome.sync();
    locator = TrackLocator(
      library: LibraryController(
        catalog: db,
        preferences: SharedPreferencesAsync(),
      ),
      navidrome: navidrome,
      offline: offline,
    );
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  test('télécharge un album : fichiers, pochettes, lecture locale', () async {
    offline.download(await rows());
    await settle();
    expect(offline.error, isNull);

    final saved = await rows();
    expect(saved.every((r) => r.offlineFile != null), isTrue);
    for (final row in saved) {
      final file = offline.fileOf(row.offlineFile!);
      expect(file.lengthSync(), 1000);
      expect(row.offlineFile, endsWith('.mp3'));
      expect(locator.audioUri(row), Uri.file(file.path));
    }
    expect(offline.artworkOf('mf-2').readAsBytesSync(), [1, 2, 3]);
    expect(await locator.loadArtwork('navidrome:mf-2'), [1, 2, 3]);
    expect(excluded, [offline.directory.path]);
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.part')),
      isEmpty,
    );
    expect((await offline.usage()).files, 2);
  });

  test('mode hors ligne : seuls le local et le téléchargé restent', () async {
    final all = await rows();
    offline.download([all.firstWhere((r) => r.title == 'Fugue')]);
    await settle();
    await db.upsertTrack(
      source: TrackSource.local,
      sourceId: 'a.mp3',
      tags: const TrackTags(title: 'Prélude', album: 'Préludes'),
    );

    await offline.setEnabled(true);
    expect((await rows()).map((r) => r.title), ['Prélude', 'Fugue']);
    final toccata = all.firstWhere((r) => r.title == 'Toccata');
    expect(locator.audioUri(toccata), isNull);
    expect(await locator.loadArtwork('navidrome:mf-1'), isNull);

    // Préférence mémorisée d'un lancement à l'autre.
    final other = CatalogDatabase(NativeDatabase.memory());
    final again = OfflineController(
      catalog: other,
      navidrome: navidrome,
      directory: offline.directory,
      preferences: SharedPreferencesAsync(),
    );
    await again.load();
    expect(again.enabled, isTrue);
    expect(other.streamingHidden, isTrue);
    await other.close();

    await offline.setEnabled(false);
    expect(await rows(), hasLength(3));
  });

  test('retrait d\'un album, puis de tout', () async {
    offline.download(await rows());
    await settle();
    final saved = await rows();
    final file = offline.fileOf(saved.first.offlineFile!);

    await offline.remove([saved.first]);
    expect(file.existsSync(), isFalse);
    expect((await rows()).first.offlineFile, isNull);

    await offline.removeAll();
    expect((await rows()).every((r) => r.offlineFile == null), isTrue);
    expect((await offline.usage()).files, 0);
  });

  test('morceau retiré du serveur : son fichier aussi', () async {
    offline.download(await rows());
    await settle();
    final fugue = (await rows()).firstWhere((r) => r.title == 'Fugue');
    final file = offline.fileOf(fugue.offlineFile!);

    server.songs.removeWhere((s) => s['id'] == 's2');
    await navidrome.sync();
    expect(file.existsSync(), isFalse);
  });

  test('refus du serveur : erreur, aucun fichier audio', () async {
    server.downloadsRefused = true;
    offline.download(await rows());
    await settle();
    expect(offline.error, contains('refusé'));
    expect((await rows()).every((r) => r.offlineFile == null), isTrue);
    final audio = offline.directory.listSync().whereType<File>().toList();
    expect(audio, isEmpty);
  });

  test('pas de téléchargement en mode hors ligne', () async {
    await offline.setEnabled(true);
    final all = [
      for (final t in await db.tracksFor(const BrowseFilter())) t.row,
    ];
    offline.download(all);
    expect(offline.pendingCount, 0);
  });
}

class _MemoryStore implements NavidromeStore {
  SubsonicCredentials? saved;

  @override
  Future<SubsonicCredentials?> read() async => saved;

  @override
  Future<void> write(SubsonicCredentials credentials) async =>
      saved = credentials;

  @override
  Future<void> clear() async => saved = null;
}
