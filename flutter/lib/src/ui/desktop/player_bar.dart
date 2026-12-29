import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/progress_bar.dart';

/// Barre de lecture : morceau en cours, commandes, progression.
class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final player = app.player;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final current = player.current;
        final row = current?.row;
        return Container(
          height: 76,
          color: theme.panel,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              ArtworkImage(
                path: row != null && row.hasArtwork
                    ? app.library.pathOf(row)
                    : null,
                size: 52,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row == null
                          ? S.nothingPlaying
                          : (row.title ?? S.untitled),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (current != null)
                      Text(
                        '${S.composer(current.composers)} — '
                        '${S.album(row!.album)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (player.error != null)
                      Text(
                        player.error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.skip_previous),
                          onPressed: current == null ? null : player.previous,
                        ),
                        IconButton(
                          iconSize: 34,
                          icon: Icon(
                            player.playing
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_filled,
                          ),
                          onPressed: current == null ? null : player.togglePlay,
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next),
                          onPressed: player.hasNext ? player.next : null,
                        ),
                      ],
                    ),
                    const ProgressBar(),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        );
      },
    );
  }
}
