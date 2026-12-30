import 'package:audio_service/audio_service.dart';

import '../catalog/catalog_database.dart';
import '../ui/strings.dart';

/// Lance la lecture d'une liste de morceaux à partir de l'indice donné.
typedef PlayTracks = Future<void> Function(List<TrackItem> items, int start);

/// Arborescence présentée aux écrans de voiture (Android Auto), sur le
/// modèle du navigateur : Genres → Compositeurs → Interprètes → Albums →
/// Morceaux. Chaque onglet de la racine entre dans cette chaîne à son
/// niveau.
///
/// Un identifiant de nœud est une URI relative dont le chemin donne le
/// niveau et les paramètres la sélection : `g` genre, `c` compositeur,
/// `a` artiste (`n:<nom>` ou `comp` pour les compilations), `k` clé
/// d'album, `t` identifiant du morceau.
class MediaLibrary {
  MediaLibrary({
    required this.catalog,
    required this.play,
    this.artworkUri,
    this.withArtists = true,
  });

  final CatalogDatabase catalog;
  final PlayTracks play;

  /// Faux : un compositeur mène directement à ses albums (CarPlay, où
  /// l'onglet Interprètes n'existe pas non plus).
  final bool withArtists;

  /// Adresse lisible par la voiture d'une pochette (`artworkRefOf`) ;
  /// `null` : listes sans pochettes.
  final Future<Uri?> Function(String artworkRef)? artworkUri;

  /// Temps accordé à la préparation des pochettes d'une liste d'albums ;
  /// celles qui arrivent après restent pour la visite suivante.
  static const artworkBudget = Duration(seconds: 3);

  static const genresId = 'genres';
  static const composersId = 'composers';
  static const artistsId = 'artists';

  /// Nombre maximal de résultats d'une recherche.
  static const searchLimit = 50;

  /// Extras de la racine : listes plutôt que grilles, recherche
  /// disponible.
  static const rootExtras = <String, dynamic>{
    'android.media.browse.CONTENT_STYLE_BROWSABLE_HINT': 1,
    'android.media.browse.CONTENT_STYLE_PLAYABLE_HINT': 1,
    'android.media.browse.SEARCH_SUPPORTED': true,
  };

  Future<List<MediaItem>> children(String parentId) async {
    if (parentId == AudioService.browsableRootId) return _root;
    if (parentId == AudioService.recentRootId) return const [];
    final uri = Uri.tryParse(parentId);
    if (uri == null) return const [];
    final p = uri.queryParameters;
    final filter = _filterOf(p);
    switch (uri.path) {
      case genresId:
        return [
          for (final g in await catalog.genres())
            _folder(_id(composersId, {'g': g}), S.genre(g)),
        ];
      case composersId:
        return [
          for (final c in await catalog.composers(genre: filter.genre))
            _folder(
              _id(withArtists ? artistsId : 'albums', {...p, 'c': c.name}),
              S.composer(c.name),
            ),
        ];
      case artistsId:
        return [
          for (final a in await catalog.artists(
            genre: filter.genre,
            composer: filter.composer,
          ))
            _folder(_id('albums', {...p, 'a': _artistParam(a)}), S.artist(a)),
        ];
      case 'albums':
        return [for (final a in await _albums(p)) a.folder];
      case 'tracks':
        final items = await catalog.tracksFor(filter);
        final art = await _artworks([
          for (final i in items) artworkRefOf(i.row),
        ]);
        return [
          for (final item in items)
            _track(
              _id('track', {...p, 't': '${item.row.id}'}),
              item,
              artUri: art[artworkRefOf(item.row)],
            ),
        ];
    }
    return const [];
  }

  /// Albums d'un nœud `albums` avec leurs morceaux, pour un écran d'un
  /// seul niveau (CarPlay limite la profondeur) ; `null` pour les autres
  /// nœuds.
  Future<List<AlbumGroup>?> albumGroups(String parentId) async {
    final uri = Uri.tryParse(parentId);
    if (uri == null || uri.path != 'albums') return null;
    final p = uri.queryParameters;
    return [
      for (final a in await _albums(p))
        AlbumGroup(a.folder, [
          for (final item in await catalog.tracksFor(
            _filterOf({...p, 'k': a.key}),
          ))
            _track(
              _id('track', {...p, 'k': a.key, 't': '${item.row.id}'}),
              item,
            ),
        ]),
    ];
  }

  Future<List<({String key, MediaItem folder})>> _albums(
    Map<String, String> p,
  ) async {
    final filter = _filterOf(p);
    final albums = await catalog.albums(
      genre: filter.genre,
      composer: filter.composer,
      artist: filter.artist,
    );
    final art = await _artworks([for (final a in albums) a.artworkRef]);
    return [
      for (final album in albums)
        (
          key: album.key,
          folder: _folder(
            _id('tracks', {...p, 'k': album.key}),
            S.album(album.title),
            subtitle: album.compilation
                ? S.compilations
                : album.albumArtist ?? S.unknownArtist,
            artUri: art[album.artworkRef],
          ),
        ),
    ];
  }

  /// Joue l'album (ou la sélection) d'un morceau choisi dans la liste, à
  /// partir de ce morceau.
  Future<void> playFromId(String mediaId) async {
    final uri = Uri.tryParse(mediaId);
    if (uri == null) return;
    final p = uri.queryParameters;
    final id = int.tryParse(p['t'] ?? '');
    if (uri.path == 'search') {
      return _playFound(p['q'] ?? '', id);
    }
    if (uri.path != 'track' || id == null) return;
    final items = await catalog.tracksFor(_filterOf(p));
    final start = items.indexWhere((i) => i.row.id == id);
    if (start >= 0) await play(items, start);
  }

  /// Morceaux dont le titre, l'album, l'interprète ou un compositeur
  /// contient [query].
  Future<List<MediaItem>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final found = await catalog.search(q, limit: searchLimit);
    final art = await _artworks([for (final i in found) artworkRefOf(i.row)]);
    return [
      for (final item in found)
        _track(
          _id('search', {'q': q, 't': '${item.row.id}'}),
          item,
          artUri: art[artworkRefOf(item.row)],
        ),
    ];
  }

  /// Recherche vocale (« Joue Bach sur Sonerezh ») : joue l'album du
  /// premier résultat.
  Future<void> playFromSearch(String query) => _playFound(query.trim(), null);

  Future<void> _playFound(String query, int? id) async {
    if (query.isEmpty) return;
    final found = await catalog.search(query, limit: searchLimit);
    if (found.isEmpty) return;
    final chosen = id == null
        ? found.first
        : found.firstWhere((i) => i.row.id == id, orElse: () => found.first);
    final album = await catalog.tracksFor(
      BrowseFilter(albumKey: chosen.row.albumKey),
    );
    final start = album.indexWhere((i) => i.row.id == chosen.row.id);
    if (start >= 0) await play(album, start);
  }

  static List<MediaItem> get _root => [
    _folder(genresId, S.genres),
    _folder(composersId, S.composers),
    _folder(artistsId, S.artists),
  ];

  static String _id(String level, Map<String, String> params) => Uri(
    path: level,
    queryParameters: params.isEmpty ? null : params,
  ).toString();

  static BrowseFilter _filterOf(Map<String, String> p) => BrowseFilter(
    genre: p['g'],
    composer: p['c'],
    artist: _artistOf(p['a']),
    albumKey: p['k'],
  );

  static String _artistParam(ArtistFacet a) => switch (a) {
    CompilationsArtist() => 'comp',
    NamedArtist(:final name) => 'n:$name',
  };

  static ArtistFacet? _artistOf(String? value) {
    if (value == null) return null;
    if (value == 'comp') return const CompilationsArtist();
    if (value.startsWith('n:')) return NamedArtist(value.substring(2));
    return null;
  }

  /// Prépare les pochettes [refs] (quatre à la fois) dans la limite de
  /// [artworkBudget].
  Future<Map<String, Uri>> _artworks(Iterable<String?> refs) async {
    final load = artworkUri;
    final result = <String, Uri>{};
    if (load == null) return result;
    final pending = {...refs.nonNulls}.toList();
    Future<void> worker() async {
      while (pending.isNotEmpty) {
        final ref = pending.removeLast();
        try {
          final uri = await load(ref);
          if (uri != null) result[ref] = uri;
        } on Object {
          // Pochette illisible : l'élément reste sans image.
        }
      }
    }

    await Future.wait([for (var i = 0; i < 4; i++) worker()])
        .timeout(artworkBudget, onTimeout: () => const []);
    return Map.of(result);
  }

  static MediaItem _folder(
    String id,
    String title, {
    String? subtitle,
    Uri? artUri,
  }) => MediaItem(
    id: id,
    title: title,
    artist: subtitle,
    artUri: artUri,
    playable: false,
  );

  static MediaItem _track(String id, TrackItem item, {Uri? artUri}) {
    final row = item.row;
    final ms = row.durationMs;
    return MediaItem(
      id: id,
      title: row.title ?? S.untitled,
      artist: S.composer(item.composers),
      album: S.album(row.album),
      duration: ms == null ? null : Duration(milliseconds: ms),
      artUri: artUri,
      playable: true,
    );
  }
}

/// Un album ([album], non jouable) et ses morceaux.
class AlbumGroup {
  const AlbumGroup(this.album, this.tracks);

  final MediaItem album;
  final List<MediaItem> tracks;
}
