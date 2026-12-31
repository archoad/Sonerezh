import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../tags/track_tags.dart';
import '../util/natural_sort.dart';

part 'catalog_database.g.dart';

/// Origine d'un morceau du catalogue.
enum TrackSource { local, navidrome }

/// Valeur stockée pour un genre, un compositeur ou un artiste absent des tags ;
/// l'interface l'affiche « Genre inconnu », « Compositeur inconnu »…
const unknownTagValue = '';

@DataClassName('TrackRow')
@TableIndex(name: 'tracks_album_key', columns: {#albumKey})
@TableIndex(name: 'tracks_browse_artist', columns: {#browseArtist})
@TableIndex(name: 'tracks_match_key', columns: {#matchKey})
class Tracks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => textEnum<TrackSource>()();

  /// Chemin relatif à la racine de la bibliothèque locale, ou identifiant
  /// Navidrome.
  TextColumn get sourceId => text()();
  TextColumn get title => text().nullable()();
  TextColumn get artist => text().nullable()();
  TextColumn get albumArtist => text().nullable()();

  /// Artiste du navigateur : l'interprète, c'est-à-dire l'artiste de l'album
  /// (TPE2), à défaut l'artiste du morceau (TPE1) ; [unknownTagValue] sinon.
  TextColumn get browseArtist => text()();
  TextColumn get album => text().nullable()();
  TextColumn get albumSort => text().nullable()();

  /// Identité de l'album, voir [albumKeyFor].
  TextColumn get albumKey => text()();
  BoolColumn get compilation => boolean().withDefault(const Constant(false))();
  IntColumn get trackNumber => integer().nullable()();
  IntColumn get discNumber => integer().nullable()();
  TextColumn get grouping => text().nullable()();
  TextColumn get work => text().nullable()();
  IntColumn get durationMs => integer().nullable()();

  /// Débit en kbit/s et format du fichier (« mp3 »…), affichés à côté du
  /// compositeur.
  IntColumn get bitrateKbps => integer().nullable()();
  TextColumn get format => text().nullable()();
  BoolColumn get hasArtwork => boolean().withDefault(const Constant(false))();

  /// Identifiant de pochette Navidrome (`coverArt`), pour les morceaux de
  /// cette source.
  TextColumn get coverArtId => text().nullable()();

  /// Même morceau d'une source à l'autre, voir [matchKeyFor] : un morceau
  /// Navidrome présent aussi en local est masqué au profit du fichier local.
  TextColumn get matchKey => text().withDefault(const Constant(''))();

  /// Fichier téléchargé pour l'écoute hors ligne (morceaux Navidrome), nom
  /// relatif au dossier hors ligne.
  TextColumn get offlineFile => text().nullable()();

  /// Taille et date de modification du fichier local, pour les analyses
  /// incrémentales.
  IntColumn get fileSize => integer().nullable()();
  DateTimeColumn get modifiedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {source, sourceId},
  ];
}

@TableIndex(name: 'track_genres_genre', columns: {#genre})
class TrackGenres extends Table {
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  TextColumn get genre => text()();

  @override
  Set<Column> get primaryKey => {trackId, genre};
}

@TableIndex(name: 'track_composers_composer', columns: {#composer})
class TrackComposers extends Table {
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  TextColumn get composer => text()();

  /// Clé de tri TSOC, si présente.
  TextColumn get sortKey => text().nullable()();

  @override
  Set<Column> get primaryKey => {trackId, composer};
}

/// Identité d'un album, comme dans l'application Musique : titre et artiste de
/// l'album, ou titre seul pour une compilation (TCMP = 1).
String albumKeyFor(TrackTags tags) {
  final album = tags.album ?? '';
  if (tags.compilation) return 'C\u0001$album';
  return 'A\u0001${browseArtistFor(tags)}\u0001$album';
}

String browseArtistFor(TrackTags tags) =>
    tags.albumArtist ?? tags.artist ?? unknownTagValue;

/// Identité d'un morceau indépendante de sa source : album et titre (sans
/// casse ni espaces de bord). Les numéros de piste et de disque n'y entrent
/// pas : Navidrome peut les rapporter là où les tags n'en ont pas.
String matchKeyFor(TrackTags tags) =>
    '${albumKeyFor(tags)}\u0001${(tags.title ?? '').trim().toLowerCase()}';

/// Référence de la pochette d'un morceau, comprise par le chargeur de
/// pochettes : `local:<chemin relatif>` ou `navidrome:<coverArt>`.
String? artworkRefOf(TrackRow row) {
  if (!row.hasArtwork) return null;
  return switch (row.source) {
    TrackSource.local => 'local:${row.sourceId}',
    TrackSource.navidrome =>
      row.coverArtId == null ? null : 'navidrome:${row.coverArtId}',
  };
}

/// Entrée de la colonne Interprètes : un interprète, ou les compilations.
sealed class ArtistFacet {
  const ArtistFacet();
}

final class NamedArtist extends ArtistFacet {
  const NamedArtist(this.name);

  /// [unknownTagValue] pour « Interprète inconnu ».
  final String name;

  @override
  bool operator ==(Object other) => other is NamedArtist && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

final class CompilationsArtist extends ArtistFacet {
  const CompilationsArtist();

  @override
  bool operator ==(Object other) => other is CompilationsArtist;

  @override
  int get hashCode => 0;
}

/// Sélection dans le navigateur Genres → Compositeurs → Interprètes → Albums.
/// Un champ `null` signifie « Tous ».
class BrowseFilter {
  const BrowseFilter({this.genre, this.composer, this.artist, this.albumKey});

  final String? genre;
  final String? composer;
  final ArtistFacet? artist;
  final String? albumKey;

  /// Même sélection, restreinte aux champs donnés.
  BrowseFilter and({
    String? genre,
    String? composer,
    ArtistFacet? artist,
    String? albumKey,
  }) => BrowseFilter(
    genre: genre ?? this.genre,
    composer: composer ?? this.composer,
    artist: artist ?? this.artist,
    albumKey: albumKey ?? this.albumKey,
  );
}

class ComposerEntry {
  const ComposerEntry({required this.name, this.sortKey});

  /// [unknownTagValue] pour « Compositeur inconnu ».
  final String name;
  final String? sortKey;
}

class AlbumEntry {
  const AlbumEntry({
    required this.key,
    required this.title,
    required this.compilation,
    this.albumArtist,
    this.sortKey,
    this.artworkRef,
    this.durationMs,
  });

  final String key;
  final String title;
  final bool compilation;
  final String? albumArtist;
  final String? sortKey;

  /// Pochette représentant l'album, voir [artworkRefOf].
  final String? artworkRef;

  /// Somme des durées des morceaux de la sélection ; `null` si aucune n'est
  /// connue.
  final int? durationMs;
}

/// Morceau de la liste, avec ses compositeurs (« / » entre plusieurs).
class TrackItem {
  const TrackItem(this.row, this.composers);

  final TrackRow row;

  /// [unknownTagValue] pour « Compositeur inconnu ».
  final String composers;
}

/// État d'un fichier local déjà catalogué.
typedef LocalFileState = ({int id, int? size, DateTime? modifiedAt});

/// Morceau à écrire dans le catalogue.
typedef TrackUpsert = ({
  String sourceId,
  TrackTags tags,
  int? fileSize,
  DateTime? modifiedAt,
  String? coverArtId,
});

@DriftDatabase(tables: [Tracks, TrackGenres, TrackComposers])
class CatalogDatabase extends _$CatalogDatabase {
  CatalogDatabase(super.executor);

  /// Mode hors ligne : seuls les morceaux locaux et téléchargés sont
  /// visibles.
  bool streamingHidden = false;

  /// Une indisponibilité temporaire ne doit ni effacer les métadonnées
  /// locales, ni masquer une copie distante encore lisible.
  bool localAvailable = true;
  Set<int> unavailableLocalIds = const {};

  /// Base de l'application, dans le dossier de support de la plateforme : pas
  /// dans Documents, que l'app Fichiers d'iOS montre à l'utilisateur.
  factory CatalogDatabase.open() => CatalogDatabase(
    driftDatabase(
      name: 'sonerezh_catalog',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // v2 : durée mesurée sur les frames audio. Effacer la date de
      // modification force la relecture de chaque fichier local.
      if (from < 2) {
        await customStatement('UPDATE tracks SET modified_at = NULL');
      }
      // v3 : source Navidrome (pochette distante, morceaux en double). La
      // relecture des fichiers locaux calcule leur clé de correspondance.
      if (from < 3) {
        await m.addColumn(tracks, tracks.coverArtId);
        await m.addColumn(tracks, tracks.matchKey);
        await m.create(tracksMatchKey);
        await customStatement(
          "UPDATE tracks SET modified_at = NULL WHERE source = 'local'",
        );
      }
      // v4 : téléchargements pour l'écoute hors ligne.
      if (from < 4) await m.addColumn(tracks, tracks.offlineFile);
      // v5 : format et débit. Les fichiers locaux sont relus ; la prochaine
      // synchronisation remplit les morceaux Navidrome.
      if (from < 5) {
        await m.addColumn(tracks, tracks.bitrateKbps);
        await m.addColumn(tracks, tracks.format);
        await customStatement(
          "UPDATE tracks SET modified_at = NULL WHERE source = 'local'",
        );
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Ajoute ou remplace un morceau et ses genres et compositeurs.
  Future<int> upsertTrack({
    required TrackSource source,
    required String sourceId,
    required TrackTags tags,
    int? fileSize,
    DateTime? modifiedAt,
  }) => transaction(() async {
    final ids = await _writeBatch(source, [
      (
        sourceId: sourceId,
        tags: tags,
        fileSize: fileSize,
        modifiedAt: modifiedAt,
        coverArtId: null,
      ),
    ]);
    return ids[sourceId]!;
  });

  /// Chaque lot limite les paramètres SQLite et les échanges avec l'isolate
  /// de la base. La transaction englobe tous les lots, même en cas d'arrêt.
  Future<void> upsertTracks(
    TrackSource source,
    List<TrackUpsert> items, {
    List<String>? discarded,
    void Function()? checkActive,
  }) => transaction(() async {
    const size = 250;
    for (var start = 0; start < items.length; start += size) {
      checkActive?.call();
      await _writeBatch(source, items.skip(start).take(size), discarded);
    }
    checkActive?.call();
  });

  TracksCompanion _trackValues(TrackSource source, TrackUpsert item) {
    final (:sourceId, :tags, :fileSize, :modifiedAt, :coverArtId) = item;
    return TracksCompanion.insert(
      source: source,
      sourceId: sourceId,
      title: Value(tags.title),
      artist: Value(tags.artist),
      albumArtist: Value(tags.albumArtist),
      browseArtist: browseArtistFor(tags),
      album: Value(tags.album),
      albumSort: Value(tags.albumSort),
      albumKey: albumKeyFor(tags),
      compilation: Value(tags.compilation),
      trackNumber: Value(tags.trackNumber),
      discNumber: Value(tags.discNumber),
      grouping: Value(tags.grouping),
      work: Value(tags.work),
      durationMs: Value(tags.durationMs),
      bitrateKbps: Value(tags.bitrateKbps),
      format: Value(tags.format),
      hasArtwork: Value(tags.hasArtwork),
      coverArtId: Value(coverArtId),
      matchKey: Value(matchKeyFor(tags)),
      fileSize: Value(fileSize),
      modifiedAt: Value(modifiedAt),
    );
  }

  Future<Map<String, int>> _writeBatch(
    TrackSource source,
    Iterable<TrackUpsert> items, [
    List<String>? discarded,
  ]) async {
    final byKey = {for (final item in items) item.sourceId: item};
    final existing =
        await (selectOnly(tracks)
              ..addColumns([
                tracks.id,
                tracks.sourceId,
                tracks.fileSize,
                tracks.offlineFile,
                tracks.modifiedAt,
              ])
              ..where(
                tracks.source.equalsValue(source) &
                    tracks.sourceId.isIn(byKey.keys),
              ))
            .get();
    final ids = <String, int>{};
    final stale = <String>{};
    for (final row in existing) {
      final key = row.read(tracks.sourceId)!;
      ids[key] = row.read(tracks.id)!;
      final file = row.read(tracks.offlineFile);
      if (file == null || discarded == null) continue;
      final item = byKey[key]!;
      final size = row.read(tracks.fileSize);
      final date = row.read(tracks.modifiedAt);
      if ((size != null && item.fileSize != null && size != item.fileSize) ||
          (date != null &&
              item.modifiedAt != null &&
              date.millisecondsSinceEpoch ~/ 1000 !=
                  item.modifiedAt!.millisecondsSinceEpoch ~/ 1000)) {
        stale.add(key);
        discarded.add(file);
      }
    }

    await batch((b) {
      if (ids.isNotEmpty) {
        b.deleteWhere(trackGenres, (t) => t.trackId.isIn(ids.values));
        b.deleteWhere(trackComposers, (t) => t.trackId.isIn(ids.values));
      }
      for (final item in byKey.values) {
        final values = _trackValues(source, item);
        final id = ids[item.sourceId];
        if (id == null) {
          b.insert(tracks, values);
        } else {
          b.update(
            tracks,
            stale.contains(item.sourceId)
                ? values.copyWith(offlineFile: const Value(null))
                : values,
            where: (t) => t.id.equals(id),
          );
        }
      }
    });

    // SQLite attribue les identifiants des nouvelles lignes.
    if (ids.length != byKey.length) {
      final added =
          await (selectOnly(tracks)
                ..addColumns([tracks.id, tracks.sourceId])
                ..where(
                  tracks.source.equalsValue(source) &
                      tracks.sourceId.isIn(
                        byKey.keys.where((key) => !ids.containsKey(key)),
                      ),
                ))
              .get();
      for (final row in added) {
        ids[row.read(tracks.sourceId)!] = row.read(tracks.id)!;
      }
    }
    await batch((b) {
      for (final item in byKey.values) {
        final id = ids[item.sourceId]!;
        final tags = item.tags;
        final genres = tags.genres.isEmpty ? [unknownTagValue] : tags.genres;
        final composers = tags.composers.isEmpty
            ? [unknownTagValue]
            : tags.composers;
        b.insertAll(trackGenres, [
          for (final g in genres.toSet())
            TrackGenresCompanion.insert(trackId: id, genre: g),
        ]);
        b.insertAll(trackComposers, [
          for (final c in composers.toSet())
            TrackComposersCompanion.insert(
              trackId: id,
              composer: c,
              // TSOC ne vaut que pour un compositeur unique.
              sortKey: Value(composers.length == 1 ? tags.composerSort : null),
            ),
        ]);
      }
    });
    return ids;
  }

  /// Fichiers locaux catalogués, indexés par chemin relatif.
  Future<Map<String, LocalFileState>> localFileStates() async {
    final rows = await (select(
      tracks,
    )..where((t) => t.source.equalsValue(TrackSource.local))).get();
    return {
      for (final r in rows)
        r.sourceId: (id: r.id, size: r.fileSize, modifiedAt: r.modifiedAt),
    };
  }

  /// Morceaux d'une source, par identifiant dans cette source.
  Future<Map<String, int>> sourceIds(TrackSource source) async {
    final rows =
        await (selectOnly(tracks)
              ..addColumns([tracks.id, tracks.sourceId])
              ..where(tracks.source.equalsValue(source)))
            .map((r) => MapEntry(r.read(tracks.sourceId)!, r.read(tracks.id)!))
            .get();
    return Map.fromEntries(rows);
  }

  /// Enregistre (ou efface, avec `null`) le fichier hors ligne d'un morceau.
  Future<void> setOfflineFile(int trackId, String? file) =>
      (update(tracks)..where((t) => t.id.equals(trackId))).write(
        TracksCompanion(offlineFile: Value(file)),
      );

  /// Évite de rattacher un transfert ancien à une ligne modifiée ou supprimée.
  Future<bool> attachDownload(TrackRow row, String name) async {
    final count =
        await (update(tracks)..where(
              (t) =>
                  t.id.equals(row.id) &
                  t.offlineFile.isNull() &
                  (row.fileSize == null
                      ? t.fileSize.isNull()
                      : t.fileSize.equals(row.fileSize!)) &
                  (row.modifiedAt == null
                      ? t.modifiedAt.isNull()
                      : t.modifiedAt.equals(row.modifiedAt!)),
            ))
            .write(TracksCompanion(offlineFile: Value(name)));
    return count == 1;
  }

  Future<void> forgetDownloads(Iterable<String> names) async {
    final missing = names.toList();
    for (var i = 0; i < missing.length; i += 500) {
      await (update(tracks)
            ..where((t) => t.offlineFile.isIn(missing.skip(i).take(500))))
          .write(const TracksCompanion(offlineFile: Value(null)));
    }
  }

  /// Fichiers hors ligne des morceaux [ids] (ou de tous les morceaux).
  Future<List<String>> offlineFiles([Iterable<int>? ids]) async {
    final wanted = ids?.toSet();
    final rows =
        await (selectOnly(tracks)
              ..addColumns([tracks.id, tracks.offlineFile])
              ..where(tracks.offlineFile.isNotNull()))
            .map(
              (r) =>
                  (id: r.read(tracks.id)!, file: r.read(tracks.offlineFile)!),
            )
            .get();
    return [
      for (final r in rows)
        if (wanted == null || wanted.contains(r.id)) r.file,
    ];
  }

  /// Oublie tous les fichiers hors ligne.
  Future<void> clearOfflineFiles() =>
      (update(tracks)..where((t) => t.offlineFile.isNotNull())).write(
        const TracksCompanion(offlineFile: Value(null)),
      );

  /// Retire tous les morceaux d'une source.
  Future<void> deleteSource(TrackSource source) =>
      (delete(tracks)..where((t) => t.source.equalsValue(source))).go();

  /// Supprime des morceaux (et, en cascade, leurs genres et compositeurs).
  Future<void> deleteTracks(Iterable<int> ids) async {
    final all = ids.toList();
    // Par paquets : SQLite limite le nombre de paramètres d'une requête.
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, i + 500 > all.length ? all.length : i + 500);
      await (delete(tracks)..where((t) => t.id.isIn(chunk))).go();
    }
  }

  /// Colonne Genres (non filtrée) ; « Genre inconnu » en dernier.
  Future<List<String>> genres() async {
    final where = _where(const BrowseFilter());
    final rows = await customSelect(
      'SELECT DISTINCT g.genre FROM track_genres g '
      'JOIN tracks t ON t.id = g.track_id ${where.sql}',
      variables: where.variables,
      readsFrom: {trackGenres, tracks},
    ).map((r) => r.read<String>('genre')).get();
    return rows..sort(_compareWithUnknownLast);
  }

  /// Colonne Compositeurs, filtrée par le genre. Les compositeurs des
  /// compilations y figurent comme les autres.
  Future<List<ComposerEntry>> composers({String? genre}) async {
    final where = _where(BrowseFilter(genre: genre));
    final composers =
        await customSelect(
          'SELECT c.composer, MAX(c.sort_key) AS sort_key '
          'FROM track_composers c JOIN tracks t ON t.id = c.track_id '
          '${where.sql} GROUP BY c.composer',
          variables: where.variables,
          readsFrom: {trackComposers, trackGenres, tracks},
        ).map((r) {
          return ComposerEntry(
            name: r.read<String>('composer'),
            sortKey: r.readNullable<String>('sort_key'),
          );
        }).get();
    return composers..sort((a, b) {
      if (a.name == unknownTagValue || b.name == unknownTagValue) {
        return _compareWithUnknownLast(a.name, b.name);
      }
      return compareNatural(a.sortKey ?? a.name, b.sortKey ?? b.name);
    });
  }

  /// Colonne Interprètes, filtrée par le genre et le compositeur : « Compilations »
  /// en tête s'il y en a, puis les interprètes, « Interprète inconnu » en dernier.
  Future<List<ArtistFacet>> artists({String? genre, String? composer}) async {
    final where = _where(BrowseFilter(genre: genre, composer: composer));
    final rows = await customSelect(
      'SELECT DISTINCT t.compilation, '
      'CASE WHEN t.compilation THEN NULL ELSE t.browse_artist END AS artist '
      'FROM tracks t ${where.sql}',
      variables: where.variables,
      readsFrom: {tracks, trackGenres, trackComposers},
    ).get();
    final names = <String>{
      for (final r in rows)
        if (!r.read<bool>('compilation')) r.read<String>('artist'),
    }.toList()..sort(_compareWithUnknownLast);
    return [
      if (rows.any((r) => r.read<bool>('compilation')))
        const CompilationsArtist(),
      for (final n in names) NamedArtist(n),
    ];
  }

  /// Colonne Albums, filtrée par le genre, le compositeur et l'artiste.
  Future<List<AlbumEntry>> albums({
    String? genre,
    String? composer,
    ArtistFacet? artist,
  }) async {
    final where = _where(
      BrowseFilter(genre: genre, composer: composer, artist: artist),
    );
    final albums =
        await customSelect(
          'SELECT t.album_key, MIN(t.album) AS album, '
          'MAX(t.compilation) AS compilation, '
          'NULLIF(MIN(t.browse_artist), \'\') AS album_artist, MIN(t.album_sort) AS album_sort, '
          "MIN(CASE WHEN t.has_artwork THEN CASE WHEN t.source = 'local' "
          "THEN 'local:' || t.source_id ELSE 'navidrome:' || t.cover_art_id "
          'END END) AS artwork_ref, '
          'SUM(t.duration_ms) AS duration_ms '
          'FROM tracks t ${where.sql} GROUP BY t.album_key',
          variables: where.variables,
          readsFrom: {tracks, trackGenres, trackComposers},
        ).map((r) {
          return AlbumEntry(
            key: r.read<String>('album_key'),
            title: r.readNullable<String>('album') ?? '',
            compilation: r.read<bool>('compilation'),
            albumArtist: r.readNullable<String>('album_artist'),
            sortKey: r.readNullable<String>('album_sort'),
            artworkRef: r.readNullable<String>('artwork_ref'),
            durationMs: r.readNullable<int>('duration_ms'),
          );
        }).get();
    return albums..sort(_compareAlbums);
  }

  /// Liste des morceaux correspondant à toute la sélection, regroupés par
  /// album (ordre de la colonne Albums), puis dans l'ordre de l'album.
  Future<List<TrackItem>> tracksFor(BrowseFilter filter) async {
    final where = _where(filter);
    final items =
        await customSelect(
          "SELECT t.*, (SELECT group_concat(c.composer, ' / ') "
          'FROM track_composers c WHERE c.track_id = t.id) AS composer_names '
          'FROM tracks t ${where.sql}',
          variables: where.variables,
          readsFrom: {tracks, trackGenres, trackComposers},
        ).map((r) {
          return TrackItem(
            tracks.map(r.data),
            r.readNullable<String>('composer_names') ?? unknownTagValue,
          );
        }).get();
    _sortTracks(items);
    return items;
  }

  /// Une seule clé de tri par album, comme MIN(album_sort) dans albums().
  /// Un tag TSOA manquant sur une piste ne doit pas scinder l'album.
  static void _sortTracks(List<TrackItem> items) {
    final keys = <String, String>{};
    for (final item in items) {
      final row = item.row;
      final sort = row.albumSort;
      final previous = keys[row.albumKey];
      if (sort != null && (previous == null || sort.compareTo(previous) < 0)) {
        keys[row.albumKey] = sort;
      }
    }
    items.sort((a, b) {
      final x = a.row, y = b.row;
      if (x.albumKey == y.albumKey) {
        final order = compareTracks(x, y);
        return order != 0 ? order : x.id.compareTo(y.id);
      }
      final order = compareNatural(
        keys[x.albumKey] ?? x.album ?? '',
        keys[y.albumKey] ?? y.album ?? '',
      );
      return order != 0 ? order : x.albumKey.compareTo(y.albumKey);
    });
  }

  /// Morceaux dont le titre, l'album, l'interprète ou un compositeur
  /// contient [query] (sans casse pour les lettres ASCII), dans la sélection
  /// [within], dans l'ordre des albums, au plus [limit].
  Future<List<TrackItem>> search(
    String query, {
    int limit = 50,
    BrowseFilter within = const BrowseFilter(),
  }) async {
    final where = _where(within);
    final pattern =
        '%${query.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';
    final like = Variable.withString(pattern);
    final items =
        await customSelect(
          "SELECT t.*, (SELECT group_concat(c.composer, ' / ') "
          'FROM track_composers c WHERE c.track_id = t.id) AS composer_names '
          'FROM tracks t ${where.sql} AND ('
          r"t.title LIKE ? ESCAPE '\' OR t.album LIKE ? ESCAPE '\' "
          r"OR t.browse_artist LIKE ? ESCAPE '\' OR EXISTS (SELECT 1 FROM "
          'track_composers c WHERE c.track_id = t.id AND c.composer LIKE ? '
          r"ESCAPE '\')) ",
          variables: [...where.variables, like, like, like, like],
          readsFrom: {tracks, trackGenres, trackComposers},
        ).map((r) {
          return TrackItem(
            tracks.map(r.data),
            r.readNullable<String>('composer_names') ?? unknownTagValue,
          );
        }).get();
    _sortTracks(items);
    return items.take(limit).toList();
  }

  /// Ordre dans un album : disque, numéro de piste, puis titre (ordre naturel)
  /// quand les numéros manquent.
  static int compareTracks(TrackRow a, TrackRow b) {
    final disc = (a.discNumber ?? 0).compareTo(b.discNumber ?? 0);
    if (disc != 0) return disc;
    final ta = a.trackNumber;
    final tb = b.trackNumber;
    if (ta != null && tb != null && ta != tb) return ta.compareTo(tb);
    if (ta != null && tb == null) return -1;
    if (ta == null && tb != null) return 1;
    return compareNatural(a.title ?? a.sourceId, b.title ?? b.sourceId);
  }

  static int _compareAlbums(AlbumEntry a, AlbumEntry b) {
    final c = compareNatural(a.sortKey ?? a.title, b.sortKey ?? b.title);
    return c != 0 ? c : a.key.compareTo(b.key);
  }

  static int _compareWithUnknownLast(String a, String b) {
    if (a == b) return 0;
    if (a == unknownTagValue) return 1;
    if (b == unknownTagValue) return -1;
    return compareNatural(a, b);
  }

  /// Clause WHERE portant sur l'alias `t` de la table des morceaux.
  ({String sql, List<Variable> variables}) _where(BrowseFilter f) {
    // Les identifiants sont des entiers SQLite, jamais des entrées texte.
    final unavailable = unavailableLocalIds.join(',');
    final clauses = <String>[
      if (!localAvailable)
        "t.source != 'local'"
      else ...[
        if (unavailable.isNotEmpty) 't.id NOT IN ($unavailable)',
        "NOT (t.source = 'navidrome' AND EXISTS (SELECT 1 FROM tracks l "
            "WHERE l.source = 'local' AND l.match_key = t.match_key "
            "${unavailable.isEmpty ? '' : 'AND l.id NOT IN ($unavailable)'}))",
      ],
    ];
    if (streamingHidden) {
      clauses.add("(t.source = 'local' OR t.offline_file IS NOT NULL)");
    }
    final variables = <Variable>[];
    if (f.genre != null) {
      clauses.add(
        'EXISTS (SELECT 1 FROM track_genres g '
        'WHERE g.track_id = t.id AND g.genre = ?)',
      );
      variables.add(Variable.withString(f.genre!));
    }
    if (f.composer != null) {
      clauses.add(
        'EXISTS (SELECT 1 FROM track_composers tc '
        'WHERE tc.track_id = t.id AND tc.composer = ?)',
      );
      variables.add(Variable.withString(f.composer!));
    }
    switch (f.artist) {
      case NamedArtist(:final name):
        clauses.add('t.compilation = 0 AND t.browse_artist = ?');
        variables.add(Variable.withString(name));
      case CompilationsArtist():
        clauses.add('t.compilation = 1');
      case null:
        break;
    }
    if (f.albumKey != null) {
      clauses.add('t.album_key = ?');
      variables.add(Variable.withString(f.albumKey!));
    }
    return (sql: 'WHERE ${clauses.join(' AND ')}', variables: variables);
  }
}
