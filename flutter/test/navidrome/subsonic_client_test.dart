import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/navidrome/subsonic_client.dart';

import '../support/fake_navidrome.dart';

void main() {
  group('adresse du serveur', () {
    test('HTTPS ajouté et barres finales retirées', () {
      expect(
        SubsonicClient.parseServer(' music.archoad.io/ ').toString(),
        'https://music.archoad.io',
      );
      expect(
        SubsonicClient.parseServer('https://h.org/navidrome//').toString(),
        'https://h.org/navidrome',
      );
    });

    test('HTTP et adresses invalides refusés', () {
      expect(
        () => SubsonicClient.parseServer('http://music.archoad.io'),
        throwsFormatException,
      );
      expect(() => SubsonicClient.parseServer('   '), throwsFormatException);
    });
  });

  test('authentification par clé seule, jamais de « u »', () async {
    final server = FakeNavidrome();
    final info = await server.client().ping();
    expect(info.type, 'navidrome');
    final q = server.requests.single.queryParameters;
    expect(q['apiKey'], 'cle-valide');
    expect(q.containsKey('u'), isFalse);
    expect(q.containsKey('p'), isFalse);
    expect(q.containsKey('t'), isFalse);
    expect(q['c'], 'Sonerezh');
    expect(q['f'], 'json');
  });

  test('clé refusée : erreur 44, sans la clé dans le message', () async {
    final server = FakeNavidrome();
    await expectLater(
      server.client(key: 'cle-secrete-fausse').ping(),
      throwsA(
        isA<SubsonicException>()
            .having((e) => e.code, 'code', 44)
            .having((e) => e.isAuthError, 'isAuthError', isTrue)
            .having((e) => e.toString(), 'texte', isNot(contains('secrete'))),
      ),
    );
  });

  test('flux d\'origine et pochette', () async {
    final server = FakeNavidrome();
    final client = server.client();
    final stream = client.streamUri('s1');
    expect(stream.path, '/rest/stream');
    expect(stream.queryParameters['id'], 's1');
    expect(stream.queryParameters['format'], 'raw');
    expect(await client.coverArt('mf-1'), [1, 2, 3]);
  });
}
