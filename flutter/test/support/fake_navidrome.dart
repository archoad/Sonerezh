import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sonerezh/src/navidrome/subsonic_client.dart';

/// Faux serveur Navidrome : répond aux méthodes Subsonic utilisées par
/// Sonerezh et enregistre les requêtes reçues.
class FakeNavidrome {
  FakeNavidrome({this.apiKey = 'cle-valide'});

  final String apiKey;
  final songs = <Map<String, dynamic>>[];
  final albums = <Map<String, dynamic>>[];
  final requests = <Uri>[];

  /// Le serveur refuse les téléchargements (réponse d'erreur Subsonic).
  var downloadsRefused = false;
  Object? invalidSongs;
  int? invalidOffset;

  late final http.Client httpClient = MockClient((request) async {
    final uri = request.url;
    requests.add(uri);
    final q = uri.queryParameters;
    if (q.containsKey('u')) return _error(43, 'u et apiKey ensemble');
    if (q['apiKey'] != apiKey) return _error(44, 'Invalid API key');
    final method = uri.pathSegments.last;
    switch (method) {
      case 'ping':
        return _ok({'type': 'navidrome', 'serverVersion': '0.65.0'});
      case 'search3':
        final offset = int.parse(q['songOffset']!);
        final count = int.parse(q['songCount']!);
        if (invalidOffset == offset) {
          return _ok({'searchResult3': invalidSongs});
        }
        return _ok({
          'searchResult3': {'song': _page(songs, offset, count)},
        });
      case 'getAlbumList2':
        final offset = int.parse(q['offset']!);
        final count = int.parse(q['size']!);
        return _ok({
          'albumList2': {'album': _page(albums, offset, count)},
        });
      case 'download':
        if (downloadsRefused) return _error(50, 'Téléchargement interdit');
        return http.Response.bytes(
          List.filled(1000, 7),
          200,
          headers: {'content-type': 'audio/mpeg'},
        );
      case 'getCoverArt':
        return http.Response.bytes(
          [1, 2, 3],
          200,
          headers: {'content-type': 'image/jpeg'},
        );
    }
    return _error(0, 'méthode inconnue $method');
  });

  SubsonicClient client({String? key}) => SubsonicClient(
    SubsonicCredentials(
      server: Uri.parse('https://music.example.org'),
      apiKey: key ?? apiKey,
    ),
    httpClient: httpClient,
  );

  static List<Map<String, dynamic>> _page(
    List<Map<String, dynamic>> all,
    int offset,
    int count,
  ) => all.skip(offset).take(count).toList();

  static http.Response _ok(Map<String, dynamic> body) => http.Response(
    jsonEncode({
      'subsonic-response': {
        'status': 'ok',
        'version': '1.16.1',
        'openSubsonic': true,
        ...body,
      },
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  static http.Response _error(int code, String message) => http.Response(
    jsonEncode({
      'subsonic-response': {
        'status': 'failed',
        'version': '1.16.1',
        'error': {'code': code, 'message': message},
      },
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Morceau OpenSubsonic (`Child`) tel que Navidrome le renvoie.
Map<String, dynamic> navidromeSong(
  String id, {
  required String title,
  String album = 'Toccatas',
  String albumId = 'al-1',
  String? albumArtist = 'Marie-Claire Alain',
  List<String> composers = const ['Jean Sébastien Bach'],
  List<String> genres = const ['Classique Orgue'],
  int duration = 120,
  int track = 0,
  String? coverArt = 'mf-1',
}) => {
  'id': id,
  'title': title,
  'album': album,
  'albumId': albumId,
  'artist': composers.isEmpty ? '[Unknown Artist]' : composers.first,
  'displayAlbumArtist': albumArtist ?? '[Unknown Artist]',
  'genres': [
    for (final g in genres) {'name': g},
  ],
  'contributors': [
    for (final c in composers)
      {
        'role': 'composer',
        'artist': {'id': 'ar-$c', 'name': c},
      },
  ],
  'duration': duration,
  'track': track,
  'discNumber': 0,
  'size': 1000,
  'suffix': 'mp3',
  'bitRate': 320,
  'coverArt': ?coverArt,
};
