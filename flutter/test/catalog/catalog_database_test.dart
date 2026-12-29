import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/tags/track_tags.dart';

void main() {
  late CatalogDatabase db;

  setUp(() => db = CatalogDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> add(String id, TrackTags tags) =>
      db.upsertTrack(source: TrackSource.local, sourceId: id, tags: tags);

  /// Comme dans la bibliothèque de l'utilisateur : TPE1 porte le compositeur,
  /// TPE2 l'interprète.
  TrackTags track(
    String title, {
    String album = 'Album',
    String? albumArtist = 'Interprète',
    String? artist,
    List<String> composers = const ['Bach'],
    List<String> genres = const ['Classique Orgue'],
    bool compilation = false,
    String? composerSort,
    String? albumSort,
    int? trackNumber,
    bool hasArtwork = false,
  }) => TrackTags(
    title: title,
    album: album,
    artist: artist ?? (composers.isEmpty ? null : composers.first),
    albumArtist: albumArtist,
    composers: composers,
    genres: genres,
    compilation: compilation,
    composerSort: composerSort,
    albumSort: albumSort,
    trackNumber: trackNumber,
    hasArtwork: hasArtwork,
  );

  Future<void> addGuitarCompilation() async {
    for (final (i, c) in ['Tarrega', 'Granados', 'Sor'].indexed) {
      await add(
        'compil$i',
        track(
          'Pièce $i',
          composers: [c],
          album: 'Divers - Guitare',
          albumArtist: 'Various Artists',
          compilation: true,
          genres: ['Classique Guitare'],
        ),
      );
    }
  }

  test('genres triés, « Genre inconnu » en dernier', () async {
    await add('1', track('a', genres: ['Classique Piano Solos']));
    await add('2', track('b', genres: []));
    await add('3', track('c', genres: ['Classique Clavecin']));
    expect(await db.genres(), [
      'Classique Clavecin',
      'Classique Piano Solos',
      unknownTagValue,
    ]);
  });

  group('compositeurs', () {
    test('« Tous les genres » ou filtrés par genre', () async {
      await add('1', track('a', composers: ['Mozart']));
      await add('2', track('b', composers: ['Haydn'], genres: ['Autre']));
      await add('3', track('c', composers: []));
      await addGuitarCompilation();

      List<String> names(List<ComposerEntry> l) => [for (final c in l) c.name];
      expect(names(await db.composers()), [
        'Granados',
        'Haydn',
        'Mozart',
        'Sor',
        'Tarrega',
        unknownTagValue,
      ]);
      expect(names(await db.composers(genre: 'Classique Orgue')), [
        'Mozart',
        unknownTagValue,
      ]);
      // Les compositeurs des compilations figurent dans la colonne.
      expect(names(await db.composers(genre: 'Classique Guitare')), [
        'Granados',
        'Sor',
        'Tarrega',
      ]);
    });

    test('tri sur le nom complet, ou sur la clé TSOC si présente', () async {
      await add('1', track('a', composers: ['Wolfgang Amadeus Mozart']));
      await add('2', track('b', composers: ['Albert Alain']));
      await add(
        '3',
        track('c', composers: ['Jean Sébastien Bach'], composerSort: 'Bach'),
      );
      final names = [for (final c in await db.composers()) c.name];
      expect(names, [
        'Albert Alain',
        'Jean Sébastien Bach', // Trié « Bach ».
        'Wolfgang Amadeus Mozart',
      ]);
    });
  });

  group('artistes', () {
    test('interprète = TPE2, à défaut TPE1 ; compilations en tête', () async {
      await add('1', track('a', albumArtist: 'Marie-Claire Alain'));
      await add('2', track('b', albumArtist: null, artist: 'Ton Koopman'));
      await addGuitarCompilation();

      final artists = await db.artists();
      expect(artists, [
        const CompilationsArtist(),
        const NamedArtist('Marie-Claire Alain'),
        const NamedArtist('Ton Koopman'),
      ]);
    });

    test('artiste inconnu en dernier', () async {
      await add('1', track('a', albumArtist: null, composers: []));
      await add('2', track('b', albumArtist: 'Alain'));
      expect(await db.artists(), [
        const NamedArtist('Alain'),
        const NamedArtist(unknownTagValue),
      ]);
    });

    test('filtrés par genre et compositeur', () async {
      await add('1', track('a', albumArtist: 'Alain', composers: ['Bach']));
      await add(
        '2',
        track('b', albumArtist: 'Koopman', composers: ['Buxtehude']),
      );
      await addGuitarCompilation();

      expect(await db.artists(composer: 'Bach'), [const NamedArtist('Alain')]);
      expect(await db.artists(genre: 'Classique Guitare'), [
        const CompilationsArtist(),
      ]);
      expect(await db.artists(genre: 'Classique Guitare', composer: 'Sor'), [
        const CompilationsArtist(),
      ]);
      expect(
        await db.artists(genre: 'Classique Orgue', composer: 'Sor'),
        isEmpty,
      );
    });
  });

  group('albums', () {
    test('identité titre + artiste de l’album, tri sur TSOA', () async {
      await add('1', track('a', album: 'Toccatas', albumArtist: 'Alain'));
      await add('2', track('b', album: 'Toccatas', albumArtist: 'Alain'));
      await add('3', track('c', album: 'Toccatas', albumArtist: 'Koopman'));
      await add(
        '4',
        track('d', album: 'Le Clavier', albumSort: 'Clavier', hasArtwork: true),
      );

      final albums = await db.albums();
      expect(albums.map((a) => (a.title, a.albumArtist)), [
        ('Le Clavier', 'Interprète'),
        ('Toccatas', 'Alain'),
        ('Toccatas', 'Koopman'),
      ]);
      expect(albums.first.artworkSourceId, '4');
      expect(albums[1].artworkSourceId, isNull);
    });

    test('filtrés par artiste, ou par « Compilations »', () async {
      await add('1', track('a', album: 'Toccatas', albumArtist: 'Alain'));
      await add('2', track('b', album: 'Chorals', albumArtist: 'Koopman'));
      await addGuitarCompilation();

      final alain = await db.albums(artist: const NamedArtist('Alain'));
      expect(alain.map((a) => a.title), ['Toccatas']);

      final compilations = await db.albums(artist: const CompilationsArtist());
      expect(compilations.single.title, 'Divers - Guitare');
      expect(compilations.single.compilation, isTrue);
    });

    test('une compilation reste un seul album sous un compositeur', () async {
      await addGuitarCompilation();
      final albums = await db.albums(composer: 'Tarrega');
      expect(albums.single.title, 'Divers - Guitare');
    });
  });

  group('morceaux', () {
    test(
      'ordre : album, numéro de piste, puis ordre naturel du titre',
      () async {
        await add('1', track('Mouvement - 10', album: 'B'));
        await add('2', track('Mouvement - 2', album: 'B'));
        await add('3', track('Ouverture', album: 'B', trackNumber: 1));
        await add('4', track('Prélude', album: 'A'));
        final titles = [
          for (final t in await db.tracksFor(const BrowseFilter())) t.row.title,
        ];
        expect(titles, [
          'Prélude',
          'Ouverture',
          'Mouvement - 2',
          'Mouvement - 10',
        ]);
      },
    );

    test('la sélection filtre les pistes d’une compilation', () async {
      await addGuitarCompilation();
      final key = (await db.albums(artist: const CompilationsArtist()))
          .single
          .key;

      final all = await db.tracksFor(BrowseFilter(albumKey: key));
      expect(all, hasLength(3));

      final tarrega = await db.tracksFor(
        BrowseFilter(composer: 'Tarrega', albumKey: key),
      );
      expect(tarrega.map((t) => t.row.title), ['Pièce 0']);
      expect(tarrega.single.composers, 'Tarrega');
    });

    test('genre + compositeur + artiste combinés', () async {
      await add('1', track('a', albumArtist: 'Alain', composers: ['Bach']));
      await add(
        '2',
        track('b', albumArtist: 'Alain', composers: ['Buxtehude']),
      );
      await add(
        '3',
        track(
          'c',
          albumArtist: 'Alain',
          composers: ['Bach'],
          genres: ['Autre'],
        ),
      );
      final rows = await db.tracksFor(
        const BrowseFilter(
          genre: 'Classique Orgue',
          composer: 'Bach',
          artist: NamedArtist('Alain'),
        ),
      );
      expect(rows.map((t) => t.row.title), ['a']);
    });
  });

  test('upsert remplace les genres et compositeurs', () async {
    final id = await add('1', track('a', composers: ['Bach']));
    final again = await add(
      '1',
      track('a', composers: ['Haendel'], genres: ['Baroque']),
    );
    expect(again, id);
    expect(await db.genres(), ['Baroque']);
    expect([for (final c in await db.composers()) c.name], ['Haendel']);
  });

  test('suppression en cascade', () async {
    final id = await add('1', track('a'));
    await add('2', track('b', genres: ['Autre']));
    await db.deleteTracks([id]);
    expect(await db.genres(), ['Autre']);
    expect(await db.localFileStates(), contains('2'));
  });
}
