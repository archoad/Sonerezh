import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../track_groups.dart';
import 'artwork_image.dart';
import 'page_backdrop.dart';

/// Ouvre la liste de lecture en cours.
Future<void> showQueue(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  clipBehavior: Clip.antiAlias,
  builder: (_) =>
      const FractionallySizedBox(heightFactor: 0.92, child: QueueSheet()),
);

/// Liste de lecture en cours, ouverte sur le morceau joué ; toucher un
/// morceau y passe.
class QueueSheet extends StatefulWidget {
  const QueueSheet({super.key});

  @override
  State<QueueSheet> createState() => _QueueSheetState();
}

class _QueueSheetState extends State<QueueSheet> {
  static const _rowHeight = 64.0;

  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = AppScope.of(context).player;
    final theme = Theme.of(context);
    return PageBackdrop(
      child: ListenableBuilder(
        listenable: player,
        builder: (context, _) {
          final queue = player.queue;
          final current = player.currentIndex;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.queue,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            S.albumSummary(
                              queue.length,
                              totalDurationMs(queue, 0, queue.length),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: S.close,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => ListView.builder(
                    controller: _scroll ??= ScrollController(
                      // Un morceau déjà joué reste visible au-dessus.
                      initialScrollOffset: (((current ?? 0) - 1) * _rowHeight)
                          .clamp(
                            0,
                            math.max(
                              0,
                              queue.length * _rowHeight - constraints.maxHeight,
                            ),
                          )
                          .toDouble(),
                    ),
                    padding: EdgeInsets.zero,
                    itemExtent: _rowHeight,
                    itemCount: queue.length,
                    itemBuilder: (_, i) => _QueueRow(
                      item: queue[i],
                      playing: i == current,
                      onTap: () => player.jumpTo(i),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.item,
    required this.playing,
    required this.onTap,
  });

  final TrackItem item;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = item.row;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.secondaryText,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Material(
      color: playing ? theme.selection : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ArtworkImage(artworkRef: artworkRefOf(row), size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.title ?? S.untitled,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: playing ? FontWeight.w700 : FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${S.composer(item.composers)} · ${S.album(row.album)}',
                      style: small,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (playing)
                Icon(
                  Icons.volume_up,
                  size: 18,
                  color: theme.colorScheme.primary,
                )
              else
                Text(S.trackDuration(row.durationMs), style: small),
            ],
          ),
        ),
      ),
    );
  }
}
