import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/tags/mp3_duration.dart';
import 'package:sonerezh/src/tags/track_file_reader.dart';

import '../support/id3_tag_builder.dart';
import '../support/mp3_frames.dart';

void main() {
  group('mp3DurationMs', () {
    test('débit constant : taille / débit', () {
      final audio = cbrFrames(seconds: 60);
      final ms = mp3DurationMs(audio, audio.length)!;
      // Frames synthétiques sans octet de bourrage : estimation à 0,3 % près.
      expect(ms, closeTo(60000, 200));
    });

    test('en-tête Xing : nombre de frames × 1 152 / 44 100', () {
      final audio = xingStream(frames: 10000);
      expect(mp3DurationMs(audio, 50 * 1000 * 1000), 261224);
    });

    test('en-tête Info (CBR LAME) traité comme Xing', () {
      final audio = xingStream(frames: 100, tag: 'Info');
      expect(mp3DurationMs(audio, audio.length), 2612);
    });

    test('en-tête VBRI', () {
      final audio = vbriStream(frames: 1000);
      expect(mp3DurationMs(audio, audio.length), 26122);
    });

    test('MPEG-2 : 576 échantillons par frame', () {
      final audio = mpeg2Frames(count: 100);
      expect(mp3DurationMs(audio, audio.length), closeTo(2612, 15));
    });

    test('remplissage avant le premier frame et faux octets de synchro', () {
      final audio = Uint8List.fromList([
        0, 0, 0xFF, 0xFB, 0x12, // Faux en-tête : suivi d'aucun frame.
        ...cbrFrames(seconds: 1),
      ]);
      expect(mp3DurationMs(audio, audio.length), closeTo(1000, 40));
    });

    test('pas de frame MPEG', () {
      expect(mp3DurationMs(Uint8List(1000), 1000), isNull);
    });

    test('débit : celui du frame en CBR, moyen avec un en-tête Xing', () {
      final cbr = cbrFrames(seconds: 10);
      expect(mp3AudioInfo(cbr, cbr.length)?.bitrateKbps, 128);
      // 10 000 frames (261 224 ms) pour 50 Mo : 1 531 kbit/s en moyenne.
      final vbr = xingStream(frames: 10000);
      expect(mp3AudioInfo(vbr, 50 * 1000 * 1000)?.bitrateKbps, 1531);
    });
  });

  group('TrackFileReader', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('reader_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('tags ID3v2 et durée mesurée, prioritaire sur TLEN', () {
      final tag =
          (Id3TagBuilder()
                ..text('TIT2', 'Adagio')
                ..text('TLEN', '999'))
              .build();
      final file = File('${dir.path}/a.mp3')
        ..writeAsBytesSync([...tag, ...cbrFrames(seconds: 3)]);
      final tags = TrackFileReader.readSync(file.path);
      expect(tags.title, 'Adagio');
      expect(tags.durationMs, closeTo(3000, 40));
    });

    test('ID3v1 en fin de fichier : exclu de la durée', () {
      final file = File('${dir.path}/b.mp3')
        ..writeAsBytesSync([
          ...cbrFrames(seconds: 2),
          ...id3v1Tag(title: 'Boléro'),
        ]);
      final tags = TrackFileReader.readSync(file.path);
      expect(tags.title, 'Boléro');
      expect(tags.durationMs, closeTo(2000, 40));
    });

    test('pied de page ID3v2.4 sauté', () {
      final tag = (Id3TagBuilder(version: 4)..text('TIT2', 'T')).build();
      tag[5] |= 0x10; // Drapeau « footer ».
      final footer = [...'3DI'.codeUnits, ...tag.sublist(3, 10)];
      final file = File('${dir.path}/c.mp3')
        ..writeAsBytesSync([...tag, ...footer, ...cbrFrames(seconds: 1)]);
      expect(TrackFileReader.readSync(file.path).durationMs, closeTo(1000, 40));
    });

    test('fichier sans tag ni audio', () {
      final file = File('${dir.path}/d.mp3')..writeAsBytesSync(Uint8List(64));
      final tags = TrackFileReader.readSync(file.path);
      expect(tags.title, isNull);
      expect(tags.durationMs, isNull);
    });
  });
}
