import 'package:material_ui/material_ui.dart';

/// Couleurs de l'icône de l'application.
const sonerezhBlue = Color(0xFF08275E);
const sonerezhGold = Color(0xFFF6CD65);

/// Beiges grisés accordés au bleu nuit et au doré des icônes, du plus clair
/// au plus foncé (même teinte que le fond, choisi par l'utilisateur).
const _cream = Color(0xFFCAC3B0);
const _beige = Color(0xFFB1A88B);
const _sand = Color(0xFFA9A081);

/// Surimpression des dessins et sélection.
const _darkSand = Color(0xFFA29774);

/// Aplat des boutons de lecture : beige foncé, plus soutenu que les dessins
/// en surimpression pour rester lisible sur le fond.
const playButtonColor = Color(0xFF857A5A);

/// Contour des boutons de lecture.
const playButtonBorder = Color(0xFF615A42);

/// Icône des boutons de lecture : beige du fond.
const playIconColor = _beige;

/// Thème de l’application : beige. La variante sombre ne sert qu'à la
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
          secondaryContainer: _darkSand,
          onSecondaryContainer: sonerezhBlue,
          surface: _beige,
          onSurface: const Color(0xFF1C2333),
          onSurfaceVariant: const Color(0xFF3A3322),
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: _cream,
          surfaceContainerLow: _beige,
          surfaceContainer: _cream,
          surfaceContainerHigh: _cream,
          surfaceContainerHighest: _sand,
          outline: const Color(0xFF615A42),
          outlineVariant: const Color(0xFF958A64),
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
      color: dark ? Colors.white12 : const Color(0xFF958A64),
      space: 1,
      thickness: 0.5,
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 3,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
      overlayShape: SliderComponentShape.noOverlay,
      activeTrackColor: dark ? Colors.white70 : sonerezhBlue,
      inactiveTrackColor: dark ? Colors.white24 : const Color(0xFF958A64),
      thumbColor: dark ? Colors.white : sonerezhBlue,
    ),
    visualDensity: VisualDensity.compact,
  );
}

/// Couleurs secondaires partagées par les vues.
extension SonerezhColors on ThemeData {
  bool get _dark => brightness == Brightness.dark;

  Color get secondaryText => _dark ? Colors.white54 : const Color(0xFF3A3322);

  /// Fond des en-têtes de colonnes et des barres.
  Color get panel => _dark ? const Color(0xFF2A2A2A) : _sand;

  /// Bandeau du lecteur (mini-lecteur du téléphone, barre de l'ordinateur) :
  /// plus clair que le fond, pour que les boutons de lecture s'en détachent.
  Color get playerBar => _dark ? const Color(0xFF2A2A2A) : _cream;

  /// Dessin en surimpression sur le fond des pages.
  Color get watermark => _dark ? Colors.white10 : _darkSand;

  /// Ligne choisie (colonnes, liste) : la couleur de la surimpression.
  Color get selection =>
      _dark ? sonerezhGold.withValues(alpha: 0.2) : _darkSand;

  /// Filet de séparation discret (celui du thème des séparateurs).
  Color get hairline => dividerTheme.color ?? dividerColor;
}
