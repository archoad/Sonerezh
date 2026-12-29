import 'dart:convert';
import 'dart:typed_data';

/// Construit des tags ID3v2 synthétiques pour les tests.
class Id3TagBuilder {
  Id3TagBuilder({
    this.version = 3,
    this.unsync = false,
    this.extendedHeader = false,
    this.plainV24Sizes = false,
  });

  /// Version majeure : 2, 3 ou 4.
  final int version;

  /// Désynchronisation : sur tout le tag (v2.2/v2.3) ou par frame (v2.4).
  final bool unsync;
  final bool extendedHeader;

  /// Tailles de frame v2.4 en entier ordinaire, comme d'anciens iTunes.
  final bool plainV24Sizes;

  final _frames = <(String, Uint8List, int)>[];

  /// Frame texte. Encodages : 0 Latin-1, 1 UTF-16 avec BOM, 2 UTF-16BE,
  /// 3 UTF-8.
  void text(String id, Object value, {int encoding = 3, int formatFlags = 0}) {
    final values = value is List<String> ? value : [value as String];
    final out = BytesBuilder()..addByte(encoding);
    for (var i = 0; i < values.length; i++) {
      if (i > 0) out.add(_terminator(encoding));
      out.add(encodeText(values[i], encoding));
    }
    raw(id, out.takeBytes(), formatFlags: formatFlags);
  }

  /// Frame APIC (ou PIC en v2.2).
  void picture(
    Uint8List data, {
    String mime = 'image/jpeg',
    int type = 3,
    String description = '',
    int encoding = 0,
  }) {
    final out = BytesBuilder()..addByte(encoding);
    if (version == 2) {
      out.add(ascii.encode(mime == 'image/png' ? 'PNG' : 'JPG'));
    } else {
      out
        ..add(latin1.encode(mime))
        ..addByte(0);
    }
    out
      ..addByte(type)
      ..add(encodeText(description, encoding))
      ..add(_terminator(encoding))
      ..add(data);
    raw(version == 2 ? 'PIC' : 'APIC', out.takeBytes());
  }

  void raw(String id, List<int> content, {int formatFlags = 0}) {
    _frames.add((id, Uint8List.fromList(content), formatFlags));
  }

  Uint8List build({int padding = 16}) {
    final body = BytesBuilder();
    if (extendedHeader) {
      if (version == 3) {
        body.add([0, 0, 0, 6, 0, 0, 0, 0, 0, 0]); // Taille 6, sans CRC.
      } else {
        body.add([..._synchsafe(6), 1, 0]); // Taille totale 6.
      }
    }
    for (final (id, content, flags) in _frames) {
      var data = content;
      var format = flags;
      if (version == 4 && unsync) {
        data = unsynchronise(content);
        format |= 0x02;
      }
      body.add(ascii.encode(id));
      if (version == 2) {
        body.add([
          data.length >> 16,
          data.length >> 8 & 0xFF,
          data.length & 0xFF,
        ]);
      } else {
        body.add(
          version == 4 && !plainV24Sizes
              ? _synchsafe(data.length)
              : _uint32(data.length),
        );
        body.add([0, format]);
      }
      body.add(data);
    }
    body.add(Uint8List(padding));
    var tag = body.takeBytes();
    if (version < 4 && unsync) tag = unsynchronise(tag);

    var flags = 0;
    if (unsync) flags |= 0x80;
    if (extendedHeader) flags |= 0x40;
    return Uint8List.fromList([
      ...ascii.encode('ID3'),
      version,
      0,
      flags,
      ..._synchsafe(tag.length),
      ...tag,
    ]);
  }

  static Uint8List encodeText(String s, int encoding) => switch (encoding) {
    0 => latin1.encode(s),
    1 => Uint8List.fromList([
      0xFF,
      0xFE,
      for (final u in s.codeUnits) ...[u & 0xFF, u >> 8],
    ]),
    2 => Uint8List.fromList([
      for (final u in s.codeUnits) ...[u >> 8, u & 0xFF],
    ]),
    _ => utf8.encode(s),
  };

  /// Insère un 0x00 après chaque 0xFF.
  static Uint8List unsynchronise(Uint8List bytes) => Uint8List.fromList([
    for (final b in bytes) ...(b == 0xFF ? [0xFF, 0x00] : [b]),
  ]);

  static List<int> _terminator(int encoding) =>
      encoding == 1 || encoding == 2 ? [0, 0] : [0];

  static List<int> _synchsafe(int n) => [
    n >> 21 & 0x7F,
    n >> 14 & 0x7F,
    n >> 7 & 0x7F,
    n & 0x7F,
  ];

  static List<int> _uint32(int n) => [
    n >> 24 & 0xFF,
    n >> 16 & 0xFF,
    n >> 8 & 0xFF,
    n & 0xFF,
  ];
}

/// Tag ID3v1.1 de 128 octets.
Uint8List id3v1Tag({
  String title = '',
  String artist = '',
  String album = '',
  int? track,
  int genre = 255,
}) {
  final tag = Uint8List(128);
  void put(int offset, String s, int length) {
    final bytes = latin1.encode(s);
    tag.setRange(offset, offset + bytes.length.clamp(0, length), bytes);
  }

  put(0, 'TAG', 3);
  put(3, title, 30);
  put(33, artist, 30);
  put(63, album, 30);
  if (track != null) tag[126] = track;
  tag[127] = genre;
  return tag;
}
