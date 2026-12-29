import 'package:material_ui/material_ui.dart';

/// Accent rouge discret, dans l'esprit de l'application Musique.
const _accent = Color(0xFFE5304A);

ThemeData sonerezhTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(seedColor: _accent, brightness: brightness).copyWith(
        primary: _accent,
        surface: dark ? const Color(0xFF1E1E1E) : Colors.white,
      );
  return ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: scheme.surface,
    dividerTheme: DividerThemeData(
      color: dark ? Colors.white12 : Colors.black12,
      space: 1,
      thickness: 0.5,
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 3,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
      overlayShape: SliderComponentShape.noOverlay,
      activeTrackColor: dark ? Colors.white70 : Colors.black54,
      inactiveTrackColor: dark ? Colors.white24 : Colors.black12,
      thumbColor: dark ? Colors.white : Colors.black87,
    ),
    visualDensity: VisualDensity.compact,
  );
}

/// Couleurs secondaires partagées par les vues.
extension SonerezhColors on ThemeData {
  Color get secondaryText =>
      brightness == Brightness.dark ? Colors.white54 : Colors.black54;

  /// Fond des en-têtes de colonnes et des barres.
  Color get panel => brightness == Brightness.dark
      ? const Color(0xFF2A2A2A)
      : const Color(0xFFF5F5F7);

  Color get selection => colorScheme.primary.withValues(alpha: 0.14);

  /// Filet de séparation discret (celui du thème des séparateurs).
  Color get hairline => dividerTheme.color ?? dividerColor;
}
