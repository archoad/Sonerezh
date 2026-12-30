// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_database.dart';

// ignore_for_file: type=lint
class $TracksTable extends Tracks with TableInfo<$TracksTable, TrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TrackSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TrackSource>($TracksTable.$convertersource);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _albumArtistMeta = const VerificationMeta(
    'albumArtist',
  );
  @override
  late final GeneratedColumn<String> albumArtist = GeneratedColumn<String>(
    'album_artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _browseArtistMeta = const VerificationMeta(
    'browseArtist',
  );
  @override
  late final GeneratedColumn<String> browseArtist = GeneratedColumn<String>(
    'browse_artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _albumSortMeta = const VerificationMeta(
    'albumSort',
  );
  @override
  late final GeneratedColumn<String> albumSort = GeneratedColumn<String>(
    'album_sort',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _albumKeyMeta = const VerificationMeta(
    'albumKey',
  );
  @override
  late final GeneratedColumn<String> albumKey = GeneratedColumn<String>(
    'album_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compilationMeta = const VerificationMeta(
    'compilation',
  );
  @override
  late final GeneratedColumn<bool> compilation = GeneratedColumn<bool>(
    'compilation',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("compilation" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  @override
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discNumberMeta = const VerificationMeta(
    'discNumber',
  );
  @override
  late final GeneratedColumn<int> discNumber = GeneratedColumn<int>(
    'disc_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupingMeta = const VerificationMeta(
    'grouping',
  );
  @override
  late final GeneratedColumn<String> grouping = GeneratedColumn<String>(
    'grouping',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workMeta = const VerificationMeta('work');
  @override
  late final GeneratedColumn<String> work = GeneratedColumn<String>(
    'work',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bitrateKbpsMeta = const VerificationMeta(
    'bitrateKbps',
  );
  @override
  late final GeneratedColumn<int> bitrateKbps = GeneratedColumn<int>(
    'bitrate_kbps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasArtworkMeta = const VerificationMeta(
    'hasArtwork',
  );
  @override
  late final GeneratedColumn<bool> hasArtwork = GeneratedColumn<bool>(
    'has_artwork',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_artwork" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _coverArtIdMeta = const VerificationMeta(
    'coverArtId',
  );
  @override
  late final GeneratedColumn<String> coverArtId = GeneratedColumn<String>(
    'cover_art_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchKeyMeta = const VerificationMeta(
    'matchKey',
  );
  @override
  late final GeneratedColumn<String> matchKey = GeneratedColumn<String>(
    'match_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _offlineFileMeta = const VerificationMeta(
    'offlineFile',
  );
  @override
  late final GeneratedColumn<String> offlineFile = GeneratedColumn<String>(
    'offline_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    sourceId,
    title,
    artist,
    albumArtist,
    browseArtist,
    album,
    albumSort,
    albumKey,
    compilation,
    trackNumber,
    discNumber,
    grouping,
    work,
    durationMs,
    bitrateKbps,
    format,
    hasArtwork,
    coverArtId,
    matchKey,
    offlineFile,
    fileSize,
    modifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('album_artist')) {
      context.handle(
        _albumArtistMeta,
        albumArtist.isAcceptableOrUnknown(
          data['album_artist']!,
          _albumArtistMeta,
        ),
      );
    }
    if (data.containsKey('browse_artist')) {
      context.handle(
        _browseArtistMeta,
        browseArtist.isAcceptableOrUnknown(
          data['browse_artist']!,
          _browseArtistMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_browseArtistMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('album_sort')) {
      context.handle(
        _albumSortMeta,
        albumSort.isAcceptableOrUnknown(data['album_sort']!, _albumSortMeta),
      );
    }
    if (data.containsKey('album_key')) {
      context.handle(
        _albumKeyMeta,
        albumKey.isAcceptableOrUnknown(data['album_key']!, _albumKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_albumKeyMeta);
    }
    if (data.containsKey('compilation')) {
      context.handle(
        _compilationMeta,
        compilation.isAcceptableOrUnknown(
          data['compilation']!,
          _compilationMeta,
        ),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('disc_number')) {
      context.handle(
        _discNumberMeta,
        discNumber.isAcceptableOrUnknown(data['disc_number']!, _discNumberMeta),
      );
    }
    if (data.containsKey('grouping')) {
      context.handle(
        _groupingMeta,
        grouping.isAcceptableOrUnknown(data['grouping']!, _groupingMeta),
      );
    }
    if (data.containsKey('work')) {
      context.handle(
        _workMeta,
        work.isAcceptableOrUnknown(data['work']!, _workMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('bitrate_kbps')) {
      context.handle(
        _bitrateKbpsMeta,
        bitrateKbps.isAcceptableOrUnknown(
          data['bitrate_kbps']!,
          _bitrateKbpsMeta,
        ),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('has_artwork')) {
      context.handle(
        _hasArtworkMeta,
        hasArtwork.isAcceptableOrUnknown(data['has_artwork']!, _hasArtworkMeta),
      );
    }
    if (data.containsKey('cover_art_id')) {
      context.handle(
        _coverArtIdMeta,
        coverArtId.isAcceptableOrUnknown(
          data['cover_art_id']!,
          _coverArtIdMeta,
        ),
      );
    }
    if (data.containsKey('match_key')) {
      context.handle(
        _matchKeyMeta,
        matchKey.isAcceptableOrUnknown(data['match_key']!, _matchKeyMeta),
      );
    }
    if (data.containsKey('offline_file')) {
      context.handle(
        _offlineFileMeta,
        offlineFile.isAcceptableOrUnknown(
          data['offline_file']!,
          _offlineFileMeta,
        ),
      );
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {source, sourceId},
  ];
  @override
  TrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: $TracksTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      albumArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_artist'],
      ),
      browseArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}browse_artist'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      albumSort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_sort'],
      ),
      albumKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_key'],
      )!,
      compilation: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}compilation'],
      )!,
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      discNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disc_number'],
      ),
      grouping: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grouping'],
      ),
      work: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      bitrateKbps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate_kbps'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      ),
      hasArtwork: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_artwork'],
      )!,
      coverArtId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_art_id'],
      ),
      matchKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_key'],
      )!,
      offlineFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}offline_file'],
      ),
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      ),
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      ),
    );
  }

  @override
  $TracksTable createAlias(String alias) {
    return $TracksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TrackSource, String, String> $convertersource =
      const EnumNameConverter<TrackSource>(TrackSource.values);
}

class TrackRow extends DataClass implements Insertable<TrackRow> {
  final int id;
  final TrackSource source;

  /// Chemin relatif à la racine de la bibliothèque locale, ou identifiant
  /// Navidrome.
  final String sourceId;
  final String? title;
  final String? artist;
  final String? albumArtist;

  /// Artiste du navigateur : l'interprète, c'est-à-dire l'artiste de l'album
  /// (TPE2), à défaut l'artiste du morceau (TPE1) ; [unknownTagValue] sinon.
  final String browseArtist;
  final String? album;
  final String? albumSort;

  /// Identité de l'album, voir [albumKeyFor].
  final String albumKey;
  final bool compilation;
  final int? trackNumber;
  final int? discNumber;
  final String? grouping;
  final String? work;
  final int? durationMs;

  /// Débit en kbit/s et format du fichier (« mp3 »…), affichés à côté du
  /// compositeur.
  final int? bitrateKbps;
  final String? format;
  final bool hasArtwork;

  /// Identifiant de pochette Navidrome (`coverArt`), pour les morceaux de
  /// cette source.
  final String? coverArtId;

  /// Même morceau d'une source à l'autre, voir [matchKeyFor] : un morceau
  /// Navidrome présent aussi en local est masqué au profit du fichier local.
  final String matchKey;

  /// Fichier téléchargé pour l'écoute hors ligne (morceaux Navidrome), nom
  /// relatif au dossier hors ligne.
  final String? offlineFile;

  /// Taille et date de modification du fichier local, pour les analyses
  /// incrémentales.
  final int? fileSize;
  final DateTime? modifiedAt;
  const TrackRow({
    required this.id,
    required this.source,
    required this.sourceId,
    this.title,
    this.artist,
    this.albumArtist,
    required this.browseArtist,
    this.album,
    this.albumSort,
    required this.albumKey,
    required this.compilation,
    this.trackNumber,
    this.discNumber,
    this.grouping,
    this.work,
    this.durationMs,
    this.bitrateKbps,
    this.format,
    required this.hasArtwork,
    this.coverArtId,
    required this.matchKey,
    this.offlineFile,
    this.fileSize,
    this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['source'] = Variable<String>(
        $TracksTable.$convertersource.toSql(source),
      );
    }
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || albumArtist != null) {
      map['album_artist'] = Variable<String>(albumArtist);
    }
    map['browse_artist'] = Variable<String>(browseArtist);
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    if (!nullToAbsent || albumSort != null) {
      map['album_sort'] = Variable<String>(albumSort);
    }
    map['album_key'] = Variable<String>(albumKey);
    map['compilation'] = Variable<bool>(compilation);
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    if (!nullToAbsent || discNumber != null) {
      map['disc_number'] = Variable<int>(discNumber);
    }
    if (!nullToAbsent || grouping != null) {
      map['grouping'] = Variable<String>(grouping);
    }
    if (!nullToAbsent || work != null) {
      map['work'] = Variable<String>(work);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || bitrateKbps != null) {
      map['bitrate_kbps'] = Variable<int>(bitrateKbps);
    }
    if (!nullToAbsent || format != null) {
      map['format'] = Variable<String>(format);
    }
    map['has_artwork'] = Variable<bool>(hasArtwork);
    if (!nullToAbsent || coverArtId != null) {
      map['cover_art_id'] = Variable<String>(coverArtId);
    }
    map['match_key'] = Variable<String>(matchKey);
    if (!nullToAbsent || offlineFile != null) {
      map['offline_file'] = Variable<String>(offlineFile);
    }
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || modifiedAt != null) {
      map['modified_at'] = Variable<DateTime>(modifiedAt);
    }
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      source: Value(source),
      sourceId: Value(sourceId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      albumArtist: albumArtist == null && nullToAbsent
          ? const Value.absent()
          : Value(albumArtist),
      browseArtist: Value(browseArtist),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      albumSort: albumSort == null && nullToAbsent
          ? const Value.absent()
          : Value(albumSort),
      albumKey: Value(albumKey),
      compilation: Value(compilation),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      discNumber: discNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(discNumber),
      grouping: grouping == null && nullToAbsent
          ? const Value.absent()
          : Value(grouping),
      work: work == null && nullToAbsent ? const Value.absent() : Value(work),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      bitrateKbps: bitrateKbps == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrateKbps),
      format: format == null && nullToAbsent
          ? const Value.absent()
          : Value(format),
      hasArtwork: Value(hasArtwork),
      coverArtId: coverArtId == null && nullToAbsent
          ? const Value.absent()
          : Value(coverArtId),
      matchKey: Value(matchKey),
      offlineFile: offlineFile == null && nullToAbsent
          ? const Value.absent()
          : Value(offlineFile),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      modifiedAt: modifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAt),
    );
  }

  factory TrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackRow(
      id: serializer.fromJson<int>(json['id']),
      source: $TracksTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      title: serializer.fromJson<String?>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      albumArtist: serializer.fromJson<String?>(json['albumArtist']),
      browseArtist: serializer.fromJson<String>(json['browseArtist']),
      album: serializer.fromJson<String?>(json['album']),
      albumSort: serializer.fromJson<String?>(json['albumSort']),
      albumKey: serializer.fromJson<String>(json['albumKey']),
      compilation: serializer.fromJson<bool>(json['compilation']),
      trackNumber: serializer.fromJson<int?>(json['trackNumber']),
      discNumber: serializer.fromJson<int?>(json['discNumber']),
      grouping: serializer.fromJson<String?>(json['grouping']),
      work: serializer.fromJson<String?>(json['work']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      bitrateKbps: serializer.fromJson<int?>(json['bitrateKbps']),
      format: serializer.fromJson<String?>(json['format']),
      hasArtwork: serializer.fromJson<bool>(json['hasArtwork']),
      coverArtId: serializer.fromJson<String?>(json['coverArtId']),
      matchKey: serializer.fromJson<String>(json['matchKey']),
      offlineFile: serializer.fromJson<String?>(json['offlineFile']),
      fileSize: serializer.fromJson<int?>(json['fileSize']),
      modifiedAt: serializer.fromJson<DateTime?>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(
        $TracksTable.$convertersource.toJson(source),
      ),
      'sourceId': serializer.toJson<String>(sourceId),
      'title': serializer.toJson<String?>(title),
      'artist': serializer.toJson<String?>(artist),
      'albumArtist': serializer.toJson<String?>(albumArtist),
      'browseArtist': serializer.toJson<String>(browseArtist),
      'album': serializer.toJson<String?>(album),
      'albumSort': serializer.toJson<String?>(albumSort),
      'albumKey': serializer.toJson<String>(albumKey),
      'compilation': serializer.toJson<bool>(compilation),
      'trackNumber': serializer.toJson<int?>(trackNumber),
      'discNumber': serializer.toJson<int?>(discNumber),
      'grouping': serializer.toJson<String?>(grouping),
      'work': serializer.toJson<String?>(work),
      'durationMs': serializer.toJson<int?>(durationMs),
      'bitrateKbps': serializer.toJson<int?>(bitrateKbps),
      'format': serializer.toJson<String?>(format),
      'hasArtwork': serializer.toJson<bool>(hasArtwork),
      'coverArtId': serializer.toJson<String?>(coverArtId),
      'matchKey': serializer.toJson<String>(matchKey),
      'offlineFile': serializer.toJson<String?>(offlineFile),
      'fileSize': serializer.toJson<int?>(fileSize),
      'modifiedAt': serializer.toJson<DateTime?>(modifiedAt),
    };
  }

  TrackRow copyWith({
    int? id,
    TrackSource? source,
    String? sourceId,
    Value<String?> title = const Value.absent(),
    Value<String?> artist = const Value.absent(),
    Value<String?> albumArtist = const Value.absent(),
    String? browseArtist,
    Value<String?> album = const Value.absent(),
    Value<String?> albumSort = const Value.absent(),
    String? albumKey,
    bool? compilation,
    Value<int?> trackNumber = const Value.absent(),
    Value<int?> discNumber = const Value.absent(),
    Value<String?> grouping = const Value.absent(),
    Value<String?> work = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> bitrateKbps = const Value.absent(),
    Value<String?> format = const Value.absent(),
    bool? hasArtwork,
    Value<String?> coverArtId = const Value.absent(),
    String? matchKey,
    Value<String?> offlineFile = const Value.absent(),
    Value<int?> fileSize = const Value.absent(),
    Value<DateTime?> modifiedAt = const Value.absent(),
  }) => TrackRow(
    id: id ?? this.id,
    source: source ?? this.source,
    sourceId: sourceId ?? this.sourceId,
    title: title.present ? title.value : this.title,
    artist: artist.present ? artist.value : this.artist,
    albumArtist: albumArtist.present ? albumArtist.value : this.albumArtist,
    browseArtist: browseArtist ?? this.browseArtist,
    album: album.present ? album.value : this.album,
    albumSort: albumSort.present ? albumSort.value : this.albumSort,
    albumKey: albumKey ?? this.albumKey,
    compilation: compilation ?? this.compilation,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    discNumber: discNumber.present ? discNumber.value : this.discNumber,
    grouping: grouping.present ? grouping.value : this.grouping,
    work: work.present ? work.value : this.work,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    bitrateKbps: bitrateKbps.present ? bitrateKbps.value : this.bitrateKbps,
    format: format.present ? format.value : this.format,
    hasArtwork: hasArtwork ?? this.hasArtwork,
    coverArtId: coverArtId.present ? coverArtId.value : this.coverArtId,
    matchKey: matchKey ?? this.matchKey,
    offlineFile: offlineFile.present ? offlineFile.value : this.offlineFile,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
  );
  TrackRow copyWithCompanion(TracksCompanion data) {
    return TrackRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      albumArtist: data.albumArtist.present
          ? data.albumArtist.value
          : this.albumArtist,
      browseArtist: data.browseArtist.present
          ? data.browseArtist.value
          : this.browseArtist,
      album: data.album.present ? data.album.value : this.album,
      albumSort: data.albumSort.present ? data.albumSort.value : this.albumSort,
      albumKey: data.albumKey.present ? data.albumKey.value : this.albumKey,
      compilation: data.compilation.present
          ? data.compilation.value
          : this.compilation,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      discNumber: data.discNumber.present
          ? data.discNumber.value
          : this.discNumber,
      grouping: data.grouping.present ? data.grouping.value : this.grouping,
      work: data.work.present ? data.work.value : this.work,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      bitrateKbps: data.bitrateKbps.present
          ? data.bitrateKbps.value
          : this.bitrateKbps,
      format: data.format.present ? data.format.value : this.format,
      hasArtwork: data.hasArtwork.present
          ? data.hasArtwork.value
          : this.hasArtwork,
      coverArtId: data.coverArtId.present
          ? data.coverArtId.value
          : this.coverArtId,
      matchKey: data.matchKey.present ? data.matchKey.value : this.matchKey,
      offlineFile: data.offlineFile.present
          ? data.offlineFile.value
          : this.offlineFile,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('sourceId: $sourceId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('browseArtist: $browseArtist, ')
          ..write('album: $album, ')
          ..write('albumSort: $albumSort, ')
          ..write('albumKey: $albumKey, ')
          ..write('compilation: $compilation, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('grouping: $grouping, ')
          ..write('work: $work, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrateKbps: $bitrateKbps, ')
          ..write('format: $format, ')
          ..write('hasArtwork: $hasArtwork, ')
          ..write('coverArtId: $coverArtId, ')
          ..write('matchKey: $matchKey, ')
          ..write('offlineFile: $offlineFile, ')
          ..write('fileSize: $fileSize, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    source,
    sourceId,
    title,
    artist,
    albumArtist,
    browseArtist,
    album,
    albumSort,
    albumKey,
    compilation,
    trackNumber,
    discNumber,
    grouping,
    work,
    durationMs,
    bitrateKbps,
    format,
    hasArtwork,
    coverArtId,
    matchKey,
    offlineFile,
    fileSize,
    modifiedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.sourceId == this.sourceId &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.albumArtist == this.albumArtist &&
          other.browseArtist == this.browseArtist &&
          other.album == this.album &&
          other.albumSort == this.albumSort &&
          other.albumKey == this.albumKey &&
          other.compilation == this.compilation &&
          other.trackNumber == this.trackNumber &&
          other.discNumber == this.discNumber &&
          other.grouping == this.grouping &&
          other.work == this.work &&
          other.durationMs == this.durationMs &&
          other.bitrateKbps == this.bitrateKbps &&
          other.format == this.format &&
          other.hasArtwork == this.hasArtwork &&
          other.coverArtId == this.coverArtId &&
          other.matchKey == this.matchKey &&
          other.offlineFile == this.offlineFile &&
          other.fileSize == this.fileSize &&
          other.modifiedAt == this.modifiedAt);
}

class TracksCompanion extends UpdateCompanion<TrackRow> {
  final Value<int> id;
  final Value<TrackSource> source;
  final Value<String> sourceId;
  final Value<String?> title;
  final Value<String?> artist;
  final Value<String?> albumArtist;
  final Value<String> browseArtist;
  final Value<String?> album;
  final Value<String?> albumSort;
  final Value<String> albumKey;
  final Value<bool> compilation;
  final Value<int?> trackNumber;
  final Value<int?> discNumber;
  final Value<String?> grouping;
  final Value<String?> work;
  final Value<int?> durationMs;
  final Value<int?> bitrateKbps;
  final Value<String?> format;
  final Value<bool> hasArtwork;
  final Value<String?> coverArtId;
  final Value<String> matchKey;
  final Value<String?> offlineFile;
  final Value<int?> fileSize;
  final Value<DateTime?> modifiedAt;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.albumArtist = const Value.absent(),
    this.browseArtist = const Value.absent(),
    this.album = const Value.absent(),
    this.albumSort = const Value.absent(),
    this.albumKey = const Value.absent(),
    this.compilation = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.grouping = const Value.absent(),
    this.work = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrateKbps = const Value.absent(),
    this.format = const Value.absent(),
    this.hasArtwork = const Value.absent(),
    this.coverArtId = const Value.absent(),
    this.matchKey = const Value.absent(),
    this.offlineFile = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  });
  TracksCompanion.insert({
    this.id = const Value.absent(),
    required TrackSource source,
    required String sourceId,
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.albumArtist = const Value.absent(),
    required String browseArtist,
    this.album = const Value.absent(),
    this.albumSort = const Value.absent(),
    required String albumKey,
    this.compilation = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.grouping = const Value.absent(),
    this.work = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrateKbps = const Value.absent(),
    this.format = const Value.absent(),
    this.hasArtwork = const Value.absent(),
    this.coverArtId = const Value.absent(),
    this.matchKey = const Value.absent(),
    this.offlineFile = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  }) : source = Value(source),
       sourceId = Value(sourceId),
       browseArtist = Value(browseArtist),
       albumKey = Value(albumKey);
  static Insertable<TrackRow> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? sourceId,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? albumArtist,
    Expression<String>? browseArtist,
    Expression<String>? album,
    Expression<String>? albumSort,
    Expression<String>? albumKey,
    Expression<bool>? compilation,
    Expression<int>? trackNumber,
    Expression<int>? discNumber,
    Expression<String>? grouping,
    Expression<String>? work,
    Expression<int>? durationMs,
    Expression<int>? bitrateKbps,
    Expression<String>? format,
    Expression<bool>? hasArtwork,
    Expression<String>? coverArtId,
    Expression<String>? matchKey,
    Expression<String>? offlineFile,
    Expression<int>? fileSize,
    Expression<DateTime>? modifiedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (sourceId != null) 'source_id': sourceId,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (albumArtist != null) 'album_artist': albumArtist,
      if (browseArtist != null) 'browse_artist': browseArtist,
      if (album != null) 'album': album,
      if (albumSort != null) 'album_sort': albumSort,
      if (albumKey != null) 'album_key': albumKey,
      if (compilation != null) 'compilation': compilation,
      if (trackNumber != null) 'track_number': trackNumber,
      if (discNumber != null) 'disc_number': discNumber,
      if (grouping != null) 'grouping': grouping,
      if (work != null) 'work': work,
      if (durationMs != null) 'duration_ms': durationMs,
      if (bitrateKbps != null) 'bitrate_kbps': bitrateKbps,
      if (format != null) 'format': format,
      if (hasArtwork != null) 'has_artwork': hasArtwork,
      if (coverArtId != null) 'cover_art_id': coverArtId,
      if (matchKey != null) 'match_key': matchKey,
      if (offlineFile != null) 'offline_file': offlineFile,
      if (fileSize != null) 'file_size': fileSize,
      if (modifiedAt != null) 'modified_at': modifiedAt,
    });
  }

  TracksCompanion copyWith({
    Value<int>? id,
    Value<TrackSource>? source,
    Value<String>? sourceId,
    Value<String?>? title,
    Value<String?>? artist,
    Value<String?>? albumArtist,
    Value<String>? browseArtist,
    Value<String?>? album,
    Value<String?>? albumSort,
    Value<String>? albumKey,
    Value<bool>? compilation,
    Value<int?>? trackNumber,
    Value<int?>? discNumber,
    Value<String?>? grouping,
    Value<String?>? work,
    Value<int?>? durationMs,
    Value<int?>? bitrateKbps,
    Value<String?>? format,
    Value<bool>? hasArtwork,
    Value<String?>? coverArtId,
    Value<String>? matchKey,
    Value<String?>? offlineFile,
    Value<int?>? fileSize,
    Value<DateTime?>? modifiedAt,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      sourceId: sourceId ?? this.sourceId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      albumArtist: albumArtist ?? this.albumArtist,
      browseArtist: browseArtist ?? this.browseArtist,
      album: album ?? this.album,
      albumSort: albumSort ?? this.albumSort,
      albumKey: albumKey ?? this.albumKey,
      compilation: compilation ?? this.compilation,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      grouping: grouping ?? this.grouping,
      work: work ?? this.work,
      durationMs: durationMs ?? this.durationMs,
      bitrateKbps: bitrateKbps ?? this.bitrateKbps,
      format: format ?? this.format,
      hasArtwork: hasArtwork ?? this.hasArtwork,
      coverArtId: coverArtId ?? this.coverArtId,
      matchKey: matchKey ?? this.matchKey,
      offlineFile: offlineFile ?? this.offlineFile,
      fileSize: fileSize ?? this.fileSize,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $TracksTable.$convertersource.toSql(source.value),
      );
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (albumArtist.present) {
      map['album_artist'] = Variable<String>(albumArtist.value);
    }
    if (browseArtist.present) {
      map['browse_artist'] = Variable<String>(browseArtist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (albumSort.present) {
      map['album_sort'] = Variable<String>(albumSort.value);
    }
    if (albumKey.present) {
      map['album_key'] = Variable<String>(albumKey.value);
    }
    if (compilation.present) {
      map['compilation'] = Variable<bool>(compilation.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (discNumber.present) {
      map['disc_number'] = Variable<int>(discNumber.value);
    }
    if (grouping.present) {
      map['grouping'] = Variable<String>(grouping.value);
    }
    if (work.present) {
      map['work'] = Variable<String>(work.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (bitrateKbps.present) {
      map['bitrate_kbps'] = Variable<int>(bitrateKbps.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (hasArtwork.present) {
      map['has_artwork'] = Variable<bool>(hasArtwork.value);
    }
    if (coverArtId.present) {
      map['cover_art_id'] = Variable<String>(coverArtId.value);
    }
    if (matchKey.present) {
      map['match_key'] = Variable<String>(matchKey.value);
    }
    if (offlineFile.present) {
      map['offline_file'] = Variable<String>(offlineFile.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('sourceId: $sourceId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('browseArtist: $browseArtist, ')
          ..write('album: $album, ')
          ..write('albumSort: $albumSort, ')
          ..write('albumKey: $albumKey, ')
          ..write('compilation: $compilation, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('grouping: $grouping, ')
          ..write('work: $work, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrateKbps: $bitrateKbps, ')
          ..write('format: $format, ')
          ..write('hasArtwork: $hasArtwork, ')
          ..write('coverArtId: $coverArtId, ')
          ..write('matchKey: $matchKey, ')
          ..write('offlineFile: $offlineFile, ')
          ..write('fileSize: $fileSize, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }
}

class $TrackGenresTable extends TrackGenres
    with TableInfo<$TrackGenresTable, TrackGenre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackGenresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, genre];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_genres';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackGenre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, genre};
  @override
  TrackGenre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackGenre(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      )!,
    );
  }

  @override
  $TrackGenresTable createAlias(String alias) {
    return $TrackGenresTable(attachedDatabase, alias);
  }
}

class TrackGenre extends DataClass implements Insertable<TrackGenre> {
  final int trackId;
  final String genre;
  const TrackGenre({required this.trackId, required this.genre});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<int>(trackId);
    map['genre'] = Variable<String>(genre);
    return map;
  }

  TrackGenresCompanion toCompanion(bool nullToAbsent) {
    return TrackGenresCompanion(trackId: Value(trackId), genre: Value(genre));
  }

  factory TrackGenre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackGenre(
      trackId: serializer.fromJson<int>(json['trackId']),
      genre: serializer.fromJson<String>(json['genre']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<int>(trackId),
      'genre': serializer.toJson<String>(genre),
    };
  }

  TrackGenre copyWith({int? trackId, String? genre}) =>
      TrackGenre(trackId: trackId ?? this.trackId, genre: genre ?? this.genre);
  TrackGenre copyWithCompanion(TrackGenresCompanion data) {
    return TrackGenre(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      genre: data.genre.present ? data.genre.value : this.genre,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackGenre(')
          ..write('trackId: $trackId, ')
          ..write('genre: $genre')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, genre);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackGenre &&
          other.trackId == this.trackId &&
          other.genre == this.genre);
}

class TrackGenresCompanion extends UpdateCompanion<TrackGenre> {
  final Value<int> trackId;
  final Value<String> genre;
  final Value<int> rowid;
  const TrackGenresCompanion({
    this.trackId = const Value.absent(),
    this.genre = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackGenresCompanion.insert({
    required int trackId,
    required String genre,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       genre = Value(genre);
  static Insertable<TrackGenre> custom({
    Expression<int>? trackId,
    Expression<String>? genre,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (genre != null) 'genre': genre,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackGenresCompanion copyWith({
    Value<int>? trackId,
    Value<String>? genre,
    Value<int>? rowid,
  }) {
    return TrackGenresCompanion(
      trackId: trackId ?? this.trackId,
      genre: genre ?? this.genre,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackGenresCompanion(')
          ..write('trackId: $trackId, ')
          ..write('genre: $genre, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackComposersTable extends TrackComposers
    with TableInfo<$TrackComposersTable, TrackComposer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackComposersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _composerMeta = const VerificationMeta(
    'composer',
  );
  @override
  late final GeneratedColumn<String> composer = GeneratedColumn<String>(
    'composer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortKeyMeta = const VerificationMeta(
    'sortKey',
  );
  @override
  late final GeneratedColumn<String> sortKey = GeneratedColumn<String>(
    'sort_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, composer, sortKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_composers';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackComposer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('composer')) {
      context.handle(
        _composerMeta,
        composer.isAcceptableOrUnknown(data['composer']!, _composerMeta),
      );
    } else if (isInserting) {
      context.missing(_composerMeta);
    }
    if (data.containsKey('sort_key')) {
      context.handle(
        _sortKeyMeta,
        sortKey.isAcceptableOrUnknown(data['sort_key']!, _sortKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, composer};
  @override
  TrackComposer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackComposer(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
      composer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}composer'],
      )!,
      sortKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_key'],
      ),
    );
  }

  @override
  $TrackComposersTable createAlias(String alias) {
    return $TrackComposersTable(attachedDatabase, alias);
  }
}

class TrackComposer extends DataClass implements Insertable<TrackComposer> {
  final int trackId;
  final String composer;

  /// Clé de tri TSOC, si présente.
  final String? sortKey;
  const TrackComposer({
    required this.trackId,
    required this.composer,
    this.sortKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<int>(trackId);
    map['composer'] = Variable<String>(composer);
    if (!nullToAbsent || sortKey != null) {
      map['sort_key'] = Variable<String>(sortKey);
    }
    return map;
  }

  TrackComposersCompanion toCompanion(bool nullToAbsent) {
    return TrackComposersCompanion(
      trackId: Value(trackId),
      composer: Value(composer),
      sortKey: sortKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sortKey),
    );
  }

  factory TrackComposer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackComposer(
      trackId: serializer.fromJson<int>(json['trackId']),
      composer: serializer.fromJson<String>(json['composer']),
      sortKey: serializer.fromJson<String?>(json['sortKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<int>(trackId),
      'composer': serializer.toJson<String>(composer),
      'sortKey': serializer.toJson<String?>(sortKey),
    };
  }

  TrackComposer copyWith({
    int? trackId,
    String? composer,
    Value<String?> sortKey = const Value.absent(),
  }) => TrackComposer(
    trackId: trackId ?? this.trackId,
    composer: composer ?? this.composer,
    sortKey: sortKey.present ? sortKey.value : this.sortKey,
  );
  TrackComposer copyWithCompanion(TrackComposersCompanion data) {
    return TrackComposer(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      composer: data.composer.present ? data.composer.value : this.composer,
      sortKey: data.sortKey.present ? data.sortKey.value : this.sortKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackComposer(')
          ..write('trackId: $trackId, ')
          ..write('composer: $composer, ')
          ..write('sortKey: $sortKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, composer, sortKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackComposer &&
          other.trackId == this.trackId &&
          other.composer == this.composer &&
          other.sortKey == this.sortKey);
}

class TrackComposersCompanion extends UpdateCompanion<TrackComposer> {
  final Value<int> trackId;
  final Value<String> composer;
  final Value<String?> sortKey;
  final Value<int> rowid;
  const TrackComposersCompanion({
    this.trackId = const Value.absent(),
    this.composer = const Value.absent(),
    this.sortKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackComposersCompanion.insert({
    required int trackId,
    required String composer,
    this.sortKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       composer = Value(composer);
  static Insertable<TrackComposer> custom({
    Expression<int>? trackId,
    Expression<String>? composer,
    Expression<String>? sortKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (composer != null) 'composer': composer,
      if (sortKey != null) 'sort_key': sortKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackComposersCompanion copyWith({
    Value<int>? trackId,
    Value<String>? composer,
    Value<String?>? sortKey,
    Value<int>? rowid,
  }) {
    return TrackComposersCompanion(
      trackId: trackId ?? this.trackId,
      composer: composer ?? this.composer,
      sortKey: sortKey ?? this.sortKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (composer.present) {
      map['composer'] = Variable<String>(composer.value);
    }
    if (sortKey.present) {
      map['sort_key'] = Variable<String>(sortKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackComposersCompanion(')
          ..write('trackId: $trackId, ')
          ..write('composer: $composer, ')
          ..write('sortKey: $sortKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CatalogDatabase extends GeneratedDatabase {
  _$CatalogDatabase(QueryExecutor e) : super(e);
  $CatalogDatabaseManager get managers => $CatalogDatabaseManager(this);
  late final $TracksTable tracks = $TracksTable(this);
  late final $TrackGenresTable trackGenres = $TrackGenresTable(this);
  late final $TrackComposersTable trackComposers = $TrackComposersTable(this);
  late final Index tracksAlbumKey = Index(
    'tracks_album_key',
    'CREATE INDEX tracks_album_key ON tracks (album_key)',
  );
  late final Index tracksBrowseArtist = Index(
    'tracks_browse_artist',
    'CREATE INDEX tracks_browse_artist ON tracks (browse_artist)',
  );
  late final Index tracksMatchKey = Index(
    'tracks_match_key',
    'CREATE INDEX tracks_match_key ON tracks (match_key)',
  );
  late final Index trackGenresGenre = Index(
    'track_genres_genre',
    'CREATE INDEX track_genres_genre ON track_genres (genre)',
  );
  late final Index trackComposersComposer = Index(
    'track_composers_composer',
    'CREATE INDEX track_composers_composer ON track_composers (composer)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tracks,
    trackGenres,
    trackComposers,
    tracksAlbumKey,
    tracksBrowseArtist,
    tracksMatchKey,
    trackGenresGenre,
    trackComposersComposer,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_genres', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_composers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TracksTableCreateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  required TrackSource source,
  required String sourceId,
  Value<String?> title,
  Value<String?> artist,
  Value<String?> albumArtist,
  required String browseArtist,
  Value<String?> album,
  Value<String?> albumSort,
  required String albumKey,
  Value<bool> compilation,
  Value<int?> trackNumber,
  Value<int?> discNumber,
  Value<String?> grouping,
  Value<String?> work,
  Value<int?> durationMs,
  Value<int?> bitrateKbps,
  Value<String?> format,
  Value<bool> hasArtwork,
  Value<String?> coverArtId,
  Value<String> matchKey,
  Value<String?> offlineFile,
  Value<int?> fileSize,
  Value<DateTime?> modifiedAt,
});
typedef $$TracksTableUpdateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  Value<TrackSource> source,
  Value<String> sourceId,
  Value<String?> title,
  Value<String?> artist,
  Value<String?> albumArtist,
  Value<String> browseArtist,
  Value<String?> album,
  Value<String?> albumSort,
  Value<String> albumKey,
  Value<bool> compilation,
  Value<int?> trackNumber,
  Value<int?> discNumber,
  Value<String?> grouping,
  Value<String?> work,
  Value<int?> durationMs,
  Value<int?> bitrateKbps,
  Value<String?> format,
  Value<bool> hasArtwork,
  Value<String?> coverArtId,
  Value<String> matchKey,
  Value<String?> offlineFile,
  Value<int?> fileSize,
  Value<DateTime?> modifiedAt,
});

final class $$TracksTableReferences
    extends BaseReferences<_$CatalogDatabase, $TracksTable, TrackRow> {
  $$TracksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TrackGenresTable, List<TrackGenre>>
  _trackGenresRefsTable(_$CatalogDatabase db) => MultiTypedResultKey.fromTable(
    db.trackGenres,
    aliasName: 'tracks__id__track_genres__track_id',
  );

  $$TrackGenresTableProcessedTableManager get trackGenresRefs {
    final manager = $$TrackGenresTableTableManager(
      $_db,
      $_db.trackGenres,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackGenresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackComposersTable, List<TrackComposer>>
  _trackComposersRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.trackComposers,
        aliasName: 'tracks__id__track_composers__track_id',
      );

  $$TrackComposersTableProcessedTableManager get trackComposersRefs {
    final manager = $$TrackComposersTableTableManager(
      $_db,
      $_db.trackComposers,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackComposersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TracksTableFilterComposer
    extends Composer<_$CatalogDatabase, $TracksTable> {
  $$TracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TrackSource, TrackSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get browseArtist => $composableBuilder(
    column: $table.browseArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumSort => $composableBuilder(
    column: $table.albumSort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get compilation => $composableBuilder(
    column: $table.compilation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grouping => $composableBuilder(
    column: $table.grouping,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasArtwork => $composableBuilder(
    column: $table.hasArtwork,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverArtId => $composableBuilder(
    column: $table.coverArtId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchKey => $composableBuilder(
    column: $table.matchKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get offlineFile => $composableBuilder(
    column: $table.offlineFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> trackGenresRefs(
    Expression<bool> Function($$TrackGenresTableFilterComposer f) f,
  ) {
    final $$TrackGenresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackGenres,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackGenresTableFilterComposer(
            $db: $db,
            $table: $db.trackGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackComposersRefs(
    Expression<bool> Function($$TrackComposersTableFilterComposer f) f,
  ) {
    final $$TrackComposersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackComposers,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackComposersTableFilterComposer(
            $db: $db,
            $table: $db.trackComposers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableOrderingComposer
    extends Composer<_$CatalogDatabase, $TracksTable> {
  $$TracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get browseArtist => $composableBuilder(
    column: $table.browseArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumSort => $composableBuilder(
    column: $table.albumSort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get compilation => $composableBuilder(
    column: $table.compilation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grouping => $composableBuilder(
    column: $table.grouping,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasArtwork => $composableBuilder(
    column: $table.hasArtwork,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverArtId => $composableBuilder(
    column: $table.coverArtId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchKey => $composableBuilder(
    column: $table.matchKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get offlineFile => $composableBuilder(
    column: $table.offlineFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TracksTableAnnotationComposer
    extends Composer<_$CatalogDatabase, $TracksTable> {
  $$TracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TrackSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get browseArtist => $composableBuilder(
    column: $table.browseArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<String> get albumSort =>
      $composableBuilder(column: $table.albumSort, builder: (column) => column);

  GeneratedColumn<String> get albumKey =>
      $composableBuilder(column: $table.albumKey, builder: (column) => column);

  GeneratedColumn<bool> get compilation => $composableBuilder(
    column: $table.compilation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grouping =>
      $composableBuilder(column: $table.grouping, builder: (column) => column);

  GeneratedColumn<String> get work =>
      $composableBuilder(column: $table.work, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<bool> get hasArtwork => $composableBuilder(
    column: $table.hasArtwork,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverArtId => $composableBuilder(
    column: $table.coverArtId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchKey =>
      $composableBuilder(column: $table.matchKey, builder: (column) => column);

  GeneratedColumn<String> get offlineFile => $composableBuilder(
    column: $table.offlineFile,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  Expression<T> trackGenresRefs<T extends Object>(
    Expression<T> Function($$TrackGenresTableAnnotationComposer a) f,
  ) {
    final $$TrackGenresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackGenres,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackGenresTableAnnotationComposer(
            $db: $db,
            $table: $db.trackGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackComposersRefs<T extends Object>(
    Expression<T> Function($$TrackComposersTableAnnotationComposer a) f,
  ) {
    final $$TrackComposersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackComposers,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackComposersTableAnnotationComposer(
            $db: $db,
            $table: $db.trackComposers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          $TracksTable,
          TrackRow,
          $$TracksTableFilterComposer,
          $$TracksTableOrderingComposer,
          $$TracksTableAnnotationComposer,
          $$TracksTableCreateCompanionBuilder,
          $$TracksTableUpdateCompanionBuilder,
          (TrackRow, $$TracksTableReferences),
          TrackRow,
          PrefetchHooks Function({
            bool trackGenresRefs,
            bool trackComposersRefs,
          })
        > {
  $$TracksTableTableManager(_$CatalogDatabase db, $TracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<TrackSource> source = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> albumArtist = const Value.absent(),
                Value<String> browseArtist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<String?> albumSort = const Value.absent(),
                Value<String> albumKey = const Value.absent(),
                Value<bool> compilation = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<String?> grouping = const Value.absent(),
                Value<String?> work = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrateKbps = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<bool> hasArtwork = const Value.absent(),
                Value<String?> coverArtId = const Value.absent(),
                Value<String> matchKey = const Value.absent(),
                Value<String?> offlineFile = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                source: source,
                sourceId: sourceId,
                title: title,
                artist: artist,
                albumArtist: albumArtist,
                browseArtist: browseArtist,
                album: album,
                albumSort: albumSort,
                albumKey: albumKey,
                compilation: compilation,
                trackNumber: trackNumber,
                discNumber: discNumber,
                grouping: grouping,
                work: work,
                durationMs: durationMs,
                bitrateKbps: bitrateKbps,
                format: format,
                hasArtwork: hasArtwork,
                coverArtId: coverArtId,
                matchKey: matchKey,
                offlineFile: offlineFile,
                fileSize: fileSize,
                modifiedAt: modifiedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required TrackSource source,
                required String sourceId,
                Value<String?> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> albumArtist = const Value.absent(),
                required String browseArtist,
                Value<String?> album = const Value.absent(),
                Value<String?> albumSort = const Value.absent(),
                required String albumKey,
                Value<bool> compilation = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<String?> grouping = const Value.absent(),
                Value<String?> work = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrateKbps = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<bool> hasArtwork = const Value.absent(),
                Value<String?> coverArtId = const Value.absent(),
                Value<String> matchKey = const Value.absent(),
                Value<String?> offlineFile = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
              }) => TracksCompanion.insert(
                id: id,
                source: source,
                sourceId: sourceId,
                title: title,
                artist: artist,
                albumArtist: albumArtist,
                browseArtist: browseArtist,
                album: album,
                albumSort: albumSort,
                albumKey: albumKey,
                compilation: compilation,
                trackNumber: trackNumber,
                discNumber: discNumber,
                grouping: grouping,
                work: work,
                durationMs: durationMs,
                bitrateKbps: bitrateKbps,
                format: format,
                hasArtwork: hasArtwork,
                coverArtId: coverArtId,
                matchKey: matchKey,
                offlineFile: offlineFile,
                fileSize: fileSize,
                modifiedAt: modifiedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TracksTable, TrackRow>(table),
                  $$TracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({trackGenresRefs = false, trackComposersRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (trackGenresRefs) db.trackGenres,
                    if (trackComposersRefs) db.trackComposers,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (trackGenresRefs)
                        await $_getPrefetchedDataByColumns<
                          TrackRow,
                          $TracksTable,
                          TrackGenre,
                          $TrackGenresTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackGenresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackGenresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (trackComposersRefs)
                        await $_getPrefetchedDataByColumns<
                          TrackRow,
                          $TracksTable,
                          TrackComposer,
                          $TrackComposersTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackComposersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackComposersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TracksTableProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      $TracksTable,
      TrackRow,
      $$TracksTableFilterComposer,
      $$TracksTableOrderingComposer,
      $$TracksTableAnnotationComposer,
      $$TracksTableCreateCompanionBuilder,
      $$TracksTableUpdateCompanionBuilder,
      (TrackRow, $$TracksTableReferences),
      TrackRow,
      PrefetchHooks Function({bool trackGenresRefs, bool trackComposersRefs})
    >;
typedef $$TrackGenresTableCreateCompanionBuilder =
    TrackGenresCompanion Function({
      required int trackId,
      required String genre,
      Value<int> rowid,
    });
typedef $$TrackGenresTableUpdateCompanionBuilder =
    TrackGenresCompanion Function({
      Value<int> trackId,
      Value<String> genre,
      Value<int> rowid,
    });

final class $$TrackGenresTableReferences
    extends BaseReferences<_$CatalogDatabase, $TrackGenresTable, TrackGenre> {
  $$TrackGenresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$CatalogDatabase db) =>
      db.tracks.createAlias('track_genres__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackGenresTableFilterComposer
    extends Composer<_$CatalogDatabase, $TrackGenresTable> {
  $$TrackGenresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackGenresTableOrderingComposer
    extends Composer<_$CatalogDatabase, $TrackGenresTable> {
  $$TrackGenresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackGenresTableAnnotationComposer
    extends Composer<_$CatalogDatabase, $TrackGenresTable> {
  $$TrackGenresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackGenresTableTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          $TrackGenresTable,
          TrackGenre,
          $$TrackGenresTableFilterComposer,
          $$TrackGenresTableOrderingComposer,
          $$TrackGenresTableAnnotationComposer,
          $$TrackGenresTableCreateCompanionBuilder,
          $$TrackGenresTableUpdateCompanionBuilder,
          (TrackGenre, $$TrackGenresTableReferences),
          TrackGenre,
          PrefetchHooks Function({bool trackId})
        > {
  $$TrackGenresTableTableManager(_$CatalogDatabase db, $TrackGenresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackGenresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackGenresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackGenresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> trackId = const Value.absent(),
                Value<String> genre = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackGenresCompanion(
                trackId: trackId,
                genre: genre,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int trackId,
                required String genre,
                Value<int> rowid = const Value.absent(),
              }) => TrackGenresCompanion.insert(
                trackId: trackId,
                genre: genre,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackGenresTable, TrackGenre>(table),
                  $$TrackGenresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$TrackGenresTableReferences
                            ._trackIdTable(db),
                        referencedColumn: $$TrackGenresTableReferences
                            ._trackIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrackGenresTableProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      $TrackGenresTable,
      TrackGenre,
      $$TrackGenresTableFilterComposer,
      $$TrackGenresTableOrderingComposer,
      $$TrackGenresTableAnnotationComposer,
      $$TrackGenresTableCreateCompanionBuilder,
      $$TrackGenresTableUpdateCompanionBuilder,
      (TrackGenre, $$TrackGenresTableReferences),
      TrackGenre,
      PrefetchHooks Function({bool trackId})
    >;
typedef $$TrackComposersTableCreateCompanionBuilder =
    TrackComposersCompanion Function({
      required int trackId,
      required String composer,
      Value<String?> sortKey,
      Value<int> rowid,
    });
typedef $$TrackComposersTableUpdateCompanionBuilder =
    TrackComposersCompanion Function({
      Value<int> trackId,
      Value<String> composer,
      Value<String?> sortKey,
      Value<int> rowid,
    });

final class $$TrackComposersTableReferences
    extends
        BaseReferences<_$CatalogDatabase, $TrackComposersTable, TrackComposer> {
  $$TrackComposersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TracksTable _trackIdTable(_$CatalogDatabase db) =>
      db.tracks.createAlias('track_composers__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackComposersTableFilterComposer
    extends Composer<_$CatalogDatabase, $TrackComposersTable> {
  $$TrackComposersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get composer => $composableBuilder(
    column: $table.composer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortKey => $composableBuilder(
    column: $table.sortKey,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackComposersTableOrderingComposer
    extends Composer<_$CatalogDatabase, $TrackComposersTable> {
  $$TrackComposersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get composer => $composableBuilder(
    column: $table.composer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortKey => $composableBuilder(
    column: $table.sortKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackComposersTableAnnotationComposer
    extends Composer<_$CatalogDatabase, $TrackComposersTable> {
  $$TrackComposersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get composer =>
      $composableBuilder(column: $table.composer, builder: (column) => column);

  GeneratedColumn<String> get sortKey =>
      $composableBuilder(column: $table.sortKey, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackComposersTableTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          $TrackComposersTable,
          TrackComposer,
          $$TrackComposersTableFilterComposer,
          $$TrackComposersTableOrderingComposer,
          $$TrackComposersTableAnnotationComposer,
          $$TrackComposersTableCreateCompanionBuilder,
          $$TrackComposersTableUpdateCompanionBuilder,
          (TrackComposer, $$TrackComposersTableReferences),
          TrackComposer,
          PrefetchHooks Function({bool trackId})
        > {
  $$TrackComposersTableTableManager(
    _$CatalogDatabase db,
    $TrackComposersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackComposersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackComposersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackComposersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> trackId = const Value.absent(),
                Value<String> composer = const Value.absent(),
                Value<String?> sortKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackComposersCompanion(
                trackId: trackId,
                composer: composer,
                sortKey: sortKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int trackId,
                required String composer,
                Value<String?> sortKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackComposersCompanion.insert(
                trackId: trackId,
                composer: composer,
                sortKey: sortKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackComposersTable, TrackComposer>(table),
                  $$TrackComposersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$TrackComposersTableReferences
                            ._trackIdTable(db),
                        referencedColumn: $$TrackComposersTableReferences
                            ._trackIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrackComposersTableProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      $TrackComposersTable,
      TrackComposer,
      $$TrackComposersTableFilterComposer,
      $$TrackComposersTableOrderingComposer,
      $$TrackComposersTableAnnotationComposer,
      $$TrackComposersTableCreateCompanionBuilder,
      $$TrackComposersTableUpdateCompanionBuilder,
      (TrackComposer, $$TrackComposersTableReferences),
      TrackComposer,
      PrefetchHooks Function({bool trackId})
    >;

class $CatalogDatabaseManager {
  final _$CatalogDatabase _db;
  $CatalogDatabaseManager(this._db);
  $$TracksTableTableManager get tracks =>
      $$TracksTableTableManager(_db, _db.tracks);
  $$TrackGenresTableTableManager get trackGenres =>
      $$TrackGenresTableTableManager(_db, _db.trackGenres);
  $$TrackComposersTableTableManager get trackComposers =>
      $$TrackComposersTableTableManager(_db, _db.trackComposers);
}
