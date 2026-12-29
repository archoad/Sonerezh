import 'package:material_ui/material_ui.dart';

/// Icône de l'application (clé de sol et triskell sur fond bleu nuit), aux
/// coins arrondis comme sur l'écran d'accueil du téléphone.
class SonerezhLogo extends StatelessWidget {
  const SonerezhLogo({super.key, this.size = 96});

  static const asset = 'assets/icon/sonerezh.png';

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.225),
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
