import 'dart:typed_data';

/// Frame MPEG-1 Layer III, 128 kbit/s, 44,1 kHz, stéréo : 417 octets,
/// 1 152 échantillons (≈ 26,12 ms).
const _mpeg1Header = [0xFF, 0xFB, 0x90, 0x00];
const _mpeg1Length = 417;

Uint8List _frame(List<int> header, int length, [List<int>? payloadAt36]) {
  final f = Uint8List(length)..setAll(0, header);
  if (payloadAt36 != null) f.setAll(36, payloadAt36);
  return f;
}

/// Flux à débit constant d'environ [seconds] secondes.
Uint8List cbrFrames({required num seconds}) {
  final count = (seconds * 44100 / 1152).ceil();
  final out = BytesBuilder();
  for (var i = 0; i < count; i++) {
    out.add(_frame(_mpeg1Header, _mpeg1Length));
  }
  return out.takeBytes();
}

List<int> _u32(int n) => [
  n >> 24 & 0xFF,
  n >> 16 & 0xFF,
  n >> 8 & 0xFF,
  n & 0xFF,
];

/// Premier frame portant un en-tête Xing (ou Info) annonçant [frames] frames,
/// suivi d'un frame ordinaire.
Uint8List xingStream({required int frames, String tag = 'Xing'}) {
  final xing = [...tag.codeUnits, ..._u32(1), ..._u32(frames)];
  return Uint8List.fromList([
    ..._frame(_mpeg1Header, _mpeg1Length, xing),
    ..._frame(_mpeg1Header, _mpeg1Length),
  ]);
}

/// Premier frame portant un en-tête VBRI annonçant [frames] frames.
Uint8List vbriStream({required int frames}) {
  final vbri = [
    ...'VBRI'.codeUnits,
    0, 1, // Version.
    0, 0, // Délai.
    0, 50, // Qualité.
    ..._u32(1000000), // Octets.
    ..._u32(frames),
  ];
  return Uint8List.fromList([
    ..._frame(_mpeg1Header, _mpeg1Length, vbri),
    ..._frame(_mpeg1Header, _mpeg1Length),
  ]);
}

/// MPEG-2 Layer III, 64 kbit/s, 22,05 kHz, stéréo : 208 octets, 576
/// échantillons.
Uint8List mpeg2Frames({required int count}) {
  final out = BytesBuilder();
  for (var i = 0; i < count; i++) {
    out.add(_frame([0xFF, 0xF3, 0x80, 0x00], 208));
  }
  return out.takeBytes();
}
