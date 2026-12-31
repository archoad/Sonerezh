import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/tags/id3_reader.dart';

import '../support/id3_tag_builder.dart';

void main() {
  test('taille annoncée tronquée ou démesurée : aucune allocation du tag', () {
    final header = Uint8List.fromList([73, 68, 51, 4, 0, 0, 0, 0, 0, 50]);
    expect(Id3Reader.tagSize(header, 59), isNull);
    expect(Id3Reader.tagSize(header, 60), 50);
    header[6] = 100;
    expect(Id3Reader.tagSize(header, 300000000), isNull);
  });

  group('ID3v2.3', () {
    test('lit les champs utilisés par le catalogue (UTF-16)', () {
      final b = Id3TagBuilder(version: 3)
        ..text('TIT2', 'BWV 1064 - Concerto In C - 1 - Allegro', encoding: 1)
        ..text('TPE1', 'Jean Sébastien Bach', encoding: 1)
        ..text('TPE2', 'Trevor Pinnock', encoding: 1)
        ..text('TALB', 'Bach - Concertos pour 3 clavecins', encoding: 1)
        ..text('TCOM', 'Jean Sébastien Bach', encoding: 1)
        ..text('TCON', 'Classique Clavecin Concertos', encoding: 1)
        ..text('TSOA', 'Concertos pour 3 clavecins', encoding: 1)
        ..text('TSOC', 'Bach, Jean Sébastien', encoding: 1)
        ..text('GRP1', 'Concertos', encoding: 1)
        ..text('TIT1', 'BWV 1064', encoding: 1)
        ..text('TRCK', '3/12')
        ..text('TPOS', '1/2')
        ..text('TLEN', '215000');

      final tags = Id3Reader.parse(b.build())!;

      expect(tags.title, 'BWV 1064 - Concerto In C - 1 - Allegro');
      expect(tags.artist, 'Jean Sébastien Bach');
      expect(tags.albumArtist, 'Trevor Pinnock');
      expect(tags.album, 'Bach - Concertos pour 3 clavecins');
      expect(tags.composers, ['Jean Sébastien Bach']);
      expect(tags.genres, ['Classique Clavecin Concertos']);
      expect(tags.albumSort, 'Concertos pour 3 clavecins');
      expect(tags.composerSort, 'Bach, Jean Sébastien');
      expect(tags.grouping, 'Concertos');
      expect(tags.work, 'BWV 1064');
      expect(tags.trackNumber, 3);
      expect(tags.discNumber, 1);
      expect(tags.durationMs, 215000);
      expect(tags.compilation, isFalse);
      expect(tags.hasArtwork, isFalse);
    });

    test('GROUPING : GRP1, à défaut TXXX « GROUPING »', () {
      final txxx = Id3TagBuilder(version: 4)
        ..text('TXXX', ['GROUPING', 'Fantaisie Wanderer'])
        ..text('TXXX', ['', 'description vide']);
      expect(Id3Reader.parse(txxx.build())!.grouping, 'Fantaisie Wanderer');

      final both = Id3TagBuilder()
        ..text('TXXX', ['grouping', 'TXXX'], encoding: 1)
        ..text('GRP1', 'GRP1');
      expect(Id3Reader.parse(both.build())!.grouping, 'GRP1');

      final typo = Id3TagBuilder()..text('TXXX', ['GROUPP', 'Ignoré']);
      expect(Id3Reader.parse(typo.build())!.grouping, isNull);
    });

    test('reconnaît une compilation (TCMP = 1)', () {
      final b = Id3TagBuilder()
        ..text('TALB', 'Divers - Guitare')
        ..text('TPE2', 'Various Artists')
        ..text('TCMP', '1');
      expect(Id3Reader.parse(b.build())!.compilation, isTrue);
    });

    test('Latin-1 et UTF-16BE', () {
      final b = Id3TagBuilder()
        ..text(
          'TIT2',
          'Prélude à l’après-midi'.replaceAll('’', "'"),
          encoding: 0,
        )
        ..text('TCOM', 'Antonín Dvořák', encoding: 2);
      final tags = Id3Reader.parse(b.build())!;
      expect(tags.title, "Prélude à l'après-midi");
      expect(tags.composers, ['Antonín Dvořák']);
    });

    test('UTF-16 avec paire de substitution', () {
      final b = Id3TagBuilder()..text('TIT2', 'Notes 🎼', encoding: 1);
      expect(Id3Reader.parse(b.build())!.title, 'Notes 🎼');
    });

    test('désynchronisation sur tout le tag', () {
      final cover = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00, 0xFF, 0xE0, 1]);
      final b = Id3TagBuilder(unsync: true)
        ..picture(cover)
        ..text('TIT2', 'Après la pochette');
      final tags = Id3Reader.parse(b.build(), includeArtwork: true)!;
      expect(tags.title, 'Après la pochette');
      expect(tags.artwork!.bytes, cover);
    });

    test('en-tête étendu', () {
      final b = Id3TagBuilder(extendedHeader: true)..text('TIT2', 'Titre');
      expect(Id3Reader.parse(b.build())!.title, 'Titre');
    });

    test('ignore un frame compressé', () {
      final b = Id3TagBuilder()
        ..raw('TIT2', [3, 1, 2, 3], formatFlags: 0x80)
        ..text('TALB', 'Album');
      final tags = Id3Reader.parse(b.build())!;
      expect(tags.title, isNull);
      expect(tags.album, 'Album');
    });

    test('la première occurrence d’un frame texte l’emporte', () {
      final b = Id3TagBuilder()
        ..text('TIT2', 'Premier')
        ..text('TIT2', 'Second');
      expect(Id3Reader.parse(b.build())!.title, 'Premier');
    });
  });

  group('ID3v2.4', () {
    test('valeurs multiples séparées par un caractère nul', () {
      final b = Id3TagBuilder(version: 4)
        ..text('TCOM', ['Maurice Ravel', 'Claude Debussy'])
        ..text('TCON', [
          'Classique Piano Solos',
          'Impressionnisme',
        ], encoding: 1);
      final tags = Id3Reader.parse(b.build())!;
      expect(tags.composers, ['Maurice Ravel', 'Claude Debussy']);
      expect(tags.genres, ['Classique Piano Solos', 'Impressionnisme']);
    });

    test('désynchronisation par frame', () {
      final cover = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE1, 0xFF]);
      final b = Id3TagBuilder(version: 4, unsync: true)
        ..picture(cover)
        ..text('TIT2', 'Titre');
      final tags = Id3Reader.parse(b.build(), includeArtwork: true)!;
      expect(tags.artwork!.bytes, cover);
      expect(tags.title, 'Titre');
    });

    test('tailles non synchsafe écrites par d’anciens iTunes', () {
      final long = 'x' * 200; // 201 octets : 0xC9, invalide en synchsafe.
      final b = Id3TagBuilder(version: 4, plainV24Sizes: true)
        ..text('TIT2', long)
        ..text('TALB', 'Album');
      final tags = Id3Reader.parse(b.build())!;
      expect(tags.title, long);
      expect(tags.album, 'Album');
    });

    test('taille ordinaire ambiguë départagée par la frontière de frame', () {
      // 261 octets = 00 00 01 05 : octets tous < 0x80, mais lus en synchsafe
      // ils vaudraient 133 et tomberaient au milieu du texte.
      final title = 'y' * 260;
      final b = Id3TagBuilder(version: 4, plainV24Sizes: true)
        ..text('TIT2', title)
        ..text('TALB', 'Album');
      final tags = Id3Reader.parse(b.build())!;
      expect(tags.title, title);
      expect(tags.album, 'Album');
    });

    test('en-tête étendu', () {
      final b = Id3TagBuilder(version: 4, extendedHeader: true)
        ..text('TIT2', 'Titre');
      expect(Id3Reader.parse(b.build())!.title, 'Titre');
    });
  });

  group('genres', () {
    List<String> genres(Object value, {int version = 3}) {
      final b = Id3TagBuilder(version: version)..text('TCON', value);
      return Id3Reader.parse(b.build())!.genres;
    }

    test('références ID3v1', () {
      expect(genres('(32)'), ['Classical']);
      expect(genres('32', version: 4), ['Classical']);
      expect(genres('(32)(26)'), ['Classical', 'Ambient']);
      expect(genres('(RX)'), ['Remix']);
      expect(genres('(200)'), ['200']);
    });

    test('le texte explicite l’emporte sur la référence', () {
      expect(genres('(32)Baroque'), ['Baroque']);
      expect(genres('((Parenthèses)'), ['(Parenthèses)']);
      expect(genres('Classique Orgue'), ['Classique Orgue']);
    });

    test('doublons retirés', () {
      expect(genres(['Classical', '32'], version: 4), ['Classical']);
    });
  });

  group('pochette', () {
    final front = Uint8List.fromList([1, 2, 3]);
    final other = Uint8List.fromList([4, 5, 6]);

    test('signalée sans être copiée par défaut', () {
      final b = Id3TagBuilder()..picture(front);
      final tags = Id3Reader.parse(b.build())!;
      expect(tags.hasArtwork, isTrue);
      expect(tags.artwork, isNull);
    });

    test('la couverture avant (type 3) est préférée', () {
      final b = Id3TagBuilder()
        ..picture(other, type: 0, mime: 'image/png')
        ..picture(front, mime: 'image/jpg', description: 'Face', encoding: 1);
      final artwork = Id3Reader.parse(
        b.build(),
        includeArtwork: true,
      )!.artwork!;
      expect(artwork.bytes, front);
      expect(artwork.mimeType, 'image/jpeg');
    });

    test('à défaut, la première image', () {
      final b = Id3TagBuilder()..picture(other, type: 0, mime: 'image/png');
      final artwork = Id3Reader.parse(
        b.build(),
        includeArtwork: true,
      )!.artwork!;
      expect(artwork.bytes, other);
      expect(artwork.mimeType, 'image/png');
    });
  });

  test('ID3v2.2 : identifiants à trois caractères et PIC', () {
    final cover = Uint8List.fromList([9, 8, 7]);
    final b = Id3TagBuilder(version: 2)
      ..text('TT2', 'Titre', encoding: 0)
      ..text('TCM', 'Erik Satie', encoding: 0)
      ..text('TCP', '1', encoding: 0)
      ..picture(cover, mime: 'image/png');
    final tags = Id3Reader.parse(b.build(), includeArtwork: true)!;
    expect(tags.title, 'Titre');
    expect(tags.composers, ['Erik Satie']);
    expect(tags.compilation, isTrue);
    expect(tags.artwork!.bytes, cover);
    expect(tags.artwork!.mimeType, 'image/png');
  });

  test('données qui ne sont pas un tag ID3v2', () {
    expect(Id3Reader.parse(Uint8List.fromList(List.filled(20, 0))), isNull);
  });

  test('tag tronqué : pas d’exception, frames complets conservés', () {
    final b = Id3TagBuilder()
      ..text('TIT2', 'Titre')
      ..text('TALB', 'Album coupé');
    final bytes = b.build();
    final tags = Id3Reader.parse(Uint8List.sublistView(bytes, 0, 30))!;
    expect(tags.title, 'Titre');
    expect(tags.album, isNull);
  });

  group('readFile', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('id3_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('lit le tag ID3v2 en tête de fichier', () async {
      final b = Id3TagBuilder()..text('TIT2', 'Gymnopédie n° 1');
      final file = File('${dir.path}/a.mp3')
        ..writeAsBytesSync([...b.build(), ...List.filled(1000, 0xAA)]);
      expect((await Id3Reader.readFile(file.path))!.title, 'Gymnopédie n° 1');
    });

    test('repli sur ID3v1.1', () async {
      final file = File('${dir.path}/b.mp3')
        ..writeAsBytesSync([
          ...List.filled(500, 0xAA),
          ...id3v1Tag(title: 'Boléro', artist: 'Ravel', track: 7, genre: 32),
        ]);
      final tags = (await Id3Reader.readFile(file.path))!;
      expect(tags.title, 'Boléro');
      expect(tags.artist, 'Ravel');
      expect(tags.trackNumber, 7);
      expect(tags.genres, ['Classical']);
    });

    test('fichier sans tag', () async {
      final file = File('${dir.path}/c.mp3')
        ..writeAsBytesSync(List.filled(500, 0xAA));
      expect(await Id3Reader.readFile(file.path), isNull);
    });
  });
}
