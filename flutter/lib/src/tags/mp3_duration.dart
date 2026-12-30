import 'dart:typed_data';

/// Durée d'un flux MP3, en millisecondes, à partir du début des données audio
/// ([head], quelques kilo-octets suffisent) et de leur taille totale
/// ([audioBytes], tags exclus).
///
/// Ordre de préférence : en-tête Xing/Info (LAME, VBR et CBR), en-tête VBRI
/// (Fraunhofer), sinon débit constant du premier frame. Renvoie `null` si aucun
/// frame MPEG valide n'est trouvé.
int? mp3DurationMs(Uint8List head, int audioBytes) =>
    mp3AudioInfo(head, audioBytes)?.durationMs;

/// Durée (voir [mp3DurationMs]) et débit en kbit/s : débit moyen d'un flux
/// à débit variable (en-tête Xing/VBRI), sinon celui du premier frame.
({int durationMs, int bitrateKbps})? mp3AudioInfo(
  Uint8List head,
  int audioBytes,
) {
  final frame = _findFrame(head);
  if (frame == null) return null;
  final (offset, h) = frame;
  final bytes = audioBytes - offset;

  final frames = _xingFrames(head, offset, h) ?? _vbriFrames(head, offset);
  if (frames != null && frames > 0) {
    final ms = (frames * h.samplesPerFrame * 1000 / h.sampleRate).round();
    // kbit/s = bits par milliseconde.
    final average = bytes > 0 && ms > 0 ? (bytes * 8 / ms).round() : 0;
    return (durationMs: ms, bitrateKbps: average > 0 ? average : h.bitrateKbps);
  }
  if (bytes <= 0) return null;
  return (
    durationMs: (bytes * 8 / h.bitrateKbps).round(),
    bitrateKbps: h.bitrateKbps,
  );
}

class _Header {
  const _Header({
    required this.mpeg1,
    required this.layer,
    required this.bitrateKbps,
    required this.sampleRate,
    required this.padding,
    required this.mono,
  });

  final bool mpeg1;
  final int layer;
  final int bitrateKbps;
  final int sampleRate;
  final bool padding;
  final bool mono;

  int get samplesPerFrame => switch (layer) {
    1 => 384,
    2 => 1152,
    _ => mpeg1 ? 1152 : 576,
  };

  int get frameLength {
    final pad = padding ? 1 : 0;
    if (layer == 1) return (12 * bitrateKbps * 1000 ~/ sampleRate + pad) * 4;
    final factor = layer == 3 && !mpeg1 ? 72 : 144;
    return factor * bitrateKbps * 1000 ~/ sampleRate + pad;
  }
}

const _bitrates = {
  'v1l1': [
    0,
    32,
    64,
    96,
    128,
    160,
    192,
    224,
    256,
    288,
    320,
    352,
    384,
    416,
    448,
  ],
  'v1l2': [0, 32, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 384],
  'v1l3': [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
  'v2l1': [0, 32, 48, 56, 64, 80, 96, 112, 128, 144, 160, 176, 192, 224, 256],
  'v2l23': [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
};

_Header? _parseHeader(Uint8List b, int i) {
  if (i + 4 > b.length) return null;
  if (b[i] != 0xFF || b[i + 1] & 0xE0 != 0xE0) return null;
  final version = (b[i + 1] >> 3) & 3; // 0 : 2.5, 2 : 2, 3 : 1.
  final layerBits = (b[i + 1] >> 1) & 3;
  final bitrateIndex = b[i + 2] >> 4;
  final rateIndex = (b[i + 2] >> 2) & 3;
  if (version == 1 || layerBits == 0 || rateIndex == 3) return null;
  if (bitrateIndex == 0 || bitrateIndex == 15) return null;
  final layer = 4 - layerBits;
  final mpeg1 = version == 3;
  final table = mpeg1
      ? _bitrates['v1l$layer']!
      : (layer == 1 ? _bitrates['v2l1']! : _bitrates['v2l23']!);
  final rates = switch (version) {
    3 => const [44100, 48000, 32000],
    2 => const [22050, 24000, 16000],
    _ => const [11025, 12000, 8000],
  };
  return _Header(
    mpeg1: mpeg1,
    layer: layer,
    bitrateKbps: table[bitrateIndex],
    sampleRate: rates[rateIndex],
    padding: (b[i + 2] >> 1) & 1 == 1,
    mono: b[i + 3] >> 6 == 3,
  );
}

/// Premier frame valide ; si le frame suivant est dans [b], il doit lui aussi
/// commencer par une synchronisation (écarte les faux 0xFF de remplissage).
(int, _Header)? _findFrame(Uint8List b) {
  for (var i = 0; i + 4 <= b.length; i++) {
    final h = _parseHeader(b, i);
    if (h == null) continue;
    final next = i + h.frameLength;
    if (next + 4 <= b.length && _parseHeader(b, next) == null) continue;
    return (i, h);
  }
  return null;
}

int _uint32(Uint8List b, int i) =>
    (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];

int? _xingFrames(Uint8List b, int frame, _Header h) {
  final side = h.mpeg1 ? (h.mono ? 17 : 32) : (h.mono ? 9 : 17);
  final i = frame + 4 + side;
  if (i + 12 > b.length) return null;
  final tag = String.fromCharCodes(b.sublist(i, i + 4));
  if (tag != 'Xing' && tag != 'Info') return null;
  final flags = _uint32(b, i + 4);
  return flags & 1 == 0 ? null : _uint32(b, i + 8);
}

int? _vbriFrames(Uint8List b, int frame) {
  final i = frame + 4 + 32;
  if (i + 18 > b.length) return null;
  if (String.fromCharCodes(b.sublist(i, i + 4)) != 'VBRI') return null;
  return _uint32(b, i + 14);
}
