import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/navidrome/navidrome_account.dart';
import 'package:sonerezh/src/navidrome/navidrome_controller.dart';
import 'package:sonerezh/src/navidrome/subsonic_client.dart';

/// Faux Navidrome : API native (connexion, lecteurs) et `ping` Subsonic
/// accepté pour les clés des lecteurs créés.
class _Server {
  final players = <String, Map<String, dynamic>>{};
  final requests = <http.Request>[];

  /// Ancien serveur : crée le lecteur mais ignore la clé.
  var ignoresKeys = false;
  var loginStatus = 200;

  late final http.Client httpClient = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    if (path == '/auth/login') {
      if (loginStatus != 200) return http.Response('{}', loginStatus);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['username'] != 'michel' || body['password'] != 'secret') {
        return http.Response('{"error":"Invalid username or password"}', 401);
      }
      return http.Response('{"token":"jwt-1","username":"michel"}', 200);
    }
    if (path.startsWith('/api/player')) {
      if (request.headers['X-ND-Authorization'] != 'Bearer jwt-1') {
        return http.Response('{}', 401);
      }
      if (request.method == 'POST') {
        final id = 'p${players.length + 1}';
        players[id] = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('{"id":"$id"}', 200);
      }
      if (request.method == 'DELETE') {
        players.remove(request.url.pathSegments.last);
        return http.Response('{}', 200);
      }
    }
    if (path == '/rest/ping') {
      final key = request.url.queryParameters['apiKey'];
      final known =
          !ignoresKeys && players.values.any((p) => p['apiKey'] == key);
      return http.Response(
        jsonEncode({
          'subsonic-response': known
              ? {'status': 'ok', 'type': 'navidrome'}
              : {
                  'status': 'failed',
                  'error': {'code': 44, 'message': 'Invalid API key'},
                },
        }),
        200,
      );
    }
    return http.Response('{}', 404);
  });
}

class _MemoryStore implements NavidromeStore {
  SubsonicCredentials? saved;

  @override
  Future<SubsonicCredentials?> read() async => saved;

  @override
  Future<void> write(SubsonicCredentials credentials) async =>
      saved = credentials;

  @override
  Future<void> clear() async => saved = null;
}

void main() {
  test('clé au format de Navidrome', () {
    final keys = {
      for (var i = 0; i < 50; i++) NavidromeAccount.generateApiKey(),
    };
    expect(keys, hasLength(50));
    for (final key in keys) {
      expect(key, matches(RegExp(r'^nds_[0-9A-Za-z]{22}$')));
    }
  });

  group('connexion par identifiant et mot de passe', () {
    late _Server server;
    late _MemoryStore store;
    late CatalogDatabase db;
    late NavidromeController navidrome;

    setUp(() {
      server = _Server();
      store = _MemoryStore();
      db = CatalogDatabase(NativeDatabase.memory());
      navidrome = NavidromeController(
        catalog: db,
        store: store,
        clientFactory: (c) => SubsonicClient(c, httpClient: server.httpClient),
        account: NavidromeAccount(httpClient: server.httpClient),
      );
    });
    tearDown(() async {
      navidrome.dispose();
      await db.close();
    });

    Future<bool> signIn({String password = 'secret'}) => navidrome.signIn(
      'music.example.org',
      ' michel ',
      password,
      deviceName: 'Sonerezh (iPad)',
    );

    test('crée un lecteur avec une clé, ne garde que la clé', () async {
      expect(await signIn(), isTrue);
      final player = server.players.values.single;
      expect(player['name'], 'Sonerezh (iPad)');
      expect(player['client'], 'Sonerezh');
      expect(store.saved!.apiKey, player['apiKey']);
      expect(store.saved!.server.toString(), 'https://music.example.org');
      expect(navidrome.connected, isTrue);
      // Synchronisation lancée par la connexion (le faux serveur n'a pas
      // de catalogue).
      await navidrome.sync();

      final login = server.requests.first;
      expect(login.url.toString(), 'https://music.example.org/auth/login');
      expect(login.method, 'POST');
      expect(jsonDecode(login.body), {
        'username': 'michel',
        'password': 'secret',
      });
      // Le mot de passe ne part qu'une fois, dans le corps, jamais en URL.
      final others = server.requests.skip(1);
      expect(others.any((r) => r.body.contains('secret')), isFalse);
      expect(
        server.requests.any((r) => r.url.toString().contains('secret')),
        isFalse,
      );
    });

    test('mot de passe refusé : rien n’est créé ni conservé', () async {
      expect(await signIn(password: 'faux'), isFalse);
      expect(navidrome.error, 'Identifiant ou mot de passe incorrect.');
      expect(server.players, isEmpty);
      expect(store.saved, isNull);
      expect(navidrome.error, isNot(contains('faux')));
    });

    test('trop de tentatives', () async {
      server.loginStatus = 429;
      expect(await signIn(), isFalse);
      expect(navidrome.error, contains('Trop de tentatives'));
    });

    test('serveur sans clés d’API : le lecteur créé est retiré', () async {
      server.ignoresKeys = true;
      expect(await signIn(), isFalse);
      expect(navidrome.error, contains('0.65'));
      expect(server.players, isEmpty);
      expect(store.saved, isNull);
    });

    test('identifiant manquant : aucun appel', () async {
      expect(
        await navidrome.signIn(
          'music.example.org',
          '',
          'secret',
          deviceName: 'x',
        ),
        isFalse,
      );
      expect(server.requests, isEmpty);
    });

    test('HTTP refusé avant tout appel', () async {
      expect(
        await navidrome.signIn(
          'http://music.example.org',
          'michel',
          'secret',
          deviceName: 'x',
        ),
        isFalse,
      );
      expect(server.requests, isEmpty);
    });
  });
}
