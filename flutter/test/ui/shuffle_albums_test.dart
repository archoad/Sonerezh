import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/tags/track_tags.dart';
import 'package:sonerezh/src/ui/track_groups.dart';

void main() {
  test('mélange les albums sans toucher à l’ordre de leurs morceaux', () async {
    final db = CatalogDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    for (var album = 0; album < 6; album++) {
      for (var track = 1; track <= 3; track++) {
        await db.upsertTrack(
          source: TrackSource.local,
          sourceId: '$album-$track',
          tags: TrackTags(title: 'Pièce $track', album: 'Album $album'),
        );
      }
    }
    final tracks = await db.tracksFor(const BrowseFilter());
    final shuffled = shuffleAlbums(tracks, Random(1));
    List<String> albums(List<TrackItem> items) => [
      for (var i = 0; i < items.length; i += 3) items[i].row.album!,
    ];

    expect(albums(shuffled), isNot(albums(tracks)));
    expect(albums(shuffled).toSet(), hasLength(6));
    for (var i = 0; i < shuffled.length; i++) {
      expect(shuffled[i].row.title, 'Pièce ${i % 3 + 1}');
      expect(shuffled[i].row.album, shuffled[i - i % 3].row.album);
    }
    expect(shuffleAlbums(const []), isEmpty);
  });
}
