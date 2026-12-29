import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/browser/browser_controller.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/tags/track_tags.dart';

void main() {
  late CatalogDatabase db;
  late BrowserController browser;

  setUp(() async {
    db = CatalogDatabase(NativeDatabase.memory());
    browser = BrowserController(db);
    var n = 0;
    Future<void> add(
      String genre,
      String composer,
      String artist,
      String album,
    ) => db.upsertTrack(
      source: TrackSource.local,
      sourceId: '${n++}',
      tags: TrackTags(
        title: '$composer $n',
        genres: [genre],
        composers: [composer],
        albumArtist: artist,
        album: album,
      ),
    );
    await add('Orgue', 'Bach', 'Alain', 'Toccatas');
    await add('Orgue', 'Bach', 'Koopman', 'Chorals');
    await add('Orgue', 'Buxtehude', 'Koopman', 'Préludes');
    await add('Piano', 'Chopin', 'Pollini', 'Etudes');
    await browser.refresh();
  });
  tearDown(() => db.close());

  test('tout est sur « Tous » au départ', () {
    expect(browser.genres, ['Orgue', 'Piano']);
    expect(browser.composers, hasLength(3));
    expect(browser.albums, hasLength(4));
    expect(browser.tracks, hasLength(4));
  });

  test('chaque choix filtre les colonnes suivantes', () async {
    await browser.selectGenre('Orgue');
    expect(browser.composers.map((c) => c.name), ['Bach', 'Buxtehude']);
    expect(browser.tracks, hasLength(3));

    await browser.selectComposer('Bach');
    expect(browser.artists, [
      const NamedArtist('Alain'),
      const NamedArtist('Koopman'),
    ]);

    await browser.selectArtist(const NamedArtist('Koopman'));
    expect(browser.albums.map((a) => a.title), ['Chorals']);
    expect(browser.tracks, hasLength(1));
  });

  test('changer de genre remet les colonnes suivantes sur « Tous »', () async {
    await browser.selectGenre('Orgue');
    await browser.selectComposer('Bach');
    await browser.selectArtist(const NamedArtist('Alain'));
    await browser.selectGenre('Piano');
    expect(browser.composer, isNull);
    expect(browser.artist, isNull);
    expect(browser.albumKey, isNull);
    expect(browser.composers.map((c) => c.name), ['Chopin']);
  });

  test('refresh conserve les sélections encore valides', () async {
    await browser.selectGenre('Orgue');
    await browser.selectComposer('Buxtehude');
    await browser.refresh();
    expect(browser.genre, 'Orgue');
    expect(browser.composer, 'Buxtehude');

    final ids = (await db.localFileStates()).values.map((s) => s.id).toList()
      ..sort();
    await db.deleteTracks(ids.sublist(0, 3)); // Plus d'orgue.
    await browser.refresh();
    expect(browser.genre, isNull);
    expect(browser.composer, isNull);
    expect(browser.genres, ['Piano']);
  });

  test('une requête plus récente l’emporte', () async {
    final slow = browser.selectGenre('Orgue');
    final fast = browser.selectGenre('Piano');
    await Future.wait([slow, fast]);
    expect(browser.genre, 'Piano');
    expect(browser.tracks.single.row.album, 'Etudes');
  });
}
