import 'dart:typed_data';

/// Charge une pochette d'après sa référence (`local:…`, `navidrome:…`).
typedef ArtworkLoader = Future<Uint8List?> Function(String ref);

/// Pochettes chargées à la demande (tags des fichiers locaux, serveur
/// Navidrome), gardées en mémoire pour les derniers albums affichés.
class ArtworkCache {
  ArtworkCache(this._loader, {this.capacity = 120});

  final ArtworkLoader _loader;
  final int capacity;

  /// Map ordonnée par insertion : la plus ancienne entrée est la première.
  final _entries = <String, Future<Uint8List?>>{};

  void clear() => _entries.clear();

  Future<Uint8List?> load(String ref) {
    final cached = _entries.remove(ref);
    if (cached != null) {
      _entries[ref] = cached; // Le plus récent en dernier.
      return cached;
    }
    final future = _loader(ref).catchError((Object _) => null);
    _entries[ref] = future;
    future.then((bytes) {
      if (bytes == null && identical(_entries[ref], future)) {
        _entries.remove(ref);
      }
    });
    while (_entries.length > capacity) {
      _entries.remove(_entries.keys.first);
    }
    return future;
  }
}
