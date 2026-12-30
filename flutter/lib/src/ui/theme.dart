import 'package:material_ui/material_ui.dart';

/// Couleurs de l'icône de l'application.
const sonerezhBlue = Color(0xFF08275E);
const sonerezhGold = Color(0xFFF6CD65);

/// Beiges accordés au bleu nuit et au doré des icônes, du plus clair au plus
/// foncé.
const _cream = Color(0xFFFAF4E8);
const _beige = Color(0xFFF4EBDA);
const _sand = Color(0xFFEBDFC8);
const _darkSand = Color(0xFFE6D8BD);

/// Dégradé des boutons de lecture, sous une icône bleu nuit.
const playGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF3E5C6), Color(0xFFCDB484)],
);

/// Thème de l'application : beige clair. La variante sombre ne sert qu'à la
/// page d'album du téléphone, sur la couleur de la pochette.
ThemeData sonerezhTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: sonerezhBlue,
    brightness: brightness,
  );
  final scheme = dark
      ? base.copyWith(
          primary: sonerezhGold,
          onPrimary: sonerezhBlue,
          surface: const Color(0xFF1E1E1E),
        )
      : base.copyWith(
          primary: sonerezhBlue,
          onPrimary: _cream,
          secondaryContainer: const Color(0xFFE3D2AE),
          onSecondaryContainer: sonerezhBlue,
          surface: _beige,
          onSurface: const Color(0xFF1C2333),
          onSurfaceVariant: const Color(0xFF5E5442),
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: _cream,
          surfaceContainerLow: _beige,
          surfaceContainer: _cream,
          surfaceContainerHigh: _cream,
          surfaceContainerHighest: _sand,
          outline: const Color(0xFF9A8A6B),
          outlineVariant: const Color(0xFFD5C5A5),
        );
  return ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: scheme.surface,
    // Sans la teinte que Material ajoute au défilement.
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      scrolledUnderElevation: 0,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: dark ? const Color(0xFF2A2A2A) : _cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: dark ? Colors.white12 : const Color(0xFFD9CAAC),
      space: 1,
      thickness: 0.5,
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 3,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
      overlayShape: SliderComponentShape.noOverlay,
      activeTrackColor: dark ? Colors.white70 : sonerezhBlue,
      inactiveTrackColor: dark ? Colors.white24 : const Color(0xFFD5C5A5),
      thumbColor: dark ? Colors.white : sonerezhBlue,
    ),
    visualDensity: VisualDensity.compact,
  );
}

/// Couleurs secondaires partagées par les vues.
extension SonerezhColors on ThemeData {
  bool get _dark => brightness == Brightness.dark;

  Color get secondaryText => _dark ? Colors.white54 : const Color(0xFF6B604C);

  /// Fond des en-têtes de colonnes et des barres.
  Color get panel => _dark ? const Color(0xFF2A2A2A) : _sand;

  /// Dessin en surimpression sur le fond des pages.
  Color get watermark => _dark ? Colors.white10 : _darkSand;

  Color get selection => sonerezhGold.withValues(alpha: _dark ? 0.2 : 0.45);

  /// Filet de séparation discret (celui du thème des séparateurs).
  Color get hairline => dividerTheme.color ?? dividerColor;
}
