import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/player/player_controller.dart';

void main() {
  test('clé stable et distincte par chemin', () {
    expect(stableKey('/a/b.mp3'), stableKey('/a/b.mp3'));
    expect(stableKey('/a/b.mp3'), isNot(stableKey('/a/c.mp3')));
    expect(stableKey(''), hasLength(8));
  });

  test('pochette écrite une seule fois, URI de fichier', () async {
    final dir = Directory.systemTemp.createTempSync('artwork_');
    addTearDown(() => dir.deleteSync(recursive: true));
    var loads = 0;
    Future<Uint8List?> load(String _) async {
      loads++;
      return Uint8List.fromList([1, 2, 3]);
    }

    final uri = await writeArtworkFile('${dir.path}/art', '/m/a.mp3', load);
    final again = await writeArtworkFile('${dir.path}/art', '/m/a.mp3', load);
    expect(uri, again);
    expect(loads, 1);
    expect(uri!.scheme, 'file');
    expect(File.fromUri(uri).readAsBytesSync(), [1, 2, 3]);

    expect(
      await writeArtworkFile('${dir.path}/art', '/m/b.mp3', (_) async => null),
      isNull,
    );
  });

  test('élément système : compositeur sous le titre, durée', () {
    final item = TrackItem(
      const TrackRow(
        id: 1,
        source: TrackSource.local,
        sourceId: 'a.mp3',
        title: 'Adagio',
        browseArtist: 'Pinnock',
        album: 'Concertos',
        albumKey: 'k',
        compilation: false,
        hasArtwork: false,
        durationMs: 61000,
        matchKey: '',
      ),
      'Bach',
    );
    final media = PlayerController.mediaItemFor(item);
    expect(media.id, 'local:a.mp3');
    expect(media.title, 'Adagio');
    expect(media.artist, 'Bach');
    expect(media.album, 'Concertos');
    expect(media.duration, const Duration(seconds: 61));
  });
}
