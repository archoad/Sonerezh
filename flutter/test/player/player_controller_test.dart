import 'dart:typed_data';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/player/audio_handler.dart';
import 'package:sonerezh/src/player/player_controller.dart';
import 'package:sonerezh/src/ui/artwork_cache.dart';

class _Handler extends SonerezhAudioHandler {
  String? selected;
  bool fail = false;

  @override
  Future<void> loadQueue(
    List<MediaItem> items,
    List<AudioSource> sources,
    int initialIndex,
  ) async {
    queue.add(items);
    selected = items[initialIndex].title;
  }

  @override
  Future<void> play() async {
    if (fail) throw Exception('Erreur native avec URL privée');
  }

  @override
  Future<void> clearQueue() async {
    queue.add(const []);
    selected = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TrackItem item(int id, {TrackSource source = TrackSource.navidrome}) =>
      TrackItem(
        TrackRow(
          id: id,
          source: source,
          sourceId: '$id',
          title: 'Piste $id',
          browseArtist: 'Alain',
          albumKey: 'k',
          compilation: false,
          hasArtwork: false,
          matchKey: '',
        ),
        'Bach',
      );

  test('une piste indisponible ne lance pas un autre morceau', () async {
    final handler = _Handler();
    final player = PlayerController(
      handler: handler,
      resolveUri: (row, {verify = true}) => row.id == 2 ? null : Uri.file('/a'),
    );
    await player.playQueue([item(1), item(2)], 1);
    expect(handler.selected, isNull);
    expect(player.error, isNotNull);
    await player.playQueue([item(1), item(2), item(3)], 2);
    expect(handler.selected, 'Piste 3');
    expect(player.error, isNull);
  });

  test('bascule et déconnexion purgent les sources concernées', () async {
    final handler = _Handler();
    final player = PlayerController(
      handler: handler,
      resolveUri: (row, {verify = true}) => row.id == 1
          ? Uri.https('music.example.org', '/stream')
          : Uri.file('/b'),
    );
    await player.playQueue([item(1), item(2)], 0);
    await player.clearRemote(streamsOnly: true);
    expect(handler.queue.value, isEmpty);
    expect(player.queue, isEmpty);
    await player.playQueue([item(2)], 0);
    await player.clearRemote(streamsOnly: true);
    expect(handler.selected, 'Piste 2');
    await player.clearRemote();
    expect(handler.queue.value, isEmpty);
    await player.playQueue([item(3, source: TrackSource.local)], 0);
    await player.clearRemote();
    expect(handler.selected, 'Piste 3');
  });

  test('une erreur asynchrone de lecture ne révèle pas son URL', () async {
    final handler = _Handler()..fail = true;
    final player = PlayerController(
      handler: handler,
      resolveUri: (_, {verify = true}) => Uri.file('/a'),
    );
    await player.playQueue([item(1)], 0);
    await Future<void>.delayed(Duration.zero);
    expect(player.error, contains('Lecture impossible'));
    expect(player.error, isNot(contains('URL privée')));
  });

  test('pochette : nouvel essai après échec, succès mis en cache', () async {
    var count = 0;
    final cache = ArtworkCache(
      (_) async => ++count == 1 ? null : Uint8List.fromList([1]),
    );
    expect(await cache.load('a'), isNull);
    expect(await cache.load('a'), [1]);
    expect(await cache.load('a'), [1]);
    expect(count, 2);
  });
}
