import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/navidrome/navidrome_controller.dart';
import 'package:sonerezh/src/navidrome/navidrome_sync.dart';
import 'package:sonerezh/src/navidrome/subsonic_client.dart';
import 'package:sonerezh/src/tags/track_tags.dart';

import '../support/fake_navidrome.dart';

void main() {
  late CatalogDatabase db;
  late FakeNavidrome server;

  setUp(() {
    db = CatalogDatabase(NativeDatabase.memory());
    server = FakeNavidrome();
  });

  tearDown(() => db.close());

  test('tags OpenSubsonic : compositeurs, genres, valeurs inconnues', () {
    final tags = NavidromeSync.tagsFromSong(
      navidromeSong(
        's1',
        title: 'Toccata',
        albumArtist: null,
        composers: const ['Bach', 'Vivaldi'],
        genres: const [],
        track: 0,
      ),
    );
    expect(tags.composers, ['Bach', 'Vivaldi']);
    expect(tags.genres, isEmpty);
    // « [Unknown Artist] » est la valeur de remplacement de Navidrome.
    expect(tags.albumArtist, isNull);
    expect(tags.trackNumber, isNull);
    expect(tags.durationMs, 120000);
    expect(tags.format, 'mp3');
    expect(tags.bitrateKbps, 320);
    expect(tags.hasArtwork, isTrue);
  });

  test('synchronise par pages, compilations, puis retire l\'absent', () async {
    server.albums.addAll([
      {'id': 'al-1', 'name': 'Toccatas'},
      {'id': 'al-2', 'name': 'Divers - Harpe', 'isCompilation': true},
    ]);
    server.songs.addAll([
      navidromeSong('s1', title: 'Toccata', duration: 60),
      navidromeSong('s2', title: 'Fugue', duration: 90),
      navidromeSong(
        's3',
        title: 'Follets',
        album: 'Divers - Harpe',
        albumId: 'al-2',
        albumArtist: 'Various Artists',
        composers: const ['Alphonse Hasselmans'],
        genres: const ['Classique Harpe'],
      ),
    ]);

    final sync = NavidromeSync(db, server.client(), pageSize: 2);
    final report = await sync.sync();
    expect(report.songs, 3);
    expect(report.albums, 2);
    expect(await db.genres(), ['Classique Harpe', 'Classique Orgue']);
    expect(await db.artists(), [
      const CompilationsArtist(),
      const NamedArtist('Marie-Claire Alain'),
    ]);
    final albums = await db.albums();
    final toccatas = albums.firstWhere((a) => a.title == 'Toccatas');
    expect(toccatas.durationMs, 150000);
    expect(toccatas.artworkRef, 'navidrome:mf-1');

    server.songs.removeAt(1);
    final second = await sync.sync();
    expect(second.removed, 1);
    final tracks = await db.tracksFor(const BrowseFilter());
    expect(tracks.map((t) => t.row.title), ['Follets', 'Toccata']);
  });

  group('retraits massifs', () {
    List<Map<String, dynamic>> songs(String prefix, int count) => [
      for (var i = 0; i < count; i++)
        navidromeSong('$prefix$i', title: 'Pièce $prefix$i'),
    ];

    test('identifiants renouvelés : pas de confirmation', () async {
      server.songs.addAll(songs('a', 20));
      final sync = NavidromeSync(db, server.client());
      await sync.sync();
      // Réorganisation côté serveur : autant d'ajouts que de retraits.
      server.songs
        ..clear()
        ..addAll(songs('b', 20));
      final report = await sync.sync();
      expect(report.removed, 20);
      expect(await db.tracksFor(const BrowseFilter()), hasLength(20));
    });

    test('serveur presque vide : ajouts écrits, retraits confirmés', () async {
      server.songs.addAll(songs('a', 20));
      final sync = NavidromeSync(db, server.client());
      await sync.sync();
      server.songs
        ..clear()
        ..addAll(songs('b', 3));
      late RemovalConfirmation pending;
      try {
        await sync.sync();
        fail('confirmation attendue');
      } on RemovalConfirmation catch (e) {
        pending = e;
      }
      expect(pending.ids, hasLength(20));
      expect(await db.tracksFor(const BrowseFilter()), hasLength(23));

      final report = await sync.sync(confirmedRemovals: pending.ids);
      expect(report.removed, 20);
      expect(await db.tracksFor(const BrowseFilter()), hasLength(3));
    });

    test('peu de retraits : pas de confirmation', () async {
      server.songs.addAll(songs('a', 5));
      final sync = NavidromeSync(db, server.client());
      await sync.sync();
      server.songs.clear();
      expect((await sync.sync()).removed, 5);
    });
  });

  test('doublons d\'une page à l\'autre : ignorés', () async {
    server.albums.addAll([
      {'id': 'al-1', 'name': 'Toccatas'},
      {'id': 'al-1', 'name': 'Toccatas'},
    ]);
    server.songs.addAll([
      navidromeSong('s1', title: 'Toccata'),
      navidromeSong('s2', title: 'Fugue'),
      navidromeSong('s1', title: 'Toccata'),
    ]);
    final report = await NavidromeSync(db, server.client(), pageSize: 2).sync();
    expect(report.songs, 2);
    expect(report.albums, 1);
  });

  test('morceau présent en local et sur le serveur : le local seul', () async {
    server.songs.addAll([
      navidromeSong('s1', title: 'Toccata', duration: 60),
      navidromeSong('s2', title: 'Fugue', duration: 90),
    ]);
    await NavidromeSync(db, server.client()).sync();
    await db.upsertTrack(
      source: TrackSource.local,
      sourceId: 'Bach/toccata.mp3',
      tags: const TrackTags(
        title: 'toccata ',
        album: 'Toccatas',
        albumArtist: 'Marie-Claire Alain',
        composers: ['Jean Sébastien Bach'],
        genres: ['Classique Orgue'],
        durationMs: 61000,
      ),
    );

    final tracks = await db.tracksFor(const BrowseFilter());
    expect(tracks, hasLength(2));
    expect(
      tracks.map((t) => (t.row.source, t.row.title)),
      unorderedEquals([
        (TrackSource.local, 'toccata '),
        (TrackSource.navidrome, 'Fugue'),
      ]),
    );
    expect((await db.albums()).single.durationMs, 151000);
    db.localAvailable = false;
    final remote = await db.tracksFor(const BrowseFilter());
    expect(remote, hasLength(2));
    expect(remote.every((t) => t.row.source == TrackSource.navidrome), isTrue);
  });

  group('contrôleur', () {
    late _MemoryStore store;
    late NavidromeController navidrome;

    setUp(() {
      store = _MemoryStore();
      navidrome = NavidromeController(
        catalog: db,
        store: store,
        clientFactory: (credentials) =>
            SubsonicClient(credentials, httpClient: server.httpClient),
      );
      server.songs.add(navidromeSong('s1', title: 'Toccata'));
    });

    test('clé refusée : rien n\'est conservé', () async {
      expect(await navidrome.connect('music.example.org', 'mauvaise'), isFalse);
      expect(navidrome.error, contains('refusée'));
      expect(navidrome.connected, isFalse);
      expect(store.saved, isNull);
    });

    test('HTTP refusé avant tout appel', () async {
      expect(
        await navidrome.connect('http://music.example.org', 'cle-valide'),
        isFalse,
      );
      expect(server.requests, isEmpty);
    });

    test('connexion, synchronisation, puis déconnexion', () async {
      expect(
        await navidrome.connect('music.example.org', ' cle-valide '),
        isTrue,
      );
      expect(store.saved!.apiKey, 'cle-valide');
      expect(store.saved!.server.toString(), 'https://music.example.org');
      await navidrome.sync();
      expect(await db.sourceIds(TrackSource.navidrome), contains('s1'));

      await navidrome.disconnect();
      expect(store.saved, isNull);
      expect(navidrome.connected, isFalse);
      expect(await db.sourceIds(TrackSource.navidrome), isEmpty);
    });

    test(
      'clé refusée pendant la synchronisation : reconnexion demandée',
      () async {
        store.saved = SubsonicCredentials(
          server: Uri.parse('https://music.example.org'),
          apiKey: 'cle-supprimee',
        );
        expect(navidrome.loaded, isFalse);
        await navidrome.load();
        expect(navidrome.loaded, isTrue);
        await navidrome.sync();
        expect(navidrome.connected, isTrue);
        expect(navidrome.keyRejected, isTrue);

        expect(
          await navidrome.connect('music.example.org', 'cle-valide'),
          isTrue,
        );
        expect(navidrome.keyRejected, isFalse);
        await navidrome.sync();
      },
    );

    test(
      'première exécution : clé d’une installation précédente oubliée',
      () async {
        store.saved = SubsonicCredentials(
          server: Uri.parse('https://music.example.org'),
          apiKey: 'cle-valide',
        );
        await navidrome.load(freshInstall: true);
        expect(navidrome.connected, isFalse);
        expect(store.saved, isNull);
      },
    );

    test(
      'première exécution avec un catalogue Navidrome : clé gardée',
      () async {
        store.saved = SubsonicCredentials(
          server: Uri.parse('https://music.example.org'),
          apiKey: 'cle-valide',
        );
        await navidrome.load();
        await navidrome.sync();
        await navidrome.load(freshInstall: true);
        expect(navidrome.connected, isTrue);
        expect(store.saved, isNotNull);
      },
    );

    test('identifiants mémorisés rechargés au démarrage', () async {
      store.saved = SubsonicCredentials(
        server: Uri.parse('https://music.example.org'),
        apiKey: 'cle-valide',
      );
      await navidrome.load();
      expect(navidrome.connected, isTrue);
      expect(navidrome.server!.host, 'music.example.org');
    });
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
