import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../theme.dart';

/// Pochette lue dans les tags du fichier [path] ; icône neutre à défaut.
class ArtworkImage extends StatelessWidget {
  const ArtworkImage({super.key, required this.path, required this.size});

  final String? path;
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
    final path = this.path;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size > 40 ? 6 : 4),
      child: path == null
          ? placeholder
          : FutureBuilder<Uint8List?>(
              future: AppScope.of(context).artwork.load(path),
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
