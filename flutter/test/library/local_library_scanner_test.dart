import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/library/local_library_scanner.dart';
import 'package:sonerezh/src/tags/track_tags.dart';

import '../support/id3_tag_builder.dart';
import '../support/mp3_frames.dart';

void main() {
  late Directory root;
  late CatalogDatabase db;
  late LocalLibraryScanner scanner;

  setUp(() {
    root = Directory.systemTemp.createTempSync('sonerezh_lib_');
    db = CatalogDatabase(NativeDatabase.memory());
    scanner = LocalLibraryScanner(db);
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  File mp3(String relative, {required String title, String genre = 'Orgue'}) {
    final tag =
        (Id3TagBuilder()
              ..text('TIT2', title)
              ..text('TALB', 'Album')
              ..text('TCOM', 'Bach')
              ..text('TCON', genre))
            .build();
    return File('${root.path}/$relative')
      ..createSync(recursive: true)
      ..writeAsBytesSync([...tag, ...List.filled(256, 0xAA)]);
  }

  test('catalogue les MP3 des sous-dossiers, ignore le reste', () async {
    mp3('Classique/Orgue/Bach/a.mp3', title: 'A');
    mp3('Classique/Orgue/Bach/B.MP3', title: 'B');
    mp3('Classique/Orgue/Bach/._a.mp3', title: 'Fourchette de ressources');
    File('${root.path}/notes.txt').writeAsStringSync('pas de la musique');

    final report = await scanner.scan(root.path);

    expect(report.added, 2);
    expect(report.failures, isEmpty);
    expect(
      (await db.localFileStates()).keys,
      unorderedEquals([
        'Classique/Orgue/Bach/a.mp3',
        'Classique/Orgue/Bach/B.MP3',
      ]),
    );
    expect(await db.genres(), ['Orgue']);
  });

  test('analyse incrémentale : inchangé, modifié, supprimé', () async {
    final a = mp3('a.mp3', title: 'A');
    final b = mp3('b.mp3', title: 'B');
    await scanner.scan(root.path);

    final second = await scanner.scan(root.path);
    expect(second.unchanged, 2);
    expect(second.added + second.updated + second.removed, 0);

    mp3('a.mp3', title: 'A modifié', genre: 'Piano');
    a.setLastModifiedSync(DateTime.now().add(const Duration(minutes: 1)));
    b.deleteSync();
    final third = await scanner.scan(root.path);
    expect(third.updated, 1);
    expect(third.removed, 1);
    expect(await db.genres(), ['Piano']);
  });

  test('un fichier illisible est signalé sans interrompre l’analyse', () async {
    mp3('a.mp3', title: 'A');
    mp3('b.mp3', title: 'B');
    final failing = LocalLibraryScanner(
      db,
      readTags: (path) {
        if (path.endsWith('a.mp3')) {
          throw const FileSystemException('illisible');
        }
        return const TrackTags(title: 'B');
      },
    );
    final report = await failing.scan(root.path);
    expect(report.failures, ['a.mp3']);
    expect(report.added, 1);
  });

  test('dossier inaccessible : le catalogue reste récupérable', () async {
    mp3('Bach/a.mp3', title: 'A');
    await scanner.scan(root.path);
    final report = await scanner.scan('${root.path}/absent');
    expect(report.failures, isNotEmpty);
    expect(report.removed, 0);
    expect(await db.localFileStates(), contains('Bach/a.mp3'));
    expect(await db.genres(), isEmpty);
    await scanner.scan(root.path);
    expect(await db.genres(), ['Orgue']);
  });

  test('écrit par paquets et calcule la durée', () async {
    for (var i = 0; i < 5; i++) {
      final tag =
          (Id3TagBuilder()
                ..text('TIT2', 'Pièce $i')
                ..text('TALB', 'Album'))
              .build();
      File('${root.path}/$i.mp3')
          .writeAsBytesSync([...tag, ...cbrFrames(seconds: 2)]);
    }
    final report = await LocalLibraryScanner(db, batchSize: 2).scan(root.path);
    expect(report.added, 5);
    final album = (await db.albums()).single;
    expect(album.durationMs, closeTo(10000, 50));
  });
}
