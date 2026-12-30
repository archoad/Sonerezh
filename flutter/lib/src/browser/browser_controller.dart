import 'package:flutter/foundation.dart';

import '../catalog/catalog_database.dart';

/// État du navigateur en colonnes Genres → Compositeurs → Interprètes → Albums.
///
/// Choisir une entrée remet les colonnes suivantes sur « Tous ».
class BrowserController extends ChangeNotifier {
  BrowserController(this.catalog);

  final CatalogDatabase catalog;

  var _genres = const <String>[];
  var _composers = const <ComposerEntry>[];
  var _artists = const <ArtistFacet>[];
  var _albums = const <AlbumEntry>[];
  var _tracks = const <TrackItem>[];
  String? _genre;
  String? _composer;
  ArtistFacet? _artist;
  String? _albumKey;
  var _generation = 0;

  List<String> get genres => _genres;
  List<ComposerEntry> get composers => _composers;
  List<ArtistFacet> get artists => _artists;
  List<AlbumEntry> get albums => _albums;
  List<TrackItem> get tracks => _tracks;

  /// Sélections ; `null` signifie « Tous ».
  String? get genre => _genre;
  String? get composer => _composer;
  ArtistFacet? get artist => _artist;
  String? get albumKey => _albumKey;
  BrowseFilter get selection => BrowseFilter(
    genre: _genre,
    composer: _composer,
    artist: _artist,
    albumKey: _albumKey,
  );

  /// Recharge toutes les colonnes en conservant les sélections encore valides
  /// (après une analyse).
  Future<void> refresh() => _load(0);

  Future<void> selectGenre(String? genre) {
    _genre = genre;
    _composer = null;
    _artist = null;
    _albumKey = null;
    return _load(1);
  }

  Future<void> selectComposer(String? composer) {
    _composer = composer;
    _artist = null;
    _albumKey = null;
    return _load(2);
  }

  /// Toute la sélection d'un coup, sans état intermédiaire affiché.
  Future<void> select(BrowseFilter filter) {
    _genre = filter.genre;
    _composer = filter.composer;
    _artist = filter.artist;
    _albumKey = filter.albumKey;
    return _load(1);
  }

  Future<void> selectArtist(ArtistFacet? artist) {
    _artist = artist;
    _albumKey = null;
    return _load(3);
  }

  Future<void> selectAlbum(String? albumKey) {
    _albumKey = albumKey;
    return _load(4);
  }

  /// Recharge les colonnes à partir de l'indice [from] (0 = genres), puis la
  /// liste des morceaux. Une requête plus récente annule l'affichage d'une
  /// plus ancienne.
  Future<void> _load(int from) async {
    final generation = ++_generation;
    var genres = _genres;
    var composers = _composers;
    var artists = _artists;
    var albums = _albums;
    var genre = _genre;
    var composer = _composer;
    var artist = _artist;
    var albumKey = _albumKey;

    if (from <= 0) {
      genres = await catalog.genres();
      if (!genres.contains(genre)) genre = null;
    }
    if (from <= 1) {
      composers = await catalog.composers(genre: genre);
      if (!composers.any((c) => c.name == composer)) composer = null;
    }
    if (from <= 2) {
      artists = await catalog.artists(genre: genre, composer: composer);
      if (!artists.contains(artist)) artist = null;
    }
    if (from <= 3) {
      albums = await catalog.albums(
        genre: genre,
        composer: composer,
        artist: artist,
      );
      if (!albums.any((a) => a.key == albumKey)) albumKey = null;
    }
    final tracks = await catalog.tracksFor(
      BrowseFilter(
        genre: genre,
        composer: composer,
        artist: artist,
        albumKey: albumKey,
      ),
    );
    if (generation != _generation) return;

    _genres = genres;
    _composers = composers;
    _artists = artists;
    _albums = albums;
    _tracks = tracks;
    _genre = genre;
    _composer = composer;
    _artist = artist;
    _albumKey = albumKey;
    notifyListeners();
  }
}
