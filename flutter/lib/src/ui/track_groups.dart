import '../catalog/catalog_database.dart';

/// Entrée d'une liste de morceaux groupée par album : un en-tête d'album, ou
/// un morceau.
class AlbumGroupEntry {
  const AlbumGroupEntry.album(this.index, this.count, this.artworkIndex)
    : isAlbum = true;
  const AlbumGroupEntry.track(this.index)
    : isAlbum = false,
      count = 1,
      artworkIndex = 0;

  final bool isAlbum;

  /// Premier morceau de l'album, ou morceau de la ligne.
  final int index;

  /// Nombre de morceaux de l'album.
  final int count;

  /// Morceau dont la pochette représente l'album (le premier qui en a une).
  final int artworkIndex;
}

/// Aplatit une liste déjà triée par album : un en-tête par album, suivi de
/// ses morceaux.
List<AlbumGroupEntry> groupByAlbum(List<TrackItem> tracks) {
  final entries = <AlbumGroupEntry>[];
  var start = 0;
  for (var i = 1; i <= tracks.length; i++) {
    if (i < tracks.length &&
        tracks[i].row.albumKey == tracks[start].row.albumKey) {
      continue;
    }
    var artwork = start;
    for (var j = start; j < i; j++) {
      if (tracks[j].row.hasArtwork) {
        artwork = j;
        break;
      }
    }
    entries.add(AlbumGroupEntry.album(start, i - start, artwork));
    for (var j = start; j < i; j++) {
      entries.add(AlbumGroupEntry.track(j));
    }
    start = i;
  }
  return entries;
}

/// Somme des durées connues d'une plage de morceaux ; `null` si aucune.
int? totalDurationMs(List<TrackItem> tracks, int first, int count) {
  int? total;
  for (var i = first; i < first + count; i++) {
    final d = tracks[i].row.durationMs;
    if (d != null) total = (total ?? 0) + d;
  }
  return total;
}
