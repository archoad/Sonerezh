import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../catalog/catalog_database.dart';
import '../tags/track_file_reader.dart';
import '../tags/track_tags.dart';

/// Lecture synchrone d'un fichier, exécutée dans un isolate : doit être une
/// fonction de haut niveau, statique, ou une fermeture sans état non
/// transférable.
typedef TagReader = TrackTags Function(String path);

class ScanReport {
  int added = 0;
  int updated = 0;
  int removed = 0;
  int unchanged = 0;

  /// Chemins relatifs des fichiers illisibles.
  final failures = <String>[];

  int get scanned => added + updated + unchanged + failures.length;
}

/// Analyse un dossier de musique et synchronise le catalogue.
///
/// Les morceaux sont identifiés par leur chemin relatif à la racine, avec des
/// « / » : le catalogue reste valable si la racine change de place (conteneur
/// d'application iOS, disque monté ailleurs).
class LocalLibraryScanner {
  LocalLibraryScanner(this.catalog, {TagReader? readTags, this.batchSize = 200})
    : _readTags = readTags ?? TrackFileReader.readSync;

  final CatalogDatabase catalog;
  final TagReader _readTags;

  /// Fichiers lus par isolate et écrits par transaction.
  final int batchSize;

  Future<ScanReport> scan(
    String rootPath, {
    void Function(ScanReport progress)? onProgress,
  }) async {
    final report = ScanReport();
    final known = await catalog.localFileStates();
    final seen = <String>{};
    final pending = <_Pending>[];

    final unavailable = <int>{};
    void unreadable(Directory dir) {
      final subdir = p.relative(dir.path, from: rootPath);
      final prefix = subdir == '.' ? '' : "${p.split(subdir).join('/')}/";
      report.failures.add(prefix.isEmpty ? '.' : prefix);
      for (final entry in known.entries) {
        if (entry.key.startsWith(prefix)) {
          seen.add(entry.key);
          unavailable.add(entry.value.id);
        }
      }
    }

    await for (final file in _mp3Files(Directory(rootPath), unreadable)) {
      final relative = p.split(p.relative(file.path, from: rootPath)).join('/');
      seen.add(relative);
      final FileStat stat;
      try {
        stat = await file.stat();
        if (stat.type != FileSystemEntityType.file) {
          throw const FileSystemException();
        }
      } on FileSystemException {
        report.failures.add(relative);
        if (known[relative] case final state?) unavailable.add(state.id);
        continue;
      }
      // Précision à la seconde : celle du stockage des dates par drift.
      final modified = DateTime.fromMillisecondsSinceEpoch(
        stat.modified.millisecondsSinceEpoch ~/ 1000 * 1000,
      );
      final state = known[relative];
      if (state != null &&
          state.size == stat.size &&
          state.modifiedAt?.millisecondsSinceEpoch ==
              modified.millisecondsSinceEpoch) {
        report.unchanged++;
        continue;
      }
      pending.add(
        _Pending(
          relative,
          file.path,
          stat.size,
          modified,
          isNew: state == null,
        ),
      );
    }
    onProgress?.call(report);

    for (var i = 0; i < pending.length; i += batchSize) {
      final batch = pending.sublist(
        i,
        i + batchSize > pending.length ? pending.length : i + batchSize,
      );
      final paths = [for (final f in batch) f.path];
      final reader = _readTags;
      final results = await Isolate.run(() => _readAll(paths, reader));

      final upserts = <TrackUpsert>[];
      for (var j = 0; j < batch.length; j++) {
        final tags = results[j];
        if (tags == null) {
          report.failures.add(batch[j].relative);
          if (known[batch[j].relative] case final state?) {
            unavailable.add(state.id);
          }
          continue;
        }
        upserts.add((
          sourceId: batch[j].relative,
          tags: tags,
          fileSize: batch[j].size,
          modifiedAt: batch[j].modified,
          coverArtId: null,
        ));
        batch[j].isNew ? report.added++ : report.updated++;
      }
      await catalog.upsertTracks(TrackSource.local, upserts);
      onProgress?.call(report);
    }

    final gone = [
      for (final entry in known.entries)
        if (!seen.contains(entry.key)) entry.value.id,
    ];
    catalog.unavailableLocalIds = unavailable;
    await catalog.deleteTracks(gone);
    report.removed = gone.length;
    return report;
  }

  /// Dans l'isolate : `null` pour un fichier illisible ou un tag incohérent.
  static List<TrackTags?> _readAll(List<String> paths, TagReader read) => [
    for (final path in paths) _tryRead(path, read),
  ];

  static TrackTags? _tryRead(String path, TagReader read) {
    try {
      return read(path);
    } on FileSystemException {
      return null;
    } on RangeError {
      return null;
    }
  }

  /// Parcours récursif tolérant : un dossier illisible est ignoré au lieu
  /// d'interrompre l'analyse. Les fichiers cachés (« ._x.mp3 » de macOS) sont
  /// écartés.
  static Stream<File> _mp3Files(
    Directory dir,
    void Function(Directory) unreadable,
  ) async* {
    final List<FileSystemEntity> entries;
    try {
      entries = await dir.list(followLinks: false).toList();
    } on FileSystemException {
      unreadable(dir);
      return;
    }
    for (final entity in entries) {
      final name = p.basename(entity.path);
      if (name.startsWith('.')) continue;
      if (entity is Directory) {
        yield* _mp3Files(entity, unreadable);
      } else if (entity is File && name.toLowerCase().endsWith('.mp3')) {
        yield entity;
      }
    }
  }
}

class _Pending {
  _Pending(
    this.relative,
    this.path,
    this.size,
    this.modified, {
    required this.isNew,
  });

  final String relative;
  final String path;
  final int size;
  final DateTime modified;
  final bool isNew;
}
