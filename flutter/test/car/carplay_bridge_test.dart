import 'package:audio_service/audio_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/car/carplay_bridge.dart';
import 'package:sonerezh/src/car/media_library.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/tags/track_tags.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(CarPlayBridge.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  test('élément transmis à Swift', () {
    expect(
      CarPlayBridge.itemToMap(
        MediaItem(
          id: 'tracks?k=x',
          title: 'Sonates',
          artist: 'Ross',
          playable: false,
          artUri: Uri.file('/tmp/artwork/0a1b2c3d.img'),
        ),
      ),
      {
        'id': 'tracks?k=x',
        'title': 'Sonates',
        'subtitle': 'Ross',
        'playable': false,
        'image': '/tmp/artwork/0a1b2c3d.img',
      },
    );
    expect(
      CarPlayBridge.itemToMap(
        MediaItem(
          id: 'a',
          title: 'A',
          playable: true,
          artUri: Uri.parse('content://x/y.img'),
        ),
      )['image'],
      isNull,
    );
  });

  test('signale ready, puis répond aux demandes de Swift', () async {
    final db = CatalogDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertTrack(
      source: TrackSource.local,
      sourceId: '1',
      tags: const TrackTags(
        title: 'Sonate K. 1',
        album: 'Sonates',
        albumArtist: 'Ross',
        composers: ['Scarlatti'],
        genres: ['Clavecin'],
      ),
    );
    final played = <int>[];
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final bridge = CarPlayBridge(
      MediaLibrary(
        catalog: db,
        play: (items, start) async => played.add(items[start].row.id),
      ),
    );
    await bridge.start();
    expect(calls, ['ready']);

    Future<Object?> ask(String method, Object? arguments) async {
      final reply = await messenger.handlePlatformMessage(
        CarPlayBridge.channelName,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall(method, arguments),
        ),
        (_) {},
      );
      return const StandardMethodCodec().decodeEnvelope(reply!);
    }

    final genres = await ask('children', MediaLibrary.genresId) as List;
    expect((genres.single as Map)['title'], 'Clavecin');
    var id = (genres.single as Map)['id'] as String;
    for (var level = 0; level < 4; level++) {
      final items = await ask('children', id) as List;
      id = (items.single as Map)['id'] as String;
    }
    await ask('play', id);
    expect(played, hasLength(1));
  });
}
