import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

/// Échec de la création d'une clé ; le message, en français, ne contient ni
/// le mot de passe, ni le jeton de session, ni la clé.
class NavidromeAccountException implements Exception {
  const NavidromeAccountException(this.message);

  final String message;

  @override
  String toString() => 'NavidromeAccountException: $message';
}

/// Clé d'API créée sur le serveur, avec de quoi la retirer si elle ne sert
/// finalement pas (vérification échouée).
class ApiKeyGrant {
  const ApiKeyGrant(this.apiKey, this._revoke);

  final String apiKey;
  final Future<void> Function() _revoke;

  /// Supprime le lecteur et sa clé ; sans effet si le serveur refuse.
  Future<void> revoke() => _revoke();
}

/// Crée une clé d'API à partir de l'identifiant et du mot de passe, par
/// l'API native de Navidrome (0.65 et plus) : `POST /auth/login` donne un
/// jeton de session, puis `POST /api/player` enregistre un lecteur portant
/// une clé tirée ici (le serveur n'en garde que l'empreinte). Le mot de
/// passe ne sert qu'à la première requête et n'est conservé nulle part.
class NavidromeAccount {
  NavidromeAccount({http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  static const _timeout = Duration(seconds: 30);

  /// Préfixe et longueur imposés par Navidrome (`nds_` + 22 caractères).
  static const apiKeyPrefix = 'nds_';
  static const _alphabet =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
  static const _keyLength = 22;

  final http.Client _http;

  /// Clé au format de Navidrome, tirée par un générateur cryptographique ;
  /// les octets ≥ 248 sont écartés pour que chaque caractère soit
  /// équiprobable (248 = 4 × 62), comme dans l'interface web.
  static String generateApiKey([Random? random]) {
    final rng = random ?? Random.secure();
    final key = StringBuffer(apiKeyPrefix);
    var count = 0;
    while (count < _keyLength) {
      final b = rng.nextInt(256);
      if (b < 248) {
        key.write(_alphabet[b % 62]);
        count++;
      }
    }
    return key.toString();
  }

  Future<ApiKeyGrant> createApiKey({
    required Uri server,
    required String username,
    required String password,
    required String deviceName,
    String client = 'Sonerezh',
  }) async {
    final token = await _login(server, username, password);
    final apiKey = generateApiKey();
    final response = await _send(
      () => _http.post(
        _url(server, '/api/player'),
        headers: _headers(token),
        body: jsonEncode({
          'name': deviceName,
          'client': client,
          'apiKey': apiKey,
        }),
      ),
    );
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const NavidromeAccountException(
        'Le serveur refuse la création de la clé d’API.',
      );
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw NavidromeAccountException(
        'Création de la clé d’API impossible '
        '(réponse HTTP ${response.statusCode}).',
      );
    }
    final id = _field(response, 'id');
    return ApiKeyGrant(apiKey, () async {
      if (id == null) return;
      try {
        await _http
            .delete(_url(server, '/api/player/$id'), headers: _headers(token))
            .timeout(_timeout);
      } on Object {
        // Clé inutilisée : elle reste visible dans les lecteurs de Navidrome.
      }
    });
  }

  Future<String> _login(Uri server, String username, String password) async {
    final response = await _send(
      () => _http.post(
        _url(server, '/auth/login'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      ),
    );
    switch (response.statusCode) {
      case 200:
        break;
      case 401:
        throw const NavidromeAccountException(
          'Identifiant ou mot de passe incorrect.',
        );
      case 429:
        throw const NavidromeAccountException(
          'Trop de tentatives : réessaie dans quelques minutes.',
        );
      case 404:
        throw const NavidromeAccountException(
          'Aucun serveur Navidrome à cette adresse.',
        );
      default:
        throw NavidromeAccountException(
          'Connexion refusée (réponse HTTP ${response.statusCode}).',
        );
    }
    final token = _field(response, 'token');
    if (token == null || token.isEmpty) {
      throw const NavidromeAccountException(
        'Aucun serveur Navidrome à cette adresse.',
      );
    }
    return token;
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw const NavidromeAccountException('Le serveur ne répond pas.');
    } on http.ClientException catch (e) {
      throw NavidromeAccountException('Serveur injoignable (${e.message}).');
    }
  }

  static Uri _url(Uri server, String path) =>
      server.replace(path: '${server.path}$path');

  static Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'X-ND-Authorization': 'Bearer $token',
  };

  static String? _field(http.Response response, String name) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final value = body is Map<String, dynamic> ? body[name] : null;
      return value is String ? value : null;
    } on FormatException {
      return null;
    }
  }
}
