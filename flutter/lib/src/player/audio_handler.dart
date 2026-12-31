import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import '../car/media_library.dart';

/// Pont entre just_audio et le système : écran verrouillé, Centre de
/// contrôle, notification Android, boutons des écouteurs, et plus tard
/// Android Auto et CarPlay.
class SonerezhAudioHandler extends BaseAudioHandler with SeekHandler {
  SonerezhAudioHandler({AudioPlayer? player})
    : player = player ?? AudioPlayer() {
    _subscriptions = [
      this.player.playbackEventStream.listen(_broadcast),
      this.player.playingStream.listen((_) => _broadcast(null)),
      this.player.currentIndexStream.listen(_publishCurrent),
    ];
  }

  final AudioPlayer player;
  late final List<StreamSubscription<Object?>> _subscriptions;

  /// Arborescence d'Android Auto, branchée une fois le lecteur prêt.
  MediaLibrary? library;

  /// Remplace la file et se place sur [initialIndex].
  Future<void> loadQueue(
    List<MediaItem> items,
    List<AudioSource> sources,
    int initialIndex,
  ) async {
    queue.add(items);
    await player.setAudioSources(sources, initialIndex: initialIndex);
    _publishCurrent(player.currentIndex);
  }

  /// Libère aussi les URL conservées par le lecteur natif.
  Future<void> clearQueue() async {
    await player.stop();
    await player.clearAudioSources();
    queue.add(const []);
    mediaItem.add(null);
  }

  /// Met à jour un élément de la file (pochette trouvée après coup).
  void updateItem(int index, MediaItem item) {
    final items = [...queue.value];
    if (index < 0 || index >= items.length) return;
    items[index] = item;
    queue.add(items);
    if (player.currentIndex == index) mediaItem.add(item);
  }

  @override
  Future<void> play() async {
    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero, index: 0);
    }
    await player.play();
  }

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> stop() async {
    await player.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> skipToNext() => player.seekToNext();

  /// Comme Musique : revient au début du morceau s'il joue depuis plus de
  /// trois secondes, sinon passe au précédent.
  @override
  Future<void> skipToPrevious() {
    if (player.position > const Duration(seconds: 3) || !player.hasPrevious) {
      return player.seek(Duration.zero);
    }
    return player.seekToPrevious();
  }

  @override
  Future<void> skipToQueueItem(int index) =>
      player.seek(Duration.zero, index: index);

  @override
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) async => await library?.children(parentMediaId) ?? const [];

  @override
  Future<MediaItem?> getMediaItem(String mediaId) async => null;

  @override
  Future<List<MediaItem>> search(
    String query, [
    Map<String, dynamic>? extras,
  ]) async => await library?.search(query) ?? const [];

  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) async => library?.playFromId(mediaId);

  @override
  Future<void> playFromSearch(
    String query, [
    Map<String, dynamic>? extras,
  ]) async => library?.playFromSearch(query);

  void _publishCurrent(int? index) {
    final items = queue.value;
    if (index != null && index < items.length) mediaItem.add(items[index]);
  }

  void _broadcast(PlaybackEvent? _) {
    final playing =
        player.playing && player.processingState != ProcessingState.completed;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: switch (player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
        queueIndex: player.currentIndex,
      ),
    );
  }

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await player.dispose();
  }
}
