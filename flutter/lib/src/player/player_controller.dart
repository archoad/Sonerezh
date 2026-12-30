import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

import '../catalog/catalog_database.dart';
import '../ui/strings.dart';
import 'audio_handler.dart';

/// Adresse du son d'un morceau (fichier ou flux) ; `null` si indisponible.
typedef TrackUriResolver = Uri? Function(TrackRow track);

/// Fournit un fichier de pochette pour l'écran verrouillé, qui n'accepte
/// qu'une URI, d'après une référence `artworkRefOf`.
typedef ArtworkFileProvider = Future<Uri?> Function(String artworkRef);

/// Façade de lecture pour l'interface : file, morceau en cours, commandes.
class PlayerController extends ChangeNotifier {
  PlayerController({
    required this._resolveUri,
    required this.handler,
    this._artworkFile,
  }) {
    final player = handler.player;
    _subscriptions = [
      player.currentIndexStream.listen((_) {
        notifyListeners();
        _attachArtwork();
      }),
      player.playerStateStream.listen((_) => notifyListeners()),
      player.durationStream.listen((_) => notifyListeners()),
    ];
  }

  final TrackUriResolver _resolveUri;
  final ArtworkFileProvider? _artworkFile;
  final SonerezhAudioHandler handler;
  late final List<StreamSubscription<Object?>> _subscriptions;

  var _queue = const <TrackItem>[];
  String? _error;

  AudioPlayer get _player => handler.player;
  List<TrackItem> get queue => _queue;
  bool get playing => _player.playing;
  Duration? get duration => _player.duration;
  Stream<Duration> get positionStream => _player.positionStream;
  Duration get position => _player.position;
  bool get hasNext => _player.hasNext;
  bool get hasPrevious => _player.hasPrevious;

  /// Dernière erreur de lecture, à afficher.
  String? get error => _error;

  /// Place du morceau en cours dans [queue].
  int? get currentIndex {
    final index = _player.currentIndex;
    return index == null || index >= _queue.length ? null : index;
  }

  TrackItem? get current {
    final index = currentIndex;
    return index == null ? null : _queue[index];
  }

  /// Joue [items] à partir de [start] : la file devient la liste affichée,
  /// comme un double-clic dans iTunes.
  Future<void> playQueue(List<TrackItem> items, int start) async {
    final queue = <TrackItem>[];
    final media = <MediaItem>[];
    final sources = <AudioSource>[];
    var initialIndex = 0;
    for (var i = 0; i < items.length; i++) {
      final uri = _resolveUri(items[i].row);
      if (uri == null) continue;
      if (i == start) initialIndex = queue.length;
      queue.add(items[i]);
      media.add(mediaItemFor(items[i]));
      sources.add(AudioSource.uri(uri, tag: items[i].row.id));
    }
    if (sources.isEmpty) return;
    _queue = queue;
    _error = null;
    notifyListeners();
    try {
      await handler.loadQueue(media, sources, initialIndex);
      unawaited(handler.play());
    } on PlayerException catch (e) {
      _error = e.message ?? e.toString();
      notifyListeners();
    } on PlayerInterruptedException {
      // Une autre file a été demandée entre-temps.
    }
  }

  /// Passe au morceau [index] de la file et le joue.
  Future<void> jumpTo(int index) async {
    await handler.skipToQueueItem(index);
    unawaited(handler.play());
  }

  Future<void> togglePlay() => playing ? handler.pause() : handler.play();
  Future<void> next() => handler.skipToNext();
  Future<void> previous() => handler.skipToPrevious();
  Future<void> seek(Duration position) => handler.seek(position);

  /// Élément présenté au système pour un morceau. L'identifiant ne contient
  /// ni chemin ni URL de flux (où figure la clé d'API).
  static MediaItem mediaItemFor(TrackItem item) {
    final row = item.row;
    final ms = row.durationMs;
    return MediaItem(
      id: '${row.source.name}:${row.sourceId}',
      title: row.title ?? S.untitled,
      // En classique, le compositeur sous le titre ; l'album en dessous.
      artist: S.composer(item.composers),
      album: S.album(row.album),
      duration: ms == null ? null : Duration(milliseconds: ms),
    );
  }

  /// Ajoute la pochette du morceau en cours à l'élément système.
  Future<void> _attachArtwork() async {
    final index = _player.currentIndex;
    final provider = _artworkFile;
    if (provider == null || index == null || index >= _queue.length) return;
    final ref = artworkRefOf(_queue[index].row);
    if (ref == null) return;
    final items = handler.queue.value;
    if (index >= items.length || items[index].artUri != null) return;
    final uri = await provider(ref);
    if (uri == null || _player.currentIndex != index) return;
    handler.updateItem(index, items[index].copyWith(artUri: uri));
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    handler.dispose();
    super.dispose();
  }
}

/// Clé stable (FNV-1a 32 bits) pour nommer un fichier de pochette d'une
/// exécution à l'autre (`String.hashCode` ne l'est pas).
@visibleForTesting
String stableKey(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// Écrit au besoin la pochette [artworkRef] dans [directory] et renvoie son
/// URI de fichier.
Future<Uri?> writeArtworkFile(
  String directory,
  String artworkRef,
  Future<Uint8List?> Function(String ref) load,
) async {
  final file = File(p.join(directory, '${stableKey(artworkRef)}.img'));
  if (await file.exists()) return file.uri;
  final bytes = await load(artworkRef);
  if (bytes == null) return null;
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes, flush: true);
  return file.uri;
}

/// Autorité de `ArtworkProvider.kt`, qui sert `cache/artwork/` sous Android.
const androidArtworkAuthority = 'io.archoad.sonerezh.artwork';

/// Adresse `content://` d'un fichier de pochette écrit par
/// [writeArtworkFile], lisible par Android Auto et le système.
Uri androidArtworkUri(Uri file) => Uri(
  scheme: 'content',
  host: androidArtworkAuthority,
  pathSegments: [file.pathSegments.last],
);
