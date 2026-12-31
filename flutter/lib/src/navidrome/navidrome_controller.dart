import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../catalog/catalog_database.dart';
import '../ui/strings.dart';
import 'navidrome_account.dart';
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
  static const _backupServer = 'navidrome.migration.server';
  static const _backupKey = 'navidrome.migration.apiKey';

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
      server =
          await _storage.read(key: _serverKey) ??
          (Platform.isIOS ? await _storage.read(key: _backupServer) : null);
      apiKey =
          await _storage.read(key: _apiKeyKey) ??
          (Platform.isIOS ? await _storage.read(key: _backupKey) : null);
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
      final server = credentials.server.toString();
      await _storage.write(key: _backupServer, value: server);
      await _storage.write(key: _backupKey, value: credentials.apiKey);
      if (await _storage.read(key: _backupServer) != server ||
          await _storage.read(key: _backupKey) != credentials.apiKey) {
        return;
      }
      await _storage.delete(key: _serverKey);
      await _storage.delete(key: _apiKeyKey);
      await write(credentials);
      await _clearBackup();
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

  Future<void> _clearBackup() async {
    await _storage.delete(key: _backupKey);
    await _storage.delete(key: _backupServer);
  }

  @override
  Future<void> clear() async {
    if (Platform.isIOS) await _clearBackup();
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
    NavidromeAccount? account,
    this.onCatalogChanged,
  }) : _clientFactory = clientFactory ?? SubsonicClient.new,
       _account = account ?? NavidromeAccount();

  final CatalogDatabase catalog;
  final NavidromeStore _store;
  final SubsonicClientFactory _clientFactory;
  final NavidromeAccount _account;
  final VoidCallback? onCatalogChanged;

  /// Supprime des fichiers hors ligne devenus orphelins (morceaux retirés du
  /// serveur) ; branché sur le gestionnaire de téléchargements.
  Future<void> Function(List<String> files)? removeOfflineFiles;

  /// Les changements de session invalident les URL déjà confiées au lecteur.
  Future<void> Function()? onSessionEnding;
  Future<void> Function()? clearDownloads;
  Set<int>? _removals;
  int get pendingRemovals => _removals?.length ?? 0;
  bool _offline = false;
  bool _disconnecting = false;
  bool get disconnecting => _disconnecting;
  bool _orphaned = false;
  bool get orphaned => _orphaned;

  void setOffline(bool value) {
    if (value == _offline) return;
    _offline = value;
    final previous = _client;
    if (previous != null) {
      if (value) {
        previous.close();
      } else {
        _client = _clientFactory(previous.credentials);
      }
    }
  }

  SubsonicClient? _client;
  var _loaded = false;
  var _keyRejected = false;
  var _syncing = false;
  var _connecting = false;
  var _synced = 0;
  String? _error;
  SyncReport? _lastReport;
  DateTime? _lastSync;

  SubsonicClient? get client =>
      _offline || _disconnecting || _keyRejected ? null : _client;
  bool get connected => _client != null;

  /// Vrai une fois le trousseau lu (au démarrage, [connected] vaut faux
  /// jusque-là).
  bool get loaded => _loaded;

  /// Le serveur a refusé la clé conservée (lecteur supprimé ou clé
  /// révoquée dans Navidrome) : il faut se reconnecter.
  bool get keyRejected => _keyRejected;
  Uri? get server => _client?.credentials.server;
  bool get syncing => _syncing;
  bool get connecting => _connecting;

  /// Morceaux reçus pendant la synchronisation en cours.
  int get synced => _synced;
  String? get error => _error;
  SyncReport? get lastReport => _lastReport;
  DateTime? get lastSync => _lastSync;

  /// Lit le serveur et la clé conservés. [freshInstall] : première
  /// exécution de l'appli ; le trousseau iOS survit à la suppression de
  /// l'appli, donc une clé trouvée sans aucun morceau Navidrome au catalogue
  /// vient d'une installation précédente et est oubliée.
  Future<void> load({bool freshInstall = false}) async {
    try {
      if (freshInstall &&
          (await catalog.sourceIds(TrackSource.navidrome)).isEmpty) {
        await _store.clear();
      }
      final credentials = await _store.read();
      if (credentials != null) {
        _client = _clientFactory(credentials);
        if (_offline) _client!.close();
      } else {
        _orphaned = (await catalog.sourceIds(TrackSource.navidrome)).isNotEmpty;
      }
    } on PlatformException {
      _orphaned = true;
      _error = S.navidromeStorageLocked;
    } on Exception {
      // Base illisible : l'appli démarre sans Navidrome plutôt que de
      // laisser une erreur non gérée au démarrage.
      _error = S.navidromeLoadFailed;
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  /// Crée une clé d'API pour cet appareil ([deviceName], nom du lecteur
  /// dans Navidrome) à partir de l'identifiant et du mot de passe, la
  /// vérifie, puis ne conserve qu'elle. Renvoie faux en cas d'échec
  /// ([error] dit pourquoi).
  Future<bool> signIn(
    String server,
    String username,
    String password, {
    required String deviceName,
  }) async {
    if (_connecting || _syncing || _offline || _disconnecting) return false;
    final uri = _parseServer(server);
    if (uri == null) return false;
    final user = username.trim();
    if (user.isEmpty || password.isEmpty) {
      _error = 'Indique ton identifiant et ton mot de passe.';
      notifyListeners();
      return false;
    }
    _connecting = true;
    _error = null;
    notifyListeners();
    try {
      final grant = await _account.createApiKey(
        server: uri,
        username: user,
        password: password,
        deviceName: deviceName,
      );
      final client = _clientFactory(
        SubsonicCredentials(server: uri, apiKey: grant.apiKey),
      );
      try {
        await client.ping();
      } on SubsonicException catch (e) {
        client.close();
        await grant.revoke();
        _error = e.isAuthError
            ? 'Ce serveur n’accepte pas les clés d’API '
                  '(Navidrome 0.65 ou plus récent requis).'
            : _describe(e);
        return false;
      }
      try {
        await _adopt(client);
      } on PlatformException {
        client.close();
        await grant.revoke();
        _error = S.navidromeKeyNotSaved;
        return false;
      }
      return true;
    } on NavidromeAccountException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _connecting = false;
      notifyListeners();
    }
  }

  /// Vérifie le serveur et une clé d'API existante, les conserve, puis
  /// synchronise. Renvoie faux en cas d'échec ([error] dit pourquoi).
  Future<bool> connect(String server, String apiKey) async {
    if (_connecting || _syncing || _offline || _disconnecting) return false;
    final key = apiKey.trim();
    final uri = _parseServer(server);
    if (uri == null) return false;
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
      await _adopt(client);
    } on PlatformException {
      client.close();
      _error = S.navidromeKeyNotSaved;
      return false;
    } on SubsonicException catch (e) {
      client.close();
      _error = _describe(e);
      return false;
    } finally {
      _connecting = false;
      notifyListeners();
    }
    return true;
  }

  Uri? _parseServer(String server) {
    try {
      final uri = SubsonicClient.parseServer(server);
      if (_orphaned || (this.server != null && this.server != uri)) {
        throw const FormatException(S.navidromeChangeServer);
      }
      return uri;
    } on FormatException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<void> _adopt(SubsonicClient client) async {
    if (_client != null) {
      await onSessionEnding?.call();
    }
    await _store.write(client.credentials);
    _client?.close();
    _removals = null;
    _client = client;
    _keyRejected = false;
    notifyListeners();
    unawaited(sync());
  }

  /// Synchronise le catalogue ; pendant une synchronisation, renvoie celle
  /// en cours.
  Future<void> sync() => _startSync();

  Future<void> confirmRemovals() => _startSync(confirmed: _removals);

  Future<void> _startSync({Set<int>? confirmed}) {
    final running = _running;
    if (running != null) return running;
    final client = this.client;
    if (client == null) return Future.value();
    return _running = _sync(
      client,
      confirmed,
    ).whenComplete(() => _running = null);
  }

  Future<void>? _running;

  Future<void> _sync(SubsonicClient client, Set<int>? confirmed) async {
    _removals = null;
    _syncing = true;
    _synced = 0;
    _error = null;
    notifyListeners();

    try {
      _lastReport =
          await NavidromeSync(
            catalog,
            client,
            removeOfflineFiles: removeOfflineFiles,
          ).sync(
            confirmedRemovals: confirmed,
            onProgress: (report) {
              _synced = report.songs;
              notifyListeners();
            },
          );
      _lastSync = DateTime.now();
    } on RemovalConfirmation catch (e) {
      _removals = e.ids;
      _error = S.navidromeRemovalsPending(e.ids.length);
    } on SubsonicException catch (e) {
      if (!client.closed) {
        _error = _describe(e);
        _keyRejected = e.isAuthError;
      }
    } on TypeError {
      _error = S.navidromeInvalidMetadata;
    } on Exception {
      if (!client.closed) {
        _error = S.navidromeSyncFailed;
      }
    } finally {
      _syncing = false;
      notifyListeners();
      onCatalogChanged?.call();
    }
  }

  /// Oublie le serveur et la clé, et retire ses morceaux du catalogue.
  Future<void> disconnect() async {
    if (_connecting || _disconnecting) return;
    _disconnecting = true;
    _client?.close();
    notifyListeners();
    try {
      await onSessionEnding?.call();
      await _running;
      await clearDownloads?.call();
      await catalog.deleteSource(TrackSource.navidrome);
      await _store.clear();
      _client = null;
      _orphaned = false;
      _lastReport = null;
      _lastSync = null;
      _removals = null;
      _error = null;
      _keyRejected = false;
    } on Exception {
      _error = S.navidromeDisconnectFailed;
      if (_client != null && !_offline) {
        _client = _clientFactory(_client!.credentials);
      }
    } finally {
      _disconnecting = false;
      notifyListeners();
      onCatalogChanged?.call();
    }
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
