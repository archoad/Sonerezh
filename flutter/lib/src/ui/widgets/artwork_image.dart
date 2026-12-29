import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../theme.dart';

/// Pochette désignée par [artworkRef] (voir `artworkRefOf`) ; icône neutre
/// à défaut.
class ArtworkImage extends StatelessWidget {
  const ArtworkImage({super.key, required this.artworkRef, required this.size});

  final String? artworkRef;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = Container(
      width: size,
      height: size,
      color: theme.panel,
      child: Icon(
        Icons.music_note,
        size: size * 0.45,
        color: theme.secondaryText,
      ),
    );
    final ref = artworkRef;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size > 40 ? 6 : 4),
      child: ref == null
          ? placeholder
          : FutureBuilder<Uint8List?>(
              future: AppScope.of(context).artwork.load(ref),
              builder: (context, snapshot) {
                final bytes = snapshot.data;
                if (bytes == null) return placeholder;
                return Image.memory(
                  bytes,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  errorBuilder: (_, _, _) => placeholder,
                );
              },
            ),
    );
  }
}
