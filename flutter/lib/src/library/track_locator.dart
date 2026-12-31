import 'dart:io';
import 'dart:typed_data';

import '../catalog/catalog_database.dart';
import '../navidrome/navidrome_controller.dart';
import '../offline/offline_controller.dart';
import '../tags/id3_reader.dart';
import 'library_controller.dart';

/// Où trouver le son et la pochette d'un morceau, quelle que soit sa source.
class TrackLocator {
  TrackLocator({
    required this.library,
    required this.navidrome,
    required this.offline,
  });

  final LibraryController library;
  final NavidromeController navidrome;
  final OfflineController offline;

  /// Fichier local, fichier téléchargé ou flux Navidrome ; `null` si le
  /// morceau n'est pas joignable (hors ligne et non téléchargé). Avec
  /// [verify], un fichier absent du disque rend le morceau indisponible
  /// (local) ou le fait lire en flux (copie téléchargée disparue).
  Uri? audioUri(TrackRow row, {bool verify = true}) {
    switch (row.source) {
      case TrackSource.local:
        final path = library.pathOf(row);
        if (path == null || (verify && !File(path).existsSync())) return null;
        return Uri.file(path);
      case TrackSource.navidrome:
        final file = row.offlineFile;
        if (file != null) {
          final copy = offline.fileOf(file);
          if (!verify || copy.existsSync()) return Uri.file(copy.path);
        }
        if (offline.enabled) return null;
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
      final id = ref.substring('navidrome:'.length);
      final saved = offline.artworkOf(id);
      if (await saved.exists()) return saved.readAsBytes();
      if (offline.enabled) return null;
      return navidrome.client?.coverArt(id);
    }
    return null;
  }
}
