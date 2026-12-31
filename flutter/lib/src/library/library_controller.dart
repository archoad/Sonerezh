import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../catalog/catalog_database.dart';
import 'library_location.dart';
import 'local_library_scanner.dart';

/// Dossier de la bibliothèque locale et analyses.
class LibraryController extends ChangeNotifier {
  LibraryController({
    required this.catalog,
    required this._preferences,
    LibraryLocation? location,
    LocalLibraryScanner? scanner,
    this.onCatalogChanged,
  }) : location = location ?? const DesktopLibraryLocation(),
       _scanner = scanner ?? LocalLibraryScanner(catalog);

  static const _rootKey = 'library.root';

  final CatalogDatabase catalog;
  final LibraryLocation location;
  final SharedPreferencesAsync _preferences;
  final LocalLibraryScanner _scanner;

  /// Appelé quand le catalogue a changé (fin d'analyse, et pendant une longue
  /// analyse pour afficher les premiers morceaux).
  final VoidCallback? onCatalogChanged;

  String? _root;
  bool _scanning = false;
  int _scanned = 0;
  ScanReport? _lastReport;
  bool _rootUnreadable = false;
  AccessStatus _access = AccessStatus.granted;

  /// Dossier de la bibliothèque, ou `null` tant qu'il n'est pas choisi.
  String? get root => _root;
  bool get scanning => _scanning;
  int get scanned => _scanned;
  ScanReport? get lastReport => _lastReport;
  AccessStatus get access => _access;

  /// Vrai si le dossier mémorisé n'est plus lisible (disque absent, accès
  /// sandbox perdu) : il faut le choisir à nouveau.
  bool get rootUnreadable => _rootUnreadable;

  var _requestingAccess = false;

  Future<void> load() async {
    final fixed = await location.fixedRoot();
    if (fixed != null) {
      try {
        await Directory(fixed).create(recursive: true);
      } on FileSystemException {
        // Pas encore autorisé (Android) : scan() le signalera.
      }
      _root = fixed;
    } else {
      _root = await _preferences.getString(_rootKey);
    }
    catalog.localAvailable = _root != null;
    // Lisibilité et autorisations sont vérifiées par scan(), lancé au
    // démarrage : sous Android, le dossier est illisible avant l'autorisation.
    notifyListeners();
  }

  Future<void> setRoot(String path) async {
    _root = path;
    _rootUnreadable = false;
    await _preferences.setString(_rootKey, path);
    notifyListeners();
    await scan();
  }

  /// Redemande l'accès (après un refus), puis analyse.
  Future<void> retryAccess() async {
    if (_access == AccessStatus.permanentlyDenied) {
      await location.openSettings();
    }
    await scan();
  }

  /// Au retour dans l'application : réanalyse si l'accès est accordé (il a
  /// pu l'être dans les réglages entre-temps), sans jamais le redemander.
  /// La boîte de dialogue d'autorisation met elle-même l'application en
  /// pause : redemander ici la ferait réapparaître en boucle.
  Future<void> resume() async {
    if (_root == null || _scanning || _requestingAccess) return;
    if (await location.hasAccess()) {
      await scan();
    } else if (_access == AccessStatus.granted) {
      _access = AccessStatus.denied;
      _hideLocal();
    }
  }

  void _hideLocal() {
    catalog.localAvailable = false;
    notifyListeners();
    onCatalogChanged?.call();
  }

  Future<void> scan() async {
    final root = _root;
    if (root == null || _scanning || _requestingAccess) return;
    _requestingAccess = true;
    try {
      _access = await location.ensureAccess();
    } finally {
      _requestingAccess = false;
    }
    if (_access != AccessStatus.granted) {
      _hideLocal();
      return;
    }
    if (!_isReadable(root)) {
      _rootUnreadable = true;
      _hideLocal();
      return;
    }
    _rootUnreadable = false;
    catalog.localAvailable = true;
    _scanning = true;
    _scanned = 0;
    var refreshedAt = 0;
    notifyListeners();
    try {
      _lastReport = await _scanner.scan(
        root,
        onProgress: (report) {
          _scanned = report.scanned;
          notifyListeners();
          // Montre les premiers morceaux d'une longue analyse sans recharger
          // le navigateur à chaque paquet.
          final written = report.added + report.updated;
          if (written - refreshedAt >= 1000) {
            refreshedAt = written;
            onCatalogChanged?.call();
          }
        },
      );
    } finally {
      _scanning = false;
      notifyListeners();
      onCatalogChanged?.call();
    }
  }

  /// Chemin absolu d'un morceau local.
  String? pathOf(TrackRow track) =>
      track.source == TrackSource.local ? pathOfLocal(track.sourceId) : null;

  /// Chemin absolu d'un morceau local d'après son chemin relatif.
  String? pathOfLocal(String sourceId) {
    final root = _root;
    if (root == null || !catalog.localAvailable) return null;
    return p.joinAll([root, ...sourceId.split('/')]);
  }

  static bool _isReadable(String path) {
    try {
      Directory(path).listSync(followLinks: false).take(1).toList();
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
