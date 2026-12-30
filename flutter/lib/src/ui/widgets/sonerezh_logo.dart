import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Icône de l'application (clé de sol et triskell sur fond bleu nuit), aux
/// coins arrondis comme sur l'écran d'accueil du téléphone.
class SonerezhLogo extends StatelessWidget {
  const SonerezhLogo({
    super.key,
    this.size = 96,
    this.maxRadius = double.infinity,
  });

  static const asset = 'assets/icon/sonerezh.png';

  /// Symbole seul, sur fond transparent.
  static const symbolAsset = 'assets/icon/sonerezh_foreground.png';

  final double size;

  /// Limite de l'arrondi, pour s'accorder aux cartes voisines.
  final double maxRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(math.min(size * 0.225, maxRadius)),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Sonerezh',
      ),
    );
  }
}
