import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'strings.dart';
import 'theme.dart';
import 'widgets/sonerezh_logo.dart';

/// Écran bleu nuit au symbole de Sonerezh, dans la continuité de l'écran de
/// démarrage du système, le temps que la bibliothèque se mette à jour.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: sonerezhBlue,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Même taille que LaunchImage (iOS).
            Image.asset(
              SonerezhLogo.symbolAsset,
              width: 160,
              height: 160,
              semanticLabel: S.appName,
            ),
            // N'apparaît que si l'attente se prolonge.
            Align(
              alignment: const Alignment(0, 0.4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(seconds: 2),
                curve: const Interval(0.6, 1),
                builder: (_, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: sonerezhGold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
