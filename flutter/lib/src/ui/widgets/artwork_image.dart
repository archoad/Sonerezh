import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../theme.dart';

/// Pochette désignée par [artworkRef] (voir `artworkRefOf`) ; icône neutre
/// à défaut.
class ArtworkImage extends StatelessWidget {
  const ArtworkImage({
    super.key,
    required this.artworkRef,
    required double size,
    double? radius,
  }) : width = size,
       height = size,
       radius = radius ?? (size > 40 ? 6 : 4);

  /// Pochette recadrée sur [width] × [height], sans coins arrondis (en-tête
  /// d'album pleine largeur).
  const ArtworkImage.cover({
    super.key,
    required this.artworkRef,
    required this.width,
    required this.height,
  }) : radius = 0;

  final String? artworkRef;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = Container(
      width: width,
      height: height,
      color: theme.panel,
      child: Icon(
        Icons.music_note,
        size: (width < height ? width : height) * 0.45,
        color: theme.secondaryText,
      ),
    );
    final ref = artworkRef;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ref == null
          ? placeholder
          : FutureBuilder<Uint8List?>(
              future: AppScope.of(context).artwork.load(ref),
              builder: (context, snapshot) {
                final bytes = snapshot.data;
                if (bytes == null) return placeholder;
                return Image.memory(
                  bytes,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  cacheWidth: (width * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  errorBuilder: (_, _, _) => placeholder,
                );
              },
            ),
    );
  }
}
