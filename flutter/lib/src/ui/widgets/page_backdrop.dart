import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../theme.dart';
import 'genre_icon.dart';
import 'sonerezh_logo.dart';

/// Dessin de la page d'une sélection : interprète, compositeur ou genre
/// choisi en dernier ; `null` (toute la bibliothèque) vaut le symbole de
/// Sonerezh.
GenreIcon? emblemOf(BrowseFilter filter) => switch (filter) {
  BrowseFilter(albumKey: _?) ||
  BrowseFilter(artist: CompilationsArtist()) => const GenreIcon.compilations(),
  BrowseFilter(artist: _?) => const GenreIcon.performer(),
  BrowseFilter(composer: _?) => const GenreIcon.composer(),
  BrowseFilter(:final genre?) => GenreIcon(genre: genre),
  _ => null,
};

/// Grand dessin en surimpression derrière [child], un ton plus foncé que le
/// fond ; il ne défile pas avec la page.
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({super.key, this.emblem, required this.child});

  /// Dessin de la page ; `null` pour le symbole de Sonerezh.
  final GenreIcon? emblem;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).watermark;
    final emblem = this.emblem;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipRect(
                child: Align(
                  alignment: const Alignment(0, 0.25),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SizedBox.square(
                      dimension: constraints.biggest.shortestSide * 0.94,
                      child: emblem == null
                          // Le symbole n'occupe que 62 % de son image.
                          ? Transform.scale(
                              scale: 1.45,
                              child: Image.asset(
                                SonerezhLogo.symbolAsset,
                                color: color,
                                filterQuality: FilterQuality.medium,
                              ),
                            )
                          : emblem.drawing(color),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
