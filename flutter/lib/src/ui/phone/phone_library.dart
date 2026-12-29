import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../track_groups.dart';
import '../widgets/artwork_image.dart';
import '../widgets/offline_button.dart';
import 'now_playing.dart';

/// Disposition téléphone : navigation par listes successives, comme
/// l'application Musique, et mini-lecteur toujours visible.
class PhoneLibrary extends StatefulWidget {
  const PhoneLibrary({super.key, this.actions = const []});

  /// Actions de la première page (analyse, choix du dossier).
  final List<Widget> actions;

  @override
  State<PhoneLibrary> createState() => _PhoneLibraryState();
}

class _PhoneLibraryState extends State<PhoneLibrary> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          // Le bouton retour d'Android remonte d'abord dans les listes.
          child: NavigatorPopHandler(
            onPopWithResult: (_) => _navigator.currentState?.maybePop(),
            child: Navigator(
              key: _navigator,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => _GenresPage(actions: widget.actions),
              ),
            ),
          ),
        ),
        const MiniPlayer(),
      ],
    );
  }
}

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Page de liste à grand titre.
class _ListPage extends StatelessWidget {
  const _ListPage({
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.actions = const [],
    this.header,
  });

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final List<Widget> actions;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(title: Text(title), actions: actions),
          if (header != null) SliverToBoxAdapter(child: header),
          SliverList.builder(itemCount: itemCount, itemBuilder: itemBuilder),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.trailing,
    this.chevron = true,
    this.emphasis = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool chevron;
  final bool emphasis;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.hairline)),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: emphasis ? theme.colorScheme.primary : null,
                      fontWeight: emphasis ? FontWeight.w600 : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.secondaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            ?trailing,
            if (chevron)
              Icon(Icons.chevron_right, color: theme.secondaryText, size: 20),
          ],
        ),
      ),
    );
  }
}

class _GenresPage extends StatelessWidget {
  const _GenresPage({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    return ListenableBuilder(
      listenable: browser,
      builder: (context, _) {
        final genres = browser.genres;
        return _ListPage(
          title: S.genres,
          actions: actions,
          itemCount: genres.length + 1,
          itemBuilder: (context, i) {
            final genre = i == 0 ? null : genres[i - 1];
            final title = genre == null ? S.allGenresTitle : S.genre(genre);
            return _Row(
              title: title,
              emphasis: genre == null,
              onTap: () {
                browser.selectGenre(genre);
                _push(context, _ComposersPage(title: title));
              },
            );
          },
        );
      },
    );
  }
}

class _ComposersPage extends StatelessWidget {
  const _ComposersPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    return ListenableBuilder(
      listenable: browser,
      builder: (context, _) {
        final composers = browser.composers;
        return _ListPage(
          title: title,
          itemCount: composers.length + 1,
          itemBuilder: (context, i) {
            final composer = i == 0 ? null : composers[i - 1].name;
            final label = composer == null
                ? S.allComposersTitle
                : S.composer(composer);
            return _Row(
              title: label,
              emphasis: composer == null,
              onTap: () {
                browser.selectComposer(composer);
                _push(context, _ArtistsPage(title: label));
              },
            );
          },
        );
      },
    );
  }
}

class _ArtistsPage extends StatelessWidget {
  const _ArtistsPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    return ListenableBuilder(
      listenable: browser,
      builder: (context, _) {
        final artists = browser.artists;
        return _ListPage(
          title: title,
          itemCount: artists.length + 1,
          itemBuilder: (context, i) {
            final artist = i == 0 ? null : artists[i - 1];
            final label = artist == null ? S.allArtistsTitle : S.artist(artist);
            return _Row(
              title: label,
              emphasis: artist == null,
              onTap: () {
                browser.selectArtist(artist);
                _push(context, _AlbumsPage(title: label));
              },
            );
          },
        );
      },
    );
  }
}

class _AlbumsPage extends StatelessWidget {
  const _AlbumsPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final browser = app.browser;
    return ListenableBuilder(
      listenable: browser,
      builder: (context, _) {
        final albums = browser.albums;
        return _ListPage(
          title: title,
          itemCount: albums.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return _Row(
                title: S.allAlbumsTitle,
                emphasis: true,
                onTap: () {
                  browser.selectAlbum(null);
                  _push(context, const _TracksPage(title: S.allAlbumsTitle));
                },
              );
            }
            final album = albums[i - 1];
            final artist = album.compilation
                ? S.compilations
                : album.albumArtist;
            final duration = album.durationMs;
            return _Row(
              title: S.album(album.title),
              subtitle: [
                ?artist,
                if (duration != null) S.albumDuration(duration),
              ].join(' · '),
              leading: ArtworkImage(artworkRef: album.artworkRef, size: 48),
              onTap: () {
                browser.selectAlbum(album.key);
                _push(context, _TracksPage(title: S.album(album.title)));
              },
            );
          },
        );
      },
    );
  }
}

/// Morceaux d'un album, ou de tous les albums de la sélection (groupés).
class _TracksPage extends StatelessWidget {
  const _TracksPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app.browser, app.player]),
      builder: (context, _) {
        final tracks = app.browser.tracks;
        final single = app.browser.albumKey != null;
        final entries = groupByAlbum(tracks);
        final playingId = app.player.current?.row.id;
        return _ListPage(
          title: single ? '' : title,
          header: single && tracks.isNotEmpty
              ? _AlbumHero(
                  tracks: tracks,
                  onPlay: () => app.player.playQueue(tracks, 0),
                )
              : null,
          itemCount: single ? tracks.length : entries.length,
          itemBuilder: (context, i) {
            final entry = single ? AlbumGroupEntry.track(i) : entries[i];
            if (entry.isAlbum) {
              final row = tracks[entry.index].row;
              final art = tracks[entry.artworkIndex].row;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Row(
                  children: [
                    ArtworkImage(artworkRef: artworkRefOf(art), size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        S.album(row.album),
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }
            final item = tracks[entry.index];
            final playing = item.row.id == playingId;
            return _Row(
              title: item.row.title ?? S.untitled,
              subtitle: S.composer(item.composers),
              chevron: false,
              emphasis: playing,
              leading: playing
                  ? Icon(
                      Icons.volume_up,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.row.offlineFile != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.download_done,
                        size: 16,
                        color: Theme.of(context).secondaryText,
                      ),
                    ),
                  Text(
                    S.trackDuration(item.row.durationMs),
                    style: TextStyle(
                      color: Theme.of(context).secondaryText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              onTap: () => app.player.playQueue(tracks, entry.index),
            );
          },
        );
      },
    );
  }
}

class _AlbumHero extends StatelessWidget {
  const _AlbumHero({required this.tracks, required this.onPlay});

  final List<TrackItem> tracks;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = tracks.first.row;
    final art = tracks.firstWhere(
      (t) => t.row.hasArtwork,
      orElse: () => tracks.first,
    );
    final artist = row.compilation
        ? S.compilations
        : (row.browseArtist.isEmpty ? S.unknownArtist : row.browseArtist);
    final size = (MediaQuery.sizeOf(context).width * 0.62).clamp(160.0, 280.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        children: [
          ArtworkImage(artworkRef: artworkRefOf(art.row), size: size),
          const SizedBox(height: 16),
          Text(
            S.album(row.album),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            artist,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            S.albumSummary(
              tracks.length,
              totalDurationMs(tracks, 0, tracks.length),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onPlay,
            icon: const Icon(Icons.play_arrow),
            label: const Text(S.play),
          ),
          const SizedBox(height: 8),
          OfflineButton(tracks: tracks),
        ],
      ),
    );
  }
}
