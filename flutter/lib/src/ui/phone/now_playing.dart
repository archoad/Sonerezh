import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/page_backdrop.dart';
import '../widgets/play_button.dart';
import '../widgets/progress_bar.dart';
import '../widgets/queue_sheet.dart';

/// Mini-lecteur en bas de l'écran ; un toucher ouvre le lecteur plein écran.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: app.player,
      builder: (context, _) {
        final current = app.player.current;
        if (current == null) {
          final error = app.player.error;
          if (error == null) return const SizedBox.shrink();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          );
        }
        final row = current.row;
        return Material(
          color: theme.playerBar,
          child: InkWell(
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              clipBehavior: Clip.antiAlias,
              builder: (_) => const FractionallySizedBox(
                heightFactor: 0.94,
                child: PageBackdrop(child: NowPlayingSheet()),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: theme.hairline)),
                ),
                child: Row(
                  children: [
                    ArtworkImage(artworkRef: artworkRefOf(row), size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.title ?? S.untitled,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            S.composer(current.composers),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PlayPauseButton(size: 42),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.skip_next),
                      onPressed: app.player.hasNext ? app.player.next : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Lecteur plein écran : pochette, titre, compositeur, album, progression,
/// commandes.
class NowPlayingSheet extends StatelessWidget {
  const NowPlayingSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: app.player,
      builder: (context, _) {
        final current = app.player.current;
        if (current == null) return const SizedBox(height: 200);
        final row = current.row;
        final size = (MediaQuery.sizeOf(context).width - 48).clamp(
          200.0,
          380.0,
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          child: Column(
            children: [
              ArtworkImage(artworkRef: artworkRefOf(row), size: size),
              const SizedBox(height: 24),
              Text(
                row.title ?? S.untitled,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.composer(current.composers),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                S.album(row.album),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.secondaryText,
                ),
              ),
              const SizedBox(height: 24),
              const ProgressBar(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    iconSize: 40,
                    icon: const Icon(Icons.skip_previous),
                    onPressed: app.player.previous,
                  ),
                  const SizedBox(width: 16),
                  const PlayPauseButton(size: 72),
                  const SizedBox(width: 16),
                  IconButton(
                    iconSize: 40,
                    icon: const Icon(Icons.skip_next),
                    onPressed: app.player.hasNext ? app.player.next : null,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => showQueue(context),
                icon: const Icon(Icons.queue_music),
                label: const Text(S.queue),
              ),
              if (app.player.error != null)
                Text(
                  app.player.error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
        );
      },
    );
  }
}
