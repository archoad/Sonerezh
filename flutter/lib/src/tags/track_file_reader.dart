import 'dart:io';
import 'dart:typed_data';

import 'id3_reader.dart';
import 'mp3_duration.dart';
import 'track_tags.dart';

/// Lecture synchrone d'un fichier MP3 pour l'analyse de bibliothèque : tags
/// (ID3v2, à défaut ID3v1) et durée calculée sur les frames audio.
///
/// Synchrone pour être appelée en série dans un isolate d'arrière-plan, où
/// elle évite le coût d'une suite d'attentes asynchrones par fichier.
abstract final class TrackFileReader {
  /// Octets lus au début des données audio pour trouver le premier frame et
  /// son en-tête Xing/VBRI.
  static const _audioProbe = 16 * 1024;

  static TrackTags readSync(String path) {
    final file = File(path).openSync();
    try {
      final length = file.lengthSync();
      final header = file.readSync(10);
      TrackTags? tags;
      var audioStart = 0;
      if (Id3Reader.isId3v2Header(header)) {
        final size =
            (header[6] << 21) |
            (header[7] << 14) |
            (header[8] << 7) |
            header[9];
        final footer = header[3] == 4 && header[5] & 0x10 != 0 ? 10 : 0;
        audioStart = 10 + size + footer;
        final buffer = Uint8List(10 + size)..setAll(0, header);
        final read = file.readIntoSync(buffer, 10);
        tags = Id3Reader.parse(Uint8List.sublistView(buffer, 0, 10 + read));
      }

      var audioEnd = length;
      if (length >= 128 + audioStart) {
        file.setPositionSync(length - 128);
        final v1 = file.readSync(128);
        if (v1[0] == 0x54 && v1[1] == 0x41 && v1[2] == 0x47) {
          audioEnd -= 128;
          tags ??= Id3Reader.parseId3v1(v1);
        }
      }

      ({int durationMs, int bitrateKbps})? audio;
      if (audioEnd > audioStart) {
        file.setPositionSync(audioStart);
        final head = file.readSync(_audioProbe);
        audio = mp3AudioInfo(head, audioEnd - audioStart);
      }
      tags ??= const TrackTags();
      // La durée mesurée l'emporte sur TLEN, souvent faux.
      return tags.withAudio(
        durationMs: audio?.durationMs ?? tags.durationMs,
        bitrateKbps: audio?.bitrateKbps,
        format: 'mp3',
      );
    } finally {
      file.closeSync();
    }
  }
}
