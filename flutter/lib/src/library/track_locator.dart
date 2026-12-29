import 'dart:typed_data';

import '../catalog/catalog_database.dart';
import '../navidrome/navidrome_controller.dart';
import '../tags/id3_reader.dart';
import 'library_controller.dart';

/// Où trouver le son et la pochette d'un morceau, quelle que soit sa source.
class TrackLocator {
  TrackLocator({required this.library, required this.navidrome});

  final LibraryController library;
  final NavidromeController navidrome;

  /// Fichier local ou flux Navidrome ; `null` si la source est indisponible.
  Uri? audioUri(TrackRow row) {
    switch (row.source) {
      case TrackSource.local:
        final path = library.pathOf(row);
        return path == null ? null : Uri.file(path);
      case TrackSource.navidrome:
        return navidrome.client?.streamUri(row.sourceId);
    }
  }

  /// Charge une pochette désignée par [artworkRefOf].
  Future<Uint8List?> loadArtwork(String ref) async {
    if (ref.startsWith('local:')) {
      final path = library.pathOfLocal(ref.substring('local:'.length));
      if (path == null) return null;
      try {
        final tags = await Id3Reader.readFile(path, includeArtwork: true);
        return tags?.artwork?.bytes;
      } on Exception {
        return null;
      }
    }
    if (ref.startsWith('navidrome:')) {
      return navidrome.client?.coverArt(ref.substring('navidrome:'.length));
    }
    return null;
  }
}
