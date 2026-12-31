import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/play_button.dart';
import '../widgets/progress_bar.dart';
import '../widgets/queue_sheet.dart';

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
          color: theme.playerBar,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              ArtworkImage(
                artworkRef: row == null ? null : artworkRefOf(row),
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
                        const SizedBox(width: 6),
                        const PlayPauseButton(size: 38),
                        const SizedBox(width: 6),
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
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: S.queue,
                    icon: const Icon(Icons.queue_music),
                    onPressed: current == null
                        ? null
                        : () => showQueue(context),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
