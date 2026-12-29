import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Erreur renvoyée par le serveur (`subsonic-response.error`) ou survenue en
/// lui parlant. Le message ne contient jamais la clé d'API.
class SubsonicException implements Exception {
  const SubsonicException(this.code, this.message);

  /// Code d'erreur Subsonic ; 0 pour une erreur réseau ou de format.
  final int code;
  final String message;

  /// 44 : clé d'API inconnue ou révoquée ; 40 et 41 : identifiants refusés.
  bool get isAuthError => code == 40 || code == 41 || code == 44;

  @override
  String toString() => 'SubsonicException($code): $message';
}

/// Serveur et clé d'API (extension OpenSubsonic `apiKeyAuthentication`).
class SubsonicCredentials {
  const SubsonicCredentials({required this.server, required this.apiKey});

  /// Adresse du serveur, toujours en HTTPS.
  final Uri server;
  final String apiKey;
}

/// Informations du serveur renvoyées par `ping`.
class ServerInfo {
  const ServerInfo({
    required this.type,
    required this.version,
    required this.openSubsonic,
  });

  final String? type;
  final String? version;
  final bool openSubsonic;
}

/// Client minimal de l'API Subsonic / OpenSubsonic, authentifié par clé
/// d'API : aucun mot de passe, ni jeton dérivé, n'est conservé.
class SubsonicClient {
  SubsonicClient(this.credentials, {http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  static const apiVersion = '1.16.1';
  static const clientName = 'Sonerezh';
  static const _timeout = Duration(seconds: 30);

  final SubsonicCredentials credentials;
  final http.Client _http;

  /// Vérifie et normalise l'adresse saisie : HTTPS obligatoire, sans
  /// paramètres ; `music.example.org` devient `https://music.example.org`.
  static Uri parseServer(String input) {
    var text = input.trim();
    if (!text.contains('://')) text = 'https://$text';
    final uri = Uri.tryParse(text);
    if (uri == null || uri.host.isEmpty) {
      throw const FormatException('Adresse de serveur invalide.');
    }
    if (uri.scheme != 'https') {
      throw const FormatException('Le serveur doit être en HTTPS.');
    }
    var path = uri.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return Uri(scheme: 'https', host: uri.host, port: uri.port, path: path);
  }

  /// URL d'une méthode de l'API, clé comprise : à ne jamais journaliser.
  Uri endpoint(String method, [Map<String, String> params = const {}]) {
    final server = credentials.server;
    return server.replace(
      path: '${server.path}/rest/$method',
      queryParameters: {
        ...params,
        'apiKey': credentials.apiKey,
        'v': apiVersion,
        'c': clientName,
      },
    );
  }

  Future<Map<String, dynamic>> _call(
    String method, [
    Map<String, String> params = const {},
  ]) async {
    final http.Response response;
    try {
      response = await _http
          .get(endpoint(method, {...params, 'f': 'json'}))
          .timeout(_timeout);
    } on TimeoutException {
      throw const SubsonicException(0, 'Le serveur ne répond pas.');
    } on http.ClientException catch (e) {
      throw SubsonicException(0, 'Serveur injoignable (${e.message}).');
    }
    if (response.statusCode != 200) {
      throw SubsonicException(0, 'Réponse HTTP ${response.statusCode}.');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const SubsonicException(0, 'Réponse illisible du serveur.');
    }
    final body = decoded is Map<String, dynamic>
        ? decoded['subsonic-response']
        : null;
    if (body is! Map<String, dynamic>) {
      throw const SubsonicException(0, 'Ce serveur ne parle pas Subsonic.');
    }
    if (body['status'] != 'ok') {
      final error = body['error'];
      if (error is Map<String, dynamic>) {
        throw SubsonicException(
          (error['code'] as num?)?.toInt() ?? 0,
          error['message'] as String? ?? 'Erreur du serveur.',
        );
      }
      throw const SubsonicException(0, 'Erreur du serveur.');
    }
    return body;
  }

  /// Vérifie la connexion et la clé.
  Future<ServerInfo> ping() async {
    final body = await _call('ping');
    return ServerInfo(
      type: body['type'] as String?,
      version: body['serverVersion'] as String?,
      openSubsonic: body['openSubsonic'] == true,
    );
  }

  /// Une page de morceaux de toute la bibliothèque (recherche vide).
  Future<List<Map<String, dynamic>>> songs({
    required int offset,
    required int count,
  }) async {
    final body = await _call('search3', {
      'query': '',
      'artistCount': '0',
      'albumCount': '0',
      'songCount': '$count',
      'songOffset': '$offset',
    });
    final result = body['searchResult3'];
    return _list(result is Map<String, dynamic> ? result['song'] : null);
  }

  /// Une page d'albums, par ordre alphabétique.
  Future<List<Map<String, dynamic>>> albums({
    required int offset,
    required int count,
  }) async {
    final body = await _call('getAlbumList2', {
      'type': 'alphabeticalByName',
      'size': '$count',
      'offset': '$offset',
    });
    final result = body['albumList2'];
    return _list(result is Map<String, dynamic> ? result['album'] : null);
  }

  /// Flux audio d'origine (sans transcodage).
  Uri streamUri(String songId) =>
      endpoint('stream', {'id': songId, 'format': 'raw'});

  /// Fichier d'origine, pour l'écoute hors ligne.
  Uri downloadUri(String songId) => endpoint('download', {'id': songId});

  /// Envoie une requête et renvoie la réponse en flux (téléchargements).
  Future<http.StreamedResponse> send(Uri uri) =>
      _http.send(http.Request('GET', uri));

  /// Pochette, à la taille demandée en pixels.
  Future<Uint8List?> coverArt(String coverArtId, {int size = 600}) async {
    try {
      final response = await _http
          .get(endpoint('getCoverArt', {'id': coverArtId, 'size': '$size'}))
          .timeout(_timeout);
      final type = response.headers['content-type'] ?? '';
      if (response.statusCode != 200 || !type.startsWith('image/')) {
        return null;
      }
      return response.bodyBytes;
    } on Exception {
      return null;
    }
  }

  void close() => _http.close();

  static List<Map<String, dynamic>> _list(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is Map<String, dynamic>) item,
  ];
}
