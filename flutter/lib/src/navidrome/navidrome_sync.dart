import '../catalog/catalog_database.dart';
import '../tags/track_tags.dart';
import 'subsonic_client.dart';

/// Bilan d'une synchronisation.
class SyncReport {
  int albums = 0;
  int songs = 0;
  int removed = 0;
}

/// Recopie dans le catalogue les morceaux d'un serveur Navidrome. Les
/// informations viennent des tags lus par Navidrome (OpenSubsonic), jamais
/// des noms de fichiers.
class NavidromeSync {
  NavidromeSync(
    this.catalog,
    this.client, {
    this.pageSize = 500,
    this.removeOfflineFiles,
  });

  final CatalogDatabase catalog;
  final SubsonicClient client;
  final int pageSize;

  /// Supprime les fichiers hors ligne des morceaux retirés du serveur.
  final Future<void> Function(List<String> files)? removeOfflineFiles;

  Future<SyncReport> sync({
    void Function(SyncReport report)? onProgress,
  }) async {
    final report = SyncReport();

    // Le drapeau de compilation et la clé de tri sont portés par l'album.
    final albums = <String, ({bool compilation, String? sortName})>{};
    for (var offset = 0; ; offset += pageSize) {
      final page = await client.albums(offset: offset, count: pageSize);
      for (final album in page) {
        final id = album['id'];
        if (id is! String) continue;
        albums[id] = (
          compilation: album['isCompilation'] == true,
          sortName: _text(album['sortName']),
        );
      }
      report.albums = albums.length;
      if (page.length < pageSize) break;
    }

    final known = await catalog.sourceIds(TrackSource.navidrome);
    final seen = <String>{};
    for (var offset = 0; ; offset += pageSize) {
      final page = await client.songs(offset: offset, count: pageSize);
      final upserts = <TrackUpsert>[];
      for (final song in page) {
        final id = song['id'];
        if (id is! String || !seen.add(id)) continue;
        final album = albums[song['albumId']];
        upserts.add((
          sourceId: id,
          tags: tagsFromSong(
            song,
            compilation: album?.compilation ?? false,
            albumSort: album?.sortName,
          ),
          fileSize: (song['size'] as num?)?.toInt(),
          modifiedAt: null,
          coverArtId: _text(song['coverArt']),
        ));
      }
      await catalog.upsertTracks(TrackSource.navidrome, upserts);
      report.songs = seen.length;
      onProgress?.call(report);
      if (page.length < pageSize) break;
    }

    final gone = [
      for (final entry in known.entries)
        if (!seen.contains(entry.key)) entry.value,
    ];
    final orphans = await catalog.offlineFiles(gone);
    if (orphans.isNotEmpty) await removeOfflineFiles?.call(orphans);
    await catalog.deleteTracks(gone);
    report.removed = gone.length;
    return report;
  }

  /// Tags d'un morceau OpenSubsonic (`Child`).
  static TrackTags tagsFromSong(
    Map<String, dynamic> song, {
    bool compilation = false,
    String? albumSort,
  }) {
    final composers = <String>[
      for (final c in _maps(song['contributors']))
        if (c['role'] == 'composer') ?_text((c['artist'] as Map?)?['name']),
    ];
    if (composers.isEmpty) {
      if (_text(song['displayComposer']) case final composer?) {
        composers.add(composer);
      }
    }
    final genres = <String>[
      for (final g in _maps(song['genres'])) ?_text(g['name']),
    ];
    if (genres.isEmpty) {
      if (_text(song['genre']) case final genre?) genres.add(genre);
    }
    final seconds = (song['duration'] as num?)?.toInt();
    return TrackTags(
      title: _text(song['title']),
      artist: _text(song['displayArtist']) ?? _text(song['artist']),
      albumArtist: _text(song['displayAlbumArtist']),
      album: _text(song['album']),
      albumSort: albumSort,
      composers: composers,
      genres: genres,
      compilation: compilation,
      // Navidrome rapporte 0 quand le tag manque.
      trackNumber: _positive(song['track']),
      discNumber: _positive(song['discNumber']),
      durationMs: seconds == null ? null : seconds * 1000,
      bitrateKbps: _positive(song['bitRate']),
      format: _text(song['suffix'])?.toLowerCase(),
      hasArtwork: _text(song['coverArt']) != null,
    );
  }

  /// Texte d'un champ ; `null` s'il est vide ou si Navidrome y a mis sa
  /// valeur de remplacement (« [Unknown Artist] »…).
  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    if (text.isEmpty || (text.startsWith('[Unknown ') && text.endsWith(']'))) {
      return null;
    }
    return text;
  }

  static int? _positive(Object? value) {
    final n = (value as num?)?.toInt();
    return n == null || n <= 0 ? null : n;
  }

  static Iterable<Map<String, dynamic>> _maps(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is Map<String, dynamic>) item,
  ];
}
