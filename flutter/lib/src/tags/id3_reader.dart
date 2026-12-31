import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'id3_genres.dart';
import 'track_tags.dart';

/// Lecteur de tags ID3 (v2.2, v2.3, v2.4, avec repli sur ID3v1), en Dart pur.
///
/// Les frames compressés ou chiffrés sont ignorés. La pochette n'est copiée
/// que si [includeArtwork] est vrai : une analyse de bibliothèque n'a besoin
/// que de savoir si elle existe.
abstract final class Id3Reader {
  /// Borne la mémoire de l'analyse même si la taille du tag est corrompue.
  static int? tagSize(Uint8List header, int fileLength) {
    if (!isId3v2Header(header) || header[3] < 2 || header[3] > 4) return null;
    final size = _synchsafe(header, 6);
    return size <= 32 * 1024 * 1024 && size + 10 <= fileLength ? size : null;
  }

  /// Lit les tags d'un fichier MP3. Renvoie `null` s'il n'a aucun tag ID3.
  static Future<TrackTags?> readFile(
    String path, {
    bool includeArtwork = false,
  }) async {
    final file = await File(path).open();
    try {
      final header = await file.read(10);
      final length = await file.length();
      final size = tagSize(header, length);
      if (size != null) {
        final buffer = Uint8List(10 + size)..setAll(0, header);
        final read = await file.readInto(buffer, 10);
        return parse(
          Uint8List.sublistView(buffer, 0, 10 + read),
          includeArtwork: includeArtwork,
        );
      }
      if (length < 128) return null;
      await file.setPosition(length - 128);
      return parseId3v1(await file.read(128));
    } finally {
      await file.close();
    }
  }

  /// Vrai si [bytes] commence par un en-tête ID3v2 valide.
  static bool isId3v2Header(Uint8List bytes) =>
      bytes.length >= 10 &&
      bytes[0] == 0x49 && // I
      bytes[1] == 0x44 && // D
      bytes[2] == 0x33 && // 3
      bytes[3] != 0xFF &&
      bytes[4] != 0xFF &&
      bytes[6] < 0x80 &&
      bytes[7] < 0x80 &&
      bytes[8] < 0x80 &&
      bytes[9] < 0x80;

  /// Analyse un tag ID3v2 situé au début de [data].
  static TrackTags? parse(Uint8List data, {bool includeArtwork = false}) {
    if (!isId3v2Header(data)) return null;
    final major = data[3];
    if (major < 2 || major > 4) return null;
    final flags = data[5];
    final unsyncAll = flags & 0x80 != 0;
    var tag = Uint8List.sublistView(
      data,
      10,
      min(10 + _synchsafe(data, 6), data.length),
    );
    // En v2.2 et v2.3, la désynchronisation s'applique à tout le tag ; en v2.4,
    // frame par frame.
    if (unsyncAll && major < 4) tag = _removeUnsync(tag);

    var pos = 0;
    if (flags & 0x40 != 0) {
      if (major == 2) return null; // v2.2 : bit de compression, non supporté.
      if (tag.length < 4) return null;
      pos = major == 3 ? 4 + _uint32(tag, 0) : _synchsafe(tag, 0);
    }

    final idLength = major == 2 ? 3 : 4;
    final headerLength = major == 2 ? 6 : 10;
    final builder = _TagBuilder(includeArtwork: includeArtwork);

    while (pos + headerLength <= tag.length) {
      if (tag[pos] == 0) break; // Remplissage.
      if (!_isFrameId(tag, pos, idLength)) break;
      final id = ascii.decode(Uint8List.sublistView(tag, pos, pos + idLength));
      final int size = switch (major) {
        2 => (tag[pos + 3] << 16) | (tag[pos + 4] << 8) | tag[pos + 5],
        3 => _uint32(tag, pos + 4),
        _ => _v24FrameSize(tag, pos),
      };
      final format = major == 2 ? 0 : tag[pos + 9];
      var start = pos + headerLength;
      final end = start + size;
      if (end > tag.length) break;
      pos = end;

      var compressedOrEncrypted = false;
      var frameUnsync = false;
      if (major == 3) {
        compressedOrEncrypted = format & 0xC0 != 0;
        if (format & 0x20 != 0) start += 1; // Identifiant de groupe.
      } else if (major == 4) {
        compressedOrEncrypted = format & 0x0C != 0;
        if (format & 0x40 != 0) start += 1; // Identifiant de groupe.
        if (format & 0x01 != 0) start += 4; // Indicateur de longueur.
        frameUnsync = unsyncAll || format & 0x02 != 0;
      }
      if (compressedOrEncrypted || start > end) continue;

      var content = Uint8List.sublistView(tag, start, end);
      if (frameUnsync) content = _removeUnsync(content);
      builder.add(major == 2 ? (_v22Ids[id] ?? id) : id, content);
    }
    return builder.build();
  }

  /// Analyse un tag ID3v1 (les 128 derniers octets du fichier).
  static TrackTags? parseId3v1(Uint8List data) {
    if (data.length < 128) return null;
    final tag = Uint8List.sublistView(data, data.length - 128);
    if (tag[0] != 0x54 || tag[1] != 0x41 || tag[2] != 0x47) return null; // TAG
    String? field(int offset, int length) {
      final bytes = Uint8List.sublistView(tag, offset, offset + length);
      final zero = bytes.indexOf(0);
      final value = latin1
          .decode(zero < 0 ? bytes : Uint8List.sublistView(bytes, 0, zero))
          .trim();
      return value.isEmpty ? null : value;
    }

    final genre = tag[127];
    return TrackTags(
      title: field(3, 30),
      artist: field(33, 30),
      album: field(63, 30),
      genres: genre < id3v1Genres.length ? [id3v1Genres[genre]] : const [],
      // ID3v1.1 : numéro de piste dans le dernier octet du commentaire.
      trackNumber: tag[125] == 0 && tag[126] != 0 ? tag[126] : null,
    );
  }

  static const _v22Ids = {
    'TT1': 'TIT1',
    'TT2': 'TIT2',
    'TP1': 'TPE1',
    'TP2': 'TPE2',
    'TAL': 'TALB',
    'TCM': 'TCOM',
    'TCO': 'TCON',
    'TCP': 'TCMP',
    'TRK': 'TRCK',
    'TPA': 'TPOS',
    'TSA': 'TSOA',
    'TSC': 'TSOC',
    'TLE': 'TLEN',
    'GP1': 'GRP1',
  };

  static int _synchsafe(Uint8List b, int offset) =>
      (b[offset] << 21) |
      (b[offset + 1] << 14) |
      (b[offset + 2] << 7) |
      b[offset + 3];

  static int _uint32(Uint8List b, int offset) =>
      (b[offset] << 24) |
      (b[offset + 1] << 16) |
      (b[offset + 2] << 8) |
      b[offset + 3];

  static bool _isFrameId(Uint8List b, int offset, int length) {
    if (offset + length > b.length) return false;
    for (var i = offset; i < offset + length; i++) {
      final c = b[i];
      final upper = c >= 0x41 && c <= 0x5A;
      final digit = c >= 0x30 && c <= 0x39;
      if (!upper && !digit) return false;
    }
    return true;
  }

  /// Taille d'un frame v2.4. La norme impose un entier synchsafe, mais
  /// d'anciennes versions d'iTunes écrivaient un entier ordinaire : on retient
  /// l'interprétation qui tombe sur une frontière de frame.
  static int _v24FrameSize(Uint8List tag, int pos) {
    final plain = _uint32(tag, pos + 4);
    final highBit = (tag[pos + 4] | tag[pos + 5] | tag[pos + 6] | tag[pos + 7]);
    if (highBit & 0x80 != 0) return plain;
    final safe = _synchsafe(tag, pos + 4);
    if (safe == plain || _isFrameBoundary(tag, pos + 10 + safe)) return safe;
    if (_isFrameBoundary(tag, pos + 10 + plain)) return plain;
    return safe;
  }

  static bool _isFrameBoundary(Uint8List tag, int offset) =>
      offset == tag.length ||
      (offset < tag.length && tag[offset] == 0) ||
      _isFrameId(tag, offset, 4);

  /// Retire les octets 0x00 insérés après chaque 0xFF (désynchronisation).
  static Uint8List _removeUnsync(Uint8List bytes) {
    final out = BytesBuilder(copy: false);
    var from = 0;
    for (var i = 0; i < bytes.length - 1; i++) {
      if (bytes[i] == 0xFF && bytes[i + 1] == 0x00) {
        out.add(Uint8List.sublistView(bytes, from, i + 1));
        from = i + 2;
        i++;
      }
    }
    if (from == 0) return bytes;
    out.add(Uint8List.sublistView(bytes, from));
    return out.takeBytes();
  }
}

class _TagBuilder {
  _TagBuilder({required this.includeArtwork});

  final bool includeArtwork;
  final _texts = <String, List<String>>{};
  var _hasArtwork = false;
  Artwork? _artwork;
  var _artworkIsFrontCover = false;

  void add(String id, Uint8List content) {
    if (id == 'APIC' || id == 'PIC') {
      _hasArtwork = true;
      if (includeArtwork && !_artworkIsFrontCover) {
        final picture = _parsePicture(content, v22: id == 'PIC');
        if (picture != null && (_artwork == null || picture.$1 == 3)) {
          _artwork = picture.$2;
          _artworkIsFrontCover = picture.$1 == 3;
        }
      }
      return;
    }
    if (id == 'TXXX') {
      // Texte personnalisé : description, puis valeur(s). Rangé sous
      // « TXXX:<DESCRIPTION> ».
      final values = _decodeText(content, keepEmpty: true);
      if (values.length >= 2) {
        final key = 'TXXX:${values.first.toUpperCase()}';
        final rest = [
          for (final v in values.skip(1))
            if (v.isNotEmpty) v,
        ];
        _texts.putIfAbsent(key, () => rest);
      }
      return;
    }
    if (id.startsWith('T') || id == 'GRP1') {
      // La première occurrence d'un frame texte l'emporte.
      _texts.putIfAbsent(id, () => _decodeText(content));
    }
  }

  TrackTags build() {
    String? first(String id) {
      final values = _texts[id];
      return values == null || values.isEmpty ? null : values.first;
    }

    int? number(String id) =>
        int.tryParse(first(id)?.split('/').first.trim() ?? '');

    return TrackTags(
      title: first('TIT2'),
      artist: first('TPE1'),
      albumArtist: first('TPE2'),
      album: first('TALB'),
      albumSort: first('TSOA'),
      composers: _texts['TCOM'] ?? const [],
      composerSort: first('TSOC'),
      genres: _parseGenres(_texts['TCON'] ?? const []),
      compilation: first('TCMP') == '1',
      trackNumber: number('TRCK'),
      discNumber: number('TPOS'),
      // GROUPING : frame iTunes GRP1, à défaut TXXX « GROUPING » (Mp3tag).
      grouping: first('GRP1') ?? first('TXXX:GROUPING'),
      work: first('TIT1'),
      durationMs: number('TLEN'),
      hasArtwork: _hasArtwork,
      artwork: _artwork,
    );
  }

  /// Décode un frame texte : un octet d'encodage, puis une ou plusieurs
  /// valeurs séparées par un caractère nul. Les valeurs vides sont écartées.
  static List<String> _decodeText(Uint8List content, {bool keepEmpty = false}) {
    if (content.isEmpty) return const [];
    final body = Uint8List.sublistView(content, 1);
    final values = switch (content[0]) {
      1 => _decodeUtf16(body, bigEndian: false),
      2 => _decodeUtf16(body, bigEndian: true),
      3 => _split8(body, (b) => utf8.decode(b, allowMalformed: true)),
      _ => _split8(body, latin1.decode),
    };
    return [
      for (final v in values)
        if (keepEmpty || v.trim().isNotEmpty) v.trim(),
    ];
  }

  static List<String> _split8(
    Uint8List bytes,
    String Function(Uint8List) decode,
  ) {
    final values = <String>[];
    var from = 0;
    for (var i = 0; i <= bytes.length; i++) {
      if (i == bytes.length || bytes[i] == 0) {
        values.add(decode(Uint8List.sublistView(bytes, from, i)));
        from = i + 1;
      }
    }
    return values;
  }

  /// UTF-16 avec marque d'ordre d'octets éventuelle en tête de chaque valeur.
  static List<String> _decodeUtf16(Uint8List bytes, {required bool bigEndian}) {
    final values = <String>[];
    var units = <int>[];
    var be = bigEndian;
    var atStart = true;
    for (var i = 0; i + 1 < bytes.length; i += 2) {
      final unit = be
          ? (bytes[i] << 8) | bytes[i + 1]
          : (bytes[i + 1] << 8) | bytes[i];
      if (atStart) {
        atStart = false;
        if (unit == 0xFEFF) continue;
        if (unit == 0xFFFE) {
          be = !be;
          continue;
        }
      }
      if (unit == 0) {
        values.add(String.fromCharCodes(units));
        units = <int>[];
        atStart = true;
        be = bigEndian;
        continue;
      }
      units.add(unit);
    }
    if (units.isNotEmpty) values.add(String.fromCharCodes(units));
    return values;
  }

  /// Résout les références ID3v1 de TCON : « (32) », « (32)Baroque »,
  /// « 32 » (v2.4), « (RX) », « (CR) ». Un texte explicite l'emporte sur la
  /// référence numérique.
  static List<String> _parseGenres(List<String> values) {
    String resolve(String ref) => switch (ref) {
      'RX' => 'Remix',
      'CR' => 'Cover',
      _ => switch (int.tryParse(ref)) {
        final n? when n >= 0 && n < id3v1Genres.length => id3v1Genres[n],
        _ => ref,
      },
    };

    final genres = <String>[];
    for (final value in values) {
      var rest = value;
      final refs = <String>[];
      while (rest.startsWith('(') && !rest.startsWith('((')) {
        final close = rest.indexOf(')');
        if (close < 0) break;
        refs.add(rest.substring(1, close));
        rest = rest.substring(close + 1);
      }
      if (rest.startsWith('((')) rest = rest.substring(1);
      rest = rest.trim();
      if (rest.isNotEmpty) {
        genres.add(RegExp(r'^\d+$').hasMatch(rest) ? resolve(rest) : rest);
      } else {
        genres.addAll(refs.map(resolve));
      }
    }
    return genres.toSet().toList();
  }

  /// Frame APIC (v2.3/v2.4) ou PIC (v2.2). Renvoie le type d'image et la
  /// pochette.
  static (int, Artwork)? _parsePicture(Uint8List c, {required bool v22}) {
    if (c.length < 5) return null;
    final encoding = c[0];
    var pos = 1;
    String mime;
    if (v22) {
      final format = ascii.decode(c.sublist(1, 4), allowInvalid: true);
      mime = format.toUpperCase() == 'PNG' ? 'image/png' : 'image/jpeg';
      pos = 4;
    } else {
      final zero = c.indexOf(0, pos);
      if (zero < 0) return null;
      mime = latin1.decode(c.sublist(pos, zero)).trim().toLowerCase();
      pos = zero + 1;
    }
    if (pos >= c.length) return null;
    final type = c[pos++];
    // Description, terminée par un caractère nul sur un ou deux octets.
    if (encoding == 1 || encoding == 2) {
      while (pos + 1 < c.length && (c[pos] != 0 || c[pos + 1] != 0)) {
        pos += 2;
      }
      pos += 2;
    } else {
      final zero = c.indexOf(0, pos);
      if (zero < 0) return null;
      pos = zero + 1;
    }
    if (pos >= c.length) return null;
    if (mime.isEmpty || mime == 'image/jpg') mime = 'image/jpeg';
    if (!mime.contains('/')) mime = 'image/$mime';
    // Copie : la pochette ne retient pas le tampon du tag entier.
    return (type, Artwork(mimeType: mime, bytes: c.sublist(pos)));
  }
}
