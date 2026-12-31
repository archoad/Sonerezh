import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show StreamedResponse;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../catalog/catalog_database.dart';
import '../navidrome/navidrome_controller.dart';
import '../navidrome/subsonic_client.dart';
import '../ui/strings.dart';

/// Écoute hors ligne : téléchargement de morceaux Navidrome et mode hors
/// ligne, qui masque ce qui demande le réseau.
class OfflineController extends ChangeNotifier {
  OfflineController({
    required this.catalog,
    required this.navidrome,
    required this.directory,
    required this._preferences,
    this.excludeFromBackup,
    this.onCatalogChanged,
  });

  static const _enabledKey = 'offline.enabled';

  final CatalogDatabase catalog;
  final NavidromeController navidrome;

  /// Dossier des fichiers téléchargés (pochettes dans `art/`).
  final Directory directory;
  final SharedPreferencesAsync _preferences;

  /// Exclut le dossier des sauvegardes (iCloud sous iOS).
  final Future<void> Function(String path)? excludeFromBackup;
  final VoidCallback? onCatalogChanged;

  var _enabled = false;
  final _queue = <TrackRow>[];
  final _pending = <int>{};
  TrackRow? _active;
  var _received = 0;
  int? _expected;
  String? _error;
  Future<void>? _running;
  Completer<void>? _abort;
  bool _clearing = false;
  Future<void> Function()? onStreamingDisabled;

  /// Mode hors ligne : seule la musique locale et téléchargée est visible,
  /// sans appel au serveur.
  bool get enabled => _enabled;
  bool get downloading => _active != null;

  /// Morceaux en attente ou en cours de téléchargement.
  int get pendingCount => _pending.length;
  bool isPending(int trackId) => _pending.contains(trackId);

  /// Progression du morceau en cours, entre 0 et 1 (`null` si inconnue).
  double? get progress {
    final expected = _expected;
    if (_active == null || expected == null || expected <= 0) return null;
    return (_received / expected).clamp(0, 1).toDouble();
  }

  String? get error => _error;

  Future<void> load() async {
    _enabled = await _preferences.getBool(_enabledKey) ?? false;
    catalog.streamingHidden = _enabled;
    navidrome.setOffline(_enabled);
    // Après une restauration, la base peut survivre sans les fichiers.
    final files = await catalog.offlineFiles();
    if (files.isNotEmpty) {
      try {
        final present = <String>{};
        if (await directory.exists()) {
          await for (final entry in directory.list(followLinks: false)) {
            if (entry is File) present.add(p.basename(entry.path));
          }
        }
        await catalog.forgetDownloads(
          files.where((name) => !present.contains(name)),
        );
      } on FileSystemException {
        _error = S.offlineStorageUnavailable;
      }
    }
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    if (value == _enabled) return;
    _enabled = value;
    catalog.streamingHidden = value;
    navidrome.setOffline(value);
    if (value) {
      _cancelQueue();
      await onStreamingDisabled?.call();
    }
    await _preferences.setBool(_enabledKey, value);
    notifyListeners();
    onCatalogChanged?.call();
  }

  File fileOf(String name) => File(p.join(directory.path, name));

  File artworkOf(String coverArtId) =>
      File(p.join(directory.path, 'art', '${_safe(coverArtId)}.img'));

  /// Ajoute à la file les morceaux Navidrome pas encore téléchargés.
  void download(Iterable<TrackRow> rows) {
    if (_enabled || _clearing || navidrome.client == null) return;
    for (final row in rows) {
      if (row.source != TrackSource.navidrome || row.offlineFile != null) {
        continue;
      }
      if (_pending.add(row.id)) _queue.add(row);
    }
    _error = null;
    notifyListeners();
    _running ??= _pump().whenComplete(() => _running = null);
  }

  /// Retire des morceaux de l'appareil (et de la file d'attente).
  Future<void> remove(Iterable<TrackRow> rows) async {
    for (final row in rows) {
      _queue.removeWhere((r) => r.id == row.id);
      if (_active?.id != row.id) _pending.remove(row.id);
      final file = row.offlineFile;
      if (file == null) continue;
      await _delete(fileOf(file));
      await catalog.setOfflineFile(row.id, null);
    }
    notifyListeners();
    onCatalogChanged?.call();
  }

  /// Supprime tous les téléchargements.
  Future<void> removeAll() async {
    if (_clearing) return;
    _clearing = true;
    try {
      _cancelQueue();
      await _running;
      await catalog.clearOfflineFiles();
      if (await directory.exists()) {
        await for (final entry in directory.list()) {
          await entry.delete(recursive: true);
        }
      }
      _error = null;
    } on FileSystemException {
      _error = S.offlineRemoveFailed;
      rethrow;
    } finally {
      _clearing = false;
      notifyListeners();
      onCatalogChanged?.call();
    }
  }

  /// Supprime des fichiers devenus orphelins (morceaux retirés du serveur).
  Future<void> deleteFiles(List<String> files) async {
    for (final name in files) {
      await _delete(fileOf(name));
    }
  }

  /// Nombre de fichiers téléchargés et place occupée.
  Future<({int files, int bytes})> usage() async {
    var files = 0;
    var bytes = 0;
    for (final name in await catalog.offlineFiles()) {
      final file = fileOf(name);
      if (await file.exists()) {
        files++;
        bytes += await file.length();
      }
    }
    return (files: files, bytes: bytes);
  }

  void _cancelQueue() {
    final abort = _abort;
    if (abort != null && !abort.isCompleted) abort.complete();
    _queue.clear();
    _pending.removeWhere((id) => id != _active?.id);
    notifyListeners();
  }

  Future<void> _pump() async {
    try {
      await Directory(p.join(directory.path, 'art')).create(recursive: true);
      await excludeFromBackup?.call(directory.path);
      while (_queue.isNotEmpty) {
        final client = navidrome.client;
        if (client == null || _enabled) {
          _cancelQueue();
          break;
        }
        final row = _queue.removeAt(0);
        final abort = _abort = Completer<void>();
        _active = row;
        _received = 0;
        _expected = row.fileSize;
        notifyListeners();
        try {
          await _download(row, client, abort);
          if (_queue.isEmpty || _queue.length % 10 == 0) {
            onCatalogChanged?.call();
          }
        } on _DownloadException catch (e) {
          if (abort.isCompleted || client.closed) break;
          _error = e.message;
          // Réseau coupé ou clé refusée : inutile d'insister sur la suite.
          if (e.fatal) _cancelQueue();
        } finally {
          _abort = null;
          _pending.remove(row.id);
          _active = null;
          notifyListeners();
        }
      }
    } on Exception {
      _error = S.offlineSaveFailed;
      _cancelQueue();
    } finally {
      if (_queue.isNotEmpty) _cancelQueue();
      if (_error != null) onCatalogChanged?.call();
    }
  }

  Future<void> _download(
    TrackRow row,
    SubsonicClient client,
    Completer<void> abort,
  ) async {
    bool cancelled() => abort.isCompleted || client.closed || _enabled;
    if (cancelled()) return;
    final response = await _request(
      client,
      client.downloadUri(row.sourceId),
      abort.future,
    );
    final type = response.headers['content-type'] ?? '';
    if (response.statusCode != 200 ||
        type.contains('json') ||
        type.contains('xml') ||
        type.startsWith('text/')) {
      // Navidrome signale une erreur Subsonic par un document JSON ou XML.
      await response.stream.drain<void>();
      throw _DownloadException(
        'Téléchargement refusé par le serveur (HTTP ${response.statusCode}).',
        fatal: response.statusCode == 401 || response.statusCode == 403,
      );
    }
    _expected = response.contentLength ?? row.fileSize;
    final name =
        'track-${row.id}-${DateTime.now().microsecondsSinceEpoch}.${_extensionFor(type)}';
    final part = fileOf('$name.part');
    final target = fileOf(name);
    var renamed = false;
    var attached = false;
    try {
      final sink = await part.open(mode: FileMode.write);
      try {
        await for (final chunk in response.stream.timeout(
          const Duration(seconds: 30),
        )) {
          if (cancelled()) return;
          await sink.writeFrom(chunk);
          _received += chunk.length;
          notifyListeners();
        }
      } on FileSystemException {
        rethrow;
      } on Exception {
        if (cancelled()) return;
        throw const _DownloadException(S.downloadInterrupted, fatal: true);
      } finally {
        await sink.close();
      }
      if (cancelled()) return;
      if (_received == 0 ||
          (_expected != null && _expected! > 0 && _received != _expected)) {
        throw const _DownloadException(S.downloadIncomplete, fatal: false);
      }
      final cover = row.coverArtId;
      if (cover != null) {
        final art = artworkOf(cover);
        if (!await art.exists() && !cancelled()) {
          final bytes = await client.coverArt(cover);
          if (bytes != null && !cancelled()) {
            await art.parent.create(recursive: true);
            await art.writeAsBytes(bytes, flush: true);
          }
        }
      }
      if (cancelled()) return;
      await part.rename(target.path);
      renamed = true;
      if (cancelled()) return;
      attached = await catalog.attachDownload(row, name);
    } finally {
      if (!attached) await _delete(renamed ? target : part);
    }
  }

  static Future<StreamedResponse> _request(
    SubsonicClient client,
    Uri uri,
    Future<void> abort,
  ) async {
    try {
      return await client
          .send(uri, abort: abort)
          .timeout(const Duration(seconds: 30));
    } on Exception {
      throw const _DownloadException('Serveur injoignable.', fatal: true);
    }
  }

  static String _extensionFor(String contentType) {
    final type = contentType.split(';').first.trim().toLowerCase();
    return switch (type) {
      'audio/flac' || 'audio/x-flac' => 'flac',
      'audio/mp4' || 'audio/x-m4a' || 'audio/aac' => 'm4a',
      'audio/ogg' => 'ogg',
      'audio/wav' || 'audio/x-wav' => 'wav',
      _ => 'mp3',
    };
  }

  /// Nom de fichier sûr à partir d'un identifiant du serveur.
  static String _safe(String id) =>
      id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

  static Future<void> _delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Déjà absent ou verrouillé : sans conséquence pour le catalogue.
    }
  }
}

class _DownloadException implements Exception {
  const _DownloadException(this.message, {required this.fatal});

  final String message;
  final bool fatal;
}
