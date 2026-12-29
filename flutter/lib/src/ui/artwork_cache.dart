import 'dart:typed_data';

import '../tags/id3_reader.dart';

/// Pochettes lues à la demande dans les tags (APIC), gardées en mémoire pour
/// les derniers albums affichés.
class ArtworkCache {
  ArtworkCache({this.capacity = 120});

  final int capacity;

  /// Map ordonnée par insertion : la plus ancienne entrée est la première.
  final _entries = <String, Future<Uint8List?>>{};

  Future<Uint8List?> load(String path) {
    final cached = _entries.remove(path);
    if (cached != null) {
      _entries[path] = cached; // Le plus récent en dernier.
      return cached;
    }
    final future = Id3Reader.readFile(
      path,
      includeArtwork: true,
    ).then((tags) => tags?.artwork?.bytes).catchError((Object _) => null);
    _entries[path] = future;
    while (_entries.length > capacity) {
      _entries.remove(_entries.keys.first);
    }
    return future;
  }
}
