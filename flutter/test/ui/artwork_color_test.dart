import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sonerezh/src/ui/artwork_color.dart';

Uint8List _pixels(List<(int, int, int, int)> runs) => Uint8List.fromList([
  for (final (r, g, b, n) in runs)
    for (var i = 0; i < n; i++) ...[r, g, b, 255],
]);

void main() {
  test('la couleur saturée l’emporte sur un grand fond presque blanc', () {
    // Comme une guitare brune sur un drap beige clair.
    final color = dominantColorOf(
      _pixels([(240, 236, 228, 600), (150, 90, 40, 300), (128, 128, 128, 50)]),
    )!;
    expect((color.r * 255).round(), 150);
    expect((color.g * 255).round(), 90);
    expect((color.b * 255).round(), 40);
  });

  test('image toute blanche : le blanc, faute d’autre chose', () {
    final color = dominantColorOf(_pixels([(250, 250, 250, 100)]))!;
    expect((color.r * 255).round(), 250);
  });

  test('pixels transparents ignorés ; rien d’opaque : null', () {
    expect(dominantColorOf(Uint8List(400)), isNull);
  });

  test('fond assombri, même teinte, lisible en blanc', () {
    final background = backgroundFrom(const Color(0xFFE09040));
    final hsl = HSLColor.fromColor(background);
    expect(
      hsl.hue,
      closeTo(HSLColor.fromColor(const Color(0xFFE09040)).hue, 1),
    );
    expect(hsl.lightness, lessThanOrEqualTo(0.22));
    expect(hsl.saturation, lessThanOrEqualTo(0.45));
  });
}
