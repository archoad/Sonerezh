import 'package:audio_service/audio_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/car/media_library.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/player/player_controller.dart';
import 'package:sonerezh/src/tags/track_tags.dart';

void main() {
  late CatalogDatabase db;
  late MediaLibrary library;
  late List<(List<String>, int)> played;

  setUp(() async {
    db = CatalogDatabase(NativeDatabase.memory());
    played = [];
    library = MediaLibrary(
      catalog: db,
      play: (items, start) async =>
          played.add(([for (final i in items) i.row.title ?? ''], start)),
    );
    Future<void> add(
      String id,
      String title, {
      String album = 'Concertos pour clavecin',
      String albumArtist = 'Pinnock',
      List<String> composers = const ['Bach'],
      List<String> genres = const ['Classique Clavecin'],
      bool compilation = false,
      String? sortKey,
    }) => db
        .upsertTrack(
          source: TrackSource.local,
          sourceId: id,
          tags: TrackTags(
            title: title,
            album: album,
            artist: composers.first,
            albumArtist: albumArtist,
            composers: composers,
            genres: genres,
            compilation: compilation,
          ),
        )
        .then((_) {});
    await add('1', 'BWV 1052 - 2 - Adagio');
    await add('2', 'BWV 1052 - 1 - Allegro');
    await add('3', 'BWV 1052 - 3 - Allegro');
    await add(
      '4',
      'Recuerdos de la Alhambra',
      album: 'Divers - Guitare',
      albumArtist: 'Various Artists',
      composers: ['Tarrega'],
      genres: ['Classique Guitare'],
      compilation: true,
    );
    await add(
      '5',
      'Sonate K. 1',
      album: 'Sonates',
      albumArtist: 'Ross',
      composers: ['Scarlatti'],
    );
  });
  tearDown(() => db.close());

  List<String> titles(List<MediaItem> items) => [
    for (final i in items) i.title,
  ];

  test('racine : trois onglets navigables', () async {
    final root = await library.children(AudioService.browsableRootId);
    expect(titles(root), ['Genres', 'Compositeurs', 'Interprètes']);
    expect(root.every((i) => i.playable == false), isTrue);
    expect(await library.children(AudioService.recentRootId), isEmpty);
  });

  test('Genres → Compositeurs → Interprètes → Albums → Morceaux', () async {
    final genres = await library.children(MediaLibrary.genresId);
    expect(titles(genres), ['Classique Clavecin', 'Classique Guitare']);

    final composers = await library.children(genres.first.id);
    expect(titles(composers), ['Bach', 'Scarlatti']);

    final artists = await library.children(composers.first.id);
    expect(titles(artists), ['Pinnock']);

    final albums = await library.children(artists.single.id);
    expect(titles(albums), ['Concertos pour clavecin']);
    expect(albums.single.artist, 'Pinnock');

    final tracks = await library.children(albums.single.id);
    expect(titles(tracks), [
      'BWV 1052 - 1 - Allegro',
      'BWV 1052 - 2 - Adagio',
      'BWV 1052 - 3 - Allegro',
    ]);
    expect(tracks.every((t) => t.playable == true), isTrue);
    expect(tracks.first.artist, 'Bach');

    await library.playFromId(tracks[1].id);
    expect(played.single.$1, titles(tracks));
    expect(played.single.$2, 1);
  });

  test('CarPlay : Compositeurs → albums groupés avec leurs morceaux', () async {
    final car = MediaLibrary(
      catalog: db,
      play: library.play,
      withArtists: false,
    );
    final composers = await car.children(MediaLibrary.composersId);
    expect(titles(composers), ['Bach', 'Scarlatti', 'Tarrega']);
    expect(await car.albumGroups(composers.first.id), isNotNull);

    final groups = (await car.albumGroups(composers.first.id))!;
    expect(titles([for (final g in groups) g.album]), [
      'Concertos pour clavecin',
    ]);
    expect(groups.single.album.artist, 'Pinnock');
    final tracks = groups.single.tracks;
    expect(titles(tracks).first, 'BWV 1052 - 1 - Allegro');

    await car.playFromId(tracks[2].id);
    expect(played.single.$1, titles(tracks));
    expect(played.single.$2, 2);
    expect(await car.albumGroups(MediaLibrary.genresId), isNull);
  });

  test('onglet Interprètes : compilations en tête', () async {
    final artists = await library.children(MediaLibrary.artistsId);
    expect(titles(artists), ['Compilations', 'Pinnock', 'Ross']);
    final albums = await library.children(artists.first.id);
    expect(titles(albums), ['Divers - Guitare']);
    expect(albums.single.artist, 'Compilations');
  });

  test('les noms avec caractères spéciaux survivent à l’identifiant', () async {
    await db.upsertTrack(
      source: TrackSource.local,
      sourceId: '6',
      tags: const TrackTags(
        title: 'Air',
        album: 'Suites & Partitas ?',
        albumArtist: 'Koopman / ABO',
        composers: ['Bach'],
        genres: ['Baroque = 100%'],
      ),
    );
    final genres = await library.children(MediaLibrary.genresId);
    final baroque = genres.firstWhere((g) => g.title == 'Baroque = 100%');
    final artists = await library.children(
      (await library.children(baroque.id)).single.id,
    );
    expect(titles(artists), ['Koopman / ABO']);
    final albums = await library.children(artists.single.id);
    expect(titles(albums), ['Suites & Partitas ?']);
    expect(titles(await library.children(albums.single.id)), ['Air']);
  });

  test('recherche par compositeur, titre ou album', () async {
    expect(titles(await library.search('scarl')), ['Sonate K. 1']);
    expect(titles(await library.search('alhambra')), [
      'Recuerdos de la Alhambra',
    ]);
    expect(await library.search('100%'), isEmpty);
    expect(await library.search('  '), isEmpty);

    final found = await library.search('adagio');
    await library.playFromId(found.single.id);
    expect(played.single.$2, 1);
    expect(played.single.$1, hasLength(3));
  });

  test('recherche vocale : joue l’album du premier résultat', () async {
    await library.playFromSearch('Concertos');
    expect(played.single.$1.first, 'BWV 1052 - 1 - Allegro');
    expect(played.single.$2, 0);
    await library.playFromSearch('introuvable');
    expect(played, hasLength(1));
  });

  test('pochettes des albums et des morceaux par adresse content://', () async {
    await db.upsertTrack(
      source: TrackSource.local,
      sourceId: 'art',
      tags: const TrackTags(
        title: 'Gigue',
        album: 'Suites',
        albumArtist: 'Leonhardt',
        composers: ['Froberger'],
        hasArtwork: true,
      ),
    );
    final asked = <String>[];
    final withArt = MediaLibrary(
      catalog: db,
      play: (_, _) async {},
      artworkUri: (ref) async {
        asked.add(ref);
        return androidArtworkUri(
          Uri.file('/cache/artwork/${stableKey(ref)}.img'),
        );
      },
    );
    final artists = await withArt.children(
      (await withArt.children(MediaLibrary.composersId))
          .firstWhere((c) => c.title == 'Froberger')
          .id,
    );
    final albums = await withArt.children(artists.single.id);
    final uri = albums.single.artUri!;
    expect(uri.scheme, 'content');
    expect(uri.host, androidArtworkAuthority);
    expect(uri.pathSegments.single, '${stableKey('local:art')}.img');
    final tracks = await withArt.children(albums.single.id);
    expect(tracks.single.artUri, uri);
    expect(asked, ['local:art', 'local:art']);

    // Sans pochette dans les tags : pas d'image, pas de demande.
    final others = await withArt.children(
      (await withArt.children(MediaLibrary.artistsId))
          .firstWhere((a) => a.title == 'Ross')
          .id,
    );
    expect(others.single.artUri, isNull);
    expect(asked, hasLength(2));
  });
}
