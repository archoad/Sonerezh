import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../track_groups.dart';
import '../widgets/artwork_image.dart';
import '../widgets/offline_button.dart';

/// Morceaux de la sélection, groupés par album. Un clic sélectionne, un
/// double-clic lance la lecture de la liste à partir du morceau.
class TrackList extends StatefulWidget {
  const TrackList({super.key});

  @override
  State<TrackList> createState() => _TrackListState();
}

class _TrackListState extends State<TrackList> {
  int? _selectedId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app.browser, app.player]),
      builder: (context, _) {
        final tracks = app.browser.tracks;
        if (tracks.isEmpty) {
          return Center(
            child: Text(
              S.emptySelection,
              style: TextStyle(color: theme.secondaryText),
            ),
          );
        }
        final entries = groupByAlbum(tracks);
        final playingId = app.player.current?.row.id;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, i) {
                  final entry = entries[i];
                  if (entry.isAlbum) {
                    return _AlbumHeader(
                      tracks: tracks,
                      first: entry.index,
                      count: entry.count,
                      artworkRef: artworkRefOf(tracks[entry.artworkIndex].row),
                    );
                  }
                  final item = tracks[entry.index];
                  return _TrackRow(
                    item: item,
                    playing: item.row.id == playingId,
                    selected: item.row.id == _selectedId,
                    onTap: () => setState(() => _selectedId = item.row.id),
                    onDoubleTap: () {
                      setState(() => _selectedId = item.row.id);
                      app.player.playQueue(tracks, entry.index);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

const _titleFlex = 5;
const _composerFlex = 3;
const _leading = 44.0;
const _durationWidth = 64.0;

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.secondaryText,
      fontWeight: FontWeight.w600,
    );
    return Container(
      height: 24,
      color: theme.panel,
      padding: const EdgeInsets.only(left: _leading, right: 12),
      child: Row(
        children: [
          Expanded(
            flex: _titleFlex,
            child: Text('Titre', style: style),
          ),
          Expanded(
            flex: _composerFlex,
            child: Text('Compositeur', style: style),
          ),
          SizedBox(
            width: _durationWidth,
            child: Text('Durée', style: style, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}

class _AlbumHeader extends StatelessWidget {
  const _AlbumHeader({
    required this.tracks,
    required this.first,
    required this.count,
    required this.artworkRef,
  });

  final List<TrackItem> tracks;
  final int first;
  final int count;
  final String? artworkRef;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = tracks[first].row;
    final artist = row.compilation
        ? S.compilations
        : (row.browseArtist.isEmpty ? S.unknownArtist : row.browseArtist);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
      child: Row(
        children: [
          ArtworkImage(artworkRef: artworkRef, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.album(row.album),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  artist,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  S.albumSummary(count, totalDurationMs(tracks, first, count)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          OfflineButton(
            tracks: tracks.sublist(first, first + count),
            compact: true,
          ),
        ],
      ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.item,
    required this.playing,
    required this.selected,
    required this.onTap,
    required this.onDoubleTap,
  });

  final TrackItem item;
  final bool playing;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: playing ? theme.colorScheme.primary : null,
      fontWeight: playing ? FontWeight.w600 : null,
    );
    return Material(
      color: selected ? theme.selection : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        child: SizedBox(
          height: 26,
          child: Row(
            children: [
              SizedBox(
                width: _leading,
                child: playing
                    ? Icon(
                        Icons.volume_up,
                        size: 14,
                        color: theme.colorScheme.primary,
                      )
                    : null,
              ),
              Expanded(
                flex: _titleFlex,
                child: Text(
                  item.row.title ?? S.untitled,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: _composerFlex,
                child: Text(
                  S.composer(item.composers),
                  style: style?.copyWith(
                    color: playing ? null : theme.secondaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: _durationWidth,
                child: Text(
                  S.trackDuration(item.row.durationMs),
                  textAlign: TextAlign.right,
                  style: style?.copyWith(
                    color: playing ? null : theme.secondaryText,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
