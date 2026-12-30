import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../catalog/catalog_database.dart';
import 'navidrome_sync.dart';
import 'subsonic_client.dart';

/// Conservation du serveur et de la clé d'API.
abstract class NavidromeStore {
  Future<SubsonicCredentials?> read();
  Future<void> write(SubsonicCredentials credentials);
  Future<void> clear();
}

/// Trousseau du système (Keychain, Keystore Android, gestionnaire
/// d'identifiants Windows) : la clé n'est jamais écrite en clair.
class SecureNavidromeStore implements NavidromeStore {
  const SecureNavidromeStore();

  static const _serverKey = 'navidrome.server';
  static const _apiKeyKey = 'navidrome.apiKey';

  /// Marque des éléments réécrits avec l'accessibilité [_iosOptions].
  static const _migratedKey = 'navidrome.firstUnlock';

  // iOS : lisible dès le premier déverrouillage, pour que CarPlay démarre
  // l'appli téléphone verrouillé (accessibilité par défaut : appareil
  // déverrouillé seulement). Pas de sauvegarde vers un autre appareil.
  static const _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  // Trousseau classique sous macOS : le trousseau « protection des données »
  // exige un groupe d'accès signé, absent des versions de développement.
  static const _storage = FlutterSecureStorage(
    iOptions: _iosOptions,
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<SubsonicCredentials?> read() async {
    final String? server;
    final String? apiKey;
    try {
      server = await _storage.read(key: _serverKey);
      apiKey = await _storage.read(key: _apiKeyKey);
    } on PlatformException {
      // Éléments d'avant la migration, illisibles téléphone verrouillé :
      // réessai au déverrouillage.
      if (!Platform.isIOS || !await _waitForUnlock()) rethrow;
      return read();
    }
    if (server == null || apiKey == null) return null;
    final uri = Uri.tryParse(server);
    if (uri == null || uri.scheme != 'https') return null;
    final credentials = SubsonicCredentials(server: uri, apiKey: apiKey);
    if (Platform.isIOS && await _storage.read(key: _migratedKey) == null) {
      await _migrate(credentials);
    }
    return credentials;
  }

  /// Réécrit les éléments sous la nouvelle accessibilité (la suppression
  /// du greffon couvre toutes les accessibilités).
  Future<void> _migrate(SubsonicCredentials credentials) async {
    try {
      await _storage.delete(key: _serverKey);
      await _storage.delete(key: _apiKeyKey);
      await write(credentials);
    } on PlatformException {
      // Nouvel essai au prochain démarrage.
    }
  }

  /// Attend le déverrouillage si le téléphone est verrouillé ; faux s'il
  /// ne l'était pas (l'échec a une autre cause).
  static Future<bool> _waitForUnlock() async {
    if (await _storage.isCupertinoProtectedDataAvailable() ?? true) {
      return false;
    }
    final changes = _storage.onCupertinoProtectedDataAvailabilityChanged;
    if (changes == null) return false;
    await changes.firstWhere((available) => available);
    return true;
  }

  @override
  Future<void> write(SubsonicCredentials credentials) async {
    await _storage.write(key: _serverKey, value: credentials.server.toString());
    await _storage.write(key: _apiKeyKey, value: credentials.apiKey);
    await _storage.write(key: _migratedKey, value: '1');
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _apiKeyKey);
    await _storage.delete(key: _serverKey);
    await _storage.delete(key: _migratedKey);
  }
}

typedef SubsonicClientFactory = SubsonicClient Function(
  SubsonicCredentials credentials,
);

/// Connexion à Navidrome et synchronisation du catalogue.
class NavidromeController extends ChangeNotifier {
  NavidromeController({
    required this.catalog,
    required this._store,
    SubsonicClientFactory? clientFactory,
    this.onCatalogChanged,
  }) : _clientFactory = clientFactory ?? SubsonicClient.new;

  /// Serveur proposé à la première connexion.
  static const defaultServer = 'https://music.archoad.io';

  final CatalogDatabase catalog;
  final NavidromeStore _store;
  final SubsonicClientFactory _clientFactory;
  final VoidCallback? onCatalogChanged;

  /// Supprime des fichiers hors ligne devenus orphelins (morceaux retirés du
  /// serveur) ; branché sur le gestionnaire de téléchargements.
  Future<void> Function(List<String> files)? removeOfflineFiles;

  SubsonicClient? _client;
  var _syncing = false;
  var _connecting = false;
  var _synced = 0;
  String? _error;
  SyncReport? _lastReport;
  DateTime? _lastSync;

  SubsonicClient? get client => _client;
  bool get connected => _client != null;
  Uri? get server => _client?.credentials.server;
  bool get syncing => _syncing;
  bool get connecting => _connecting;

  /// Morceaux reçus pendant la synchronisation en cours.
  int get synced => _synced;
  String? get error => _error;
  SyncReport? get lastReport => _lastReport;
  DateTime? get lastSync => _lastSync;

  Future<void> load() async {
    final credentials = await _store.read();
    if (credentials != null) _client = _clientFactory(credentials);
    notifyListeners();
  }

  /// Vérifie le serveur et la clé, les conserve, puis synchronise. Renvoie
  /// faux en cas d'échec ([error] dit pourquoi).
  Future<bool> connect(String server, String apiKey) async {
    if (_connecting) return false;
    final key = apiKey.trim();
    final Uri uri;
    try {
      uri = SubsonicClient.parseServer(server);
    } on FormatException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
    if (key.isEmpty) {
      _error = 'Indique la clé d’API.';
      notifyListeners();
      return false;
    }
    _connecting = true;
    _error = null;
    notifyListeners();
    final client = _clientFactory(
      SubsonicCredentials(server: uri, apiKey: key),
    );
    try {
      await client.ping();
      await _store.write(client.credentials);
    } on SubsonicException catch (e) {
      client.close();
      _error = _describe(e);
      return false;
    } finally {
      _connecting = false;
      notifyListeners();
    }
    _client?.close();
    _client = client;
    notifyListeners();
    unawaited(sync());
    return true;
  }

  /// Synchronise le catalogue ; pendant une synchronisation, renvoie celle
  /// en cours.
  Future<void> sync() {
    final running = _running;
    if (running != null) return running;
    final client = _client;
    if (client == null) return Future.value();
    return _running = _sync(client).whenComplete(() => _running = null);
  }

  Future<void>? _running;

  Future<void> _sync(SubsonicClient client) async {
    _syncing = true;
    _synced = 0;
    _error = null;
    notifyListeners();
    var refreshedAt = 0;
    try {
      _lastReport =
          await NavidromeSync(
            catalog,
            client,
            removeOfflineFiles: removeOfflineFiles,
          ).sync(
            onProgress: (report) {
              _synced = report.songs;
              notifyListeners();
              if (report.songs - refreshedAt >= 2000) {
                refreshedAt = report.songs;
                onCatalogChanged?.call();
              }
            },
          );
      _lastSync = DateTime.now();
    } on SubsonicException catch (e) {
      _error = _describe(e);
    } finally {
      _syncing = false;
      notifyListeners();
      onCatalogChanged?.call();
    }
  }

  /// Oublie le serveur et la clé, et retire ses morceaux du catalogue.
  Future<void> disconnect() async {
    if (_syncing) return;
    await _store.clear();
    _client?.close();
    _client = null;
    _lastReport = null;
    _lastSync = null;
    _error = null;
    await catalog.deleteSource(TrackSource.navidrome);
    notifyListeners();
    onCatalogChanged?.call();
  }

  static String _describe(SubsonicException e) {
    if (e.code == 44) return 'Clé d’API refusée (inconnue ou révoquée).';
    if (e.isAuthError) return 'Identifiants refusés par le serveur.';
    return e.message;
  }

  @override
  void dispose() {
    _client?.close();
    super.dispose();
  }
}
