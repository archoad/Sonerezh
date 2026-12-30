import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Couleur dominante d'une pochette, assombrie pour servir de fond à un
/// texte clair ; `null` si l'image ne se décode pas.
Future<Color?> artworkBackgroundColor(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 40);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    frame.image.dispose();
    codec.dispose();
    if (data == null) return null;
    final dominant = dominantColorOf(data.buffer.asUint8List());
    return dominant == null ? null : backgroundFrom(dominant);
  } catch (_) {
    return null;
  }
}

/// Couleur dominante de pixels RGBA : moyenne de la case de couleur
/// (8 niveaux par composante) la plus représentée, les couleurs saturées
/// pesant plus que les gris, le quasi-blanc et le quasi-noir étant écartés
/// tant qu'il reste autre chose.
Color? dominantColorOf(Uint8List rgba) {
  final weight = List<double>.filled(512, 0);
  final sums = List<int>.filled(512 * 3, 0);
  final counts = List<int>.filled(512, 0);
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
    final max = r > g ? (r > b ? r : b) : (g > b ? g : b);
    final min = r < g ? (r < b ? r : b) : (g < b ? g : b);
    final saturation = max == 0 ? 0.0 : (max - min) / max;
    final extreme = max < 24 || min > 232;
    final bucket = (r >> 5) << 6 | (g >> 5) << 3 | b >> 5;
    weight[bucket] += extreme ? 0.05 : 0.3 + saturation;
    counts[bucket]++;
    sums[bucket * 3] += r;
    sums[bucket * 3 + 1] += g;
    sums[bucket * 3 + 2] += b;
  }
  var best = -1;
  for (var k = 0; k < 512; k++) {
    if (counts[k] > 0 && (best < 0 || weight[k] > weight[best])) best = k;
  }
  if (best < 0) return null;
  final n = counts[best];
  return Color.fromARGB(
    255,
    sums[best * 3] ~/ n,
    sums[best * 3 + 1] ~/ n,
    sums[best * 3 + 2] ~/ n,
  );
}

/// Teinte de [color] ramenée à un fond sombre et peu saturé, sur lequel le
/// texte blanc reste lisible.
Color backgroundFrom(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withSaturation(hsl.saturation.clamp(0, 0.45))
      .withLightness(hsl.lightness.clamp(0.14, 0.22))
      .toColor();
}
