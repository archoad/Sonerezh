import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show StreamedResponse;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../catalog/catalog_database.dart';
import '../navidrome/navidrome_controller.dart';
import '../navidrome/subsonic_client.dart';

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
  var _pumping = false;
  var _prepared = false;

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
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    if (value == _enabled) return;
    _enabled = value;
    catalog.streamingHidden = value;
    if (value) _cancelQueue();
    await _preferences.setBool(_enabledKey, value);
    notifyListeners();
    onCatalogChanged?.call();
  }

  File fileOf(String name) => File(p.join(directory.path, name));

  File artworkOf(String coverArtId) =>
      File(p.join(directory.path, 'art', '${_safe(coverArtId)}.img'));

  /// Ajoute à la file les morceaux Navidrome pas encore téléchargés.
  void download(Iterable<TrackRow> rows) {
    if (_enabled || !navidrome.connected) return;
    for (final row in rows) {
      if (row.source != TrackSource.navidrome || row.offlineFile != null) {
        continue;
      }
      if (_pending.add(row.id)) _queue.add(row);
    }
    _error = null;
    notifyListeners();
    unawaited(_pump());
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
    _cancelQueue();
    await catalog.clearOfflineFiles();
    if (await directory.exists()) {
      await for (final entry in directory.list()) {
        await entry.delete(recursive: true);
      }
    }
    notifyListeners();
    onCatalogChanged?.call();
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
    _queue.clear();
    _pending.removeWhere((id) => id != _active?.id);
    notifyListeners();
  }

  Future<void> _pump() async {
    if (_pumping) return;
    _pumping = true;
    try {
      await _prepare();
      while (_queue.isNotEmpty) {
        final client = navidrome.client;
        if (client == null || _enabled) {
          _cancelQueue();
          break;
        }
        final row = _queue.removeAt(0);
        _active = row;
        _received = 0;
        _expected = row.fileSize;
        notifyListeners();
        try {
          await _download(row, client);
          onCatalogChanged?.call();
        } on _DownloadException catch (e) {
          _error = e.message;
          // Réseau coupé ou clé refusée : inutile d'insister sur la suite.
          if (e.fatal) _cancelQueue();
        } finally {
          _pending.remove(row.id);
          _active = null;
          notifyListeners();
        }
      }
    } finally {
      _pumping = false;
    }
  }

  Future<void> _prepare() async {
    if (_prepared) return;
    await Directory(p.join(directory.path, 'art')).create(recursive: true);
    await excludeFromBackup?.call(directory.path);
    _prepared = true;
  }

  Future<void> _download(TrackRow row, SubsonicClient client) async {
    final response = await _request(client, client.downloadUri(row.sourceId));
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
    final name = '${_safe(row.sourceId)}.${_extensionFor(type)}';
    final part = fileOf('$name.part');
    final sink = part.openWrite();
    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);
        _received += chunk.length;
        notifyListeners();
      }
      await sink.close();
    } on Exception {
      await sink.close();
      await _delete(part);
      throw const _DownloadException(
        'Téléchargement interrompu : connexion perdue.',
        fatal: true,
      );
    }
    await part.rename(fileOf(name).path);

    final cover = row.coverArtId;
    if (cover != null) {
      final art = artworkOf(cover);
      if (!await art.exists()) {
        final bytes = await client.coverArt(cover);
        if (bytes != null) await art.writeAsBytes(bytes, flush: true);
      }
    }
    await catalog.setOfflineFile(row.id, name);
  }

  static Future<StreamedResponse> _request(
    SubsonicClient client,
    Uri uri,
  ) async {
    try {
      return await client.send(uri).timeout(const Duration(seconds: 30));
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
