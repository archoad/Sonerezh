import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../artwork_color.dart';
import '../strings.dart';
import '../theme.dart';
import '../track_groups.dart';
import '../widgets/artwork_image.dart';
import '../widgets/genre_icon.dart';
import '../widgets/marquee_text.dart';
import '../widgets/offline_button.dart';
import '../widgets/page_backdrop.dart';
import '../widgets/play_button.dart';
import 'browse_page.dart';
import 'now_playing.dart';
import 'search_page.dart';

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
    // Même défilement (rebond) sur Android que sur iOS.
    return ScrollConfiguration(
      behavior: const _BouncingScroll(),
      child: Column(
        children: [
          Expanded(
            // Le bouton retour d'Android remonte d'abord dans les listes.
            child: NavigatorPopHandler(
              onPopWithResult: (_) => _navigator.currentState?.maybePop(),
              child: Navigator(
                key: _navigator,
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (context) => _genresPage(context),
                ),
              ),
            ),
          ),
          const MiniPlayer(),
        ],
      ),
    );
  }

  Widget _genresPage(BuildContext context) {
    final browser = AppScope.of(context).browser;
    return BrowsePage(
      title: S.genres,
      emblem: null,
      preferenceKey: 'genres',
      items: () => [
        for (final genre in browser.genres)
          BrowseItem.genre(genre, onTap: () => _openGenre(context, genre)),
      ],
      onSearch: () =>
          _openSearch(context, BrowseLevel.genres, const BrowseFilter()),
      actions: widget.actions,
    );
  }
}

void _openGenre(BuildContext context, String genre) {
  AppScope.of(context).browser.selectGenre(genre);
  _push(context, _ComposersPage(genre: genre));
}

/// Recherche dans la page ouverte : à partir de son niveau [from], parmi les
/// morceaux de sa sélection [within]. Les résultats ouverts changent la
/// sélection du navigateur ; celle de la page est rétablie au retour.
Future<void> _openSearch(
  BuildContext context,
  BrowseLevel from,
  BrowseFilter within,
) async {
  final browser = AppScope.of(context).browser;
  await _push(
    context,
    SearchPage(
      from: from,
      within: within,
      onOpen: (page) => _push(context, switch (page) {
        BrowseFilter(albumKey: _?) => const _TracksPage(title: S.albums),
        BrowseFilter(artist: _?) => _AlbumsPage(within: page),
        BrowseFilter(composer: _?) => _ArtistsPage(
          genre: page.genre,
          composer: page.composer,
        ),
        _ => _ComposersPage(genre: page.genre),
      }),
    ),
  );
  await browser.select(within);
}

class _BouncingScroll extends MaterialScrollBehavior {
  const _BouncingScroll();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

Future<void> _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Page de liste à grand titre.
class _ListPage extends StatelessWidget {
  const _ListPage({
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
  });

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageBackdrop(
        emblem: const GenreIcon.compilations(),
        child: CustomScrollView(
          slivers: [
            SliverAppBar.large(title: Text(title)),
            SliverList.builder(itemCount: itemCount, itemBuilder: itemBuilder),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }
}

/// Compositeurs d'un genre, ou de tous ([genre] nul).
class _ComposersPage extends StatelessWidget {
  const _ComposersPage({required this.genre});

  final String? genre;

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    final genre = this.genre;
    final within = BrowseFilter(genre: genre);
    void open(String? composer) {
      browser.selectComposer(composer);
      _push(context, _ArtistsPage(genre: genre, composer: composer));
    }

    return BrowsePage(
      title: genre == null ? S.composers : S.genre(genre),
      emblem: genre == null
          ? const GenreIcon.composer()
          : GenreIcon(genre: genre),
      preferenceKey: 'composers',
      all: BrowseItem.all(
        S.allComposersTitle,
        within: within,
        onTap: () => open(null),
      ),
      items: () => [
        for (final composer in browser.composers)
          BrowseItem.composer(
            composer.name,
            within: within,
            onTap: () => open(composer.name),
          ),
      ],
      onSearch: () => _openSearch(context, BrowseLevel.composers, within),
    );
  }
}

/// Interprètes d'un compositeur dans un genre ; `null` vaut « Tous ».
class _ArtistsPage extends StatelessWidget {
  const _ArtistsPage({required this.genre, required this.composer});

  final String? genre;
  final String? composer;

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    final composer = this.composer;
    final within = BrowseFilter(genre: genre, composer: composer);
    void open(ArtistFacet? artist) {
      browser.selectArtist(artist);
      _push(context, _AlbumsPage(within: within.and(artist: artist)));
    }

    return BrowsePage(
      title: composer == null ? S.artists : S.composer(composer),
      emblem: composer == null
          ? const GenreIcon.performer()
          : const GenreIcon.composer(),
      preferenceKey: 'artists',
      all: BrowseItem.all(
        S.allArtistsTitle,
        within: within,
        onTap: () => open(null),
      ),
      items: () => [
        for (final artist in browser.artists)
          BrowseItem.artist(artist, within: within, onTap: () => open(artist)),
      ],
      onSearch: () => _openSearch(context, BrowseLevel.artists, within),
    );
  }
}

/// Albums de la sélection [within], représentés par leur pochette.
class _AlbumsPage extends StatelessWidget {
  const _AlbumsPage({required this.within});

  final BrowseFilter within;

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    final artist = within.artist;
    void open(String? albumKey, String title) {
      browser.selectAlbum(albumKey);
      _push(context, _TracksPage(title: title));
    }

    return BrowsePage(
      title: artist == null ? S.albums : S.artist(artist),
      emblem: artist is NamedArtist
          ? const GenreIcon.performer()
          : const GenreIcon.compilations(),
      preferenceKey: 'albums',
      all: BrowseItem.all(
        S.allAlbumsTitle,
        within: within,
        onTap: () => open(null, S.allAlbumsTitle),
      ),
      items: () => [
        for (final album in browser.albums)
          BrowseItem.album(
            album,
            within: within,
            onTap: () => open(album.key, S.album(album.title)),
          ),
      ],
      onSearch: () => _openSearch(context, BrowseLevel.albums, within),
    );
  }
}

/// Morceaux d'un album (en-tête à grande pochette), ou de tous les albums
/// de la sélection (groupés).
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
        final playingId = app.player.current?.row.id;
        Widget trackRow(int index, int number) => _TrackRow(
          item: tracks[index],
          number: number,
          playing: tracks[index].row.id == playingId,
          onTap: () => app.player.playQueue(tracks, index),
        );

        if (single) {
          return _AlbumPage(
            tracks: tracks,
            itemBuilder: (context, i) => trackRow(i, i + 1),
          );
        }
        final entries = groupByAlbum(tracks);
        // Numéro de chaque morceau dans son album.
        final numbers = <int>[];
        var albumStart = 0;
        for (final entry in entries) {
          if (entry.isAlbum) albumStart = entry.index;
          numbers.add(entry.index - albumStart + 1);
        }
        return _ListPage(
          title: title,
          itemCount: entries.length,
          itemBuilder: (context, i) {
            final entry = entries[i];
            if (!entry.isAlbum) return trackRow(entry.index, numbers[i]);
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
          },
        );
      },
    );
  }
}

/// Page d'un album, sur le fond de la couleur dominante de la pochette :
/// pochette pleine largeur fondue dans ce fond, titre par dessus, ligne
/// durée · morceaux · téléchargement · lecture, puis morceaux.
///
/// La pochette est dessinée derrière la liste : elle remonte avec elle, et
/// un glissé vers le bas l'agrandit en la gardant collée en haut au lieu
/// de découvrir le fond.
class _AlbumPage extends StatefulWidget {
  const _AlbumPage({required this.tracks, required this.itemBuilder});

  final List<TrackItem> tracks;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<_AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<_AlbumPage> {
  /// Fonds déjà calculés, par référence de pochette.
  static final _colors = <String, Color>{};

  final _scroll = ScrollController();
  String? _artworkRef;
  Color? _color;

  String? get _ref {
    final tracks = widget.tracks;
    if (tracks.isEmpty) return null;
    final art = tracks.firstWhere(
      (t) => t.row.hasArtwork,
      orElse: () => tracks.first,
    );
    return artworkRefOf(art.row);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadColor();
  }

  @override
  void didUpdateWidget(_AlbumPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadColor();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadColor() async {
    final ref = _ref;
    if (ref == _artworkRef) return;
    _artworkRef = ref;
    // Appelée juste avant build : pas de setState pour la partie
    // synchrone.
    if (ref == null) {
      _color = null;
      return;
    }
    if (_colors.containsKey(ref)) {
      _color = _colors[ref];
      return;
    }
    final bytes = await AppScope.of(context).artwork.load(ref);
    final color = bytes == null ? null : await artworkBackgroundColor(bytes);
    if (_colors.length > 200) _colors.remove(_colors.keys.first);
    if (color != null) _colors[ref] = color;
    if (mounted && _artworkRef == ref) setState(() => _color = color);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final tracks = widget.tracks;
    final base = sonerezhTheme(Brightness.dark);
    final background = _color ?? base.colorScheme.surface;
    final theme = base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: base.colorScheme.copyWith(surface: background),
    );
    final screen = MediaQuery.sizeOf(context);
    final heroHeight = screen.width.clamp(0.0, screen.height * 0.62);
    final navigator = Navigator.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: theme,
        child: Scaffold(
          body: Stack(
            children: [
              if (tracks.isNotEmpty)
                AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, child) {
                    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
                    // Vers le bas (offset négatif) : agrandie depuis le
                    // haut ; vers le haut : remonte avec la liste.
                    return offset < 0
                        ? Transform.scale(
                            alignment: Alignment.topCenter,
                            scale: (heroHeight - offset) / heroHeight,
                            child: child,
                          )
                        : Transform.translate(
                            offset: Offset(0, -offset),
                            child: child,
                          );
                  },
                  child: _AlbumArtwork(
                    artworkRef: _artworkRef,
                    width: screen.width,
                    height: heroHeight,
                    background: background,
                  ),
                ),
              CustomScrollView(
                controller: _scroll,
                // Même rebond sur Android que sur iOS : c'est lui qui
                // agrandit la pochette.
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  if (tracks.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _AlbumHero(
                        tracks: tracks,
                        height: heroHeight,
                        onPlay: () => app.player.playQueue(tracks, 0),
                      ),
                    ),
                  SliverList.builder(
                    itemCount: tracks.length,
                    itemBuilder: widget.itemBuilder,
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
              // Voile sous la barre d'état : discret sur la pochette, puis
              // couleur du fond quand la liste défile dessous.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: MediaQuery.paddingOf(context).top + 72,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _scroll,
                    builder: (context, _) {
                      final offset = _scroll.hasClients ? _scroll.offset : 0.0;
                      final t = (offset / (heroHeight * 0.6)).clamp(0.0, 1.0);
                      final color = Color.lerp(
                        Colors.black.withValues(alpha: 0.4),
                        background,
                        t,
                      )!;
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              color,
                              color.withValues(alpha: color.a * t),
                              color.withValues(alpha: 0),
                            ],
                            stops: const [0, 0.7, 1],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (navigator.canPop())
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: IconButton.filledTonal(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      style: IconButton.styleFrom(
                        backgroundColor: background.withValues(alpha: 0.6),
                        foregroundColor: Colors.white,
                      ),
                      icon: const BackButtonIcon(),
                      onPressed: navigator.maybePop,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pochette pleine largeur, fondue vers le bas dans [background].
class _AlbumArtwork extends StatelessWidget {
  const _AlbumArtwork({
    required this.artworkRef,
    required this.width,
    required this.height,
    required this.background,
  });

  final String? artworkRef;
  final double width;
  final double height;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ArtworkImage.cover(
            artworkRef: artworkRef,
            width: width,
            height: height,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  background.withValues(alpha: 0),
                  background.withValues(alpha: 0),
                  background.withValues(alpha: 0.8),
                  background,
                ],
                stops: const [0, 0.35, 0.8, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Titre et interprète posés sur le bas de la pochette (transparent : la
/// pochette est dessinée derrière), puis la ligne d'actions.
class _AlbumHero extends StatelessWidget {
  const _AlbumHero({
    required this.tracks,
    required this.height,
    required this.onPlay,
  });

  final List<TrackItem> tracks;
  final double height;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = tracks.first.row;
    final artist = row.compilation
        ? S.compilations
        : (row.browseArtist.isEmpty ? S.unknownArtist : row.browseArtist);
    final total = totalDurationMs(tracks, 0, tracks.length);
    final secondary = theme.textTheme.bodyLarge?.copyWith(
      color: Colors.white70,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.album(row.album),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  artist,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runAlignment: WrapAlignment.center,
            runSpacing: 8,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (total != null) ...[
                      const Icon(
                        Icons.schedule,
                        size: 20,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 6),
                      Text(S.trackDuration(total), style: secondary),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('•', style: secondary),
                      ),
                    ],
                    const Icon(
                      Icons.music_note,
                      size: 20,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 4),
                    Text('${tracks.length}', style: secondary),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OfflineButton(
                    tracks: tracks,
                    compact: true,
                    confirmRemoval: true,
                  ),
                  const SizedBox(width: 8),
                  PlayTracksButton(
                    tooltip: S.shuffleTracks(S.album(row.album)),
                    load: (_) async => tracks,
                    order: PlayOrder.shuffledTracks,
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  RoundButton(
                    tooltip: S.play,
                    icon: Icons.play_arrow_rounded,
                    size: 56,
                    onPressed: onPlay,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Morceau : numéro, titre défilant s'il est trop long, compositeur et
/// format en petit, durée.
class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.item,
    required this.number,
    required this.playing,
    required this.onTap,
  });

  final TrackItem item;
  final int number;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = item.row;
    final accent = theme.colorScheme.primary;
    final format = S.audioFormat(row.format, row.bitrateKbps);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.secondaryText,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: playing
                  ? Icon(Icons.volume_up, size: 18, color: accent)
                  : Text(
                      '$number',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.secondaryText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MarqueeText(
                    row.title ?? S.untitled,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: playing ? accent : null,
                      fontWeight: playing ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          S.composer(item.composers),
                          style: small,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (format != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            format,
                            style: small?.copyWith(fontSize: 11),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (row.offlineFile != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.download_done,
                  size: 16,
                  color: theme.secondaryText,
                ),
              ),
            Text(
              S.trackDuration(row.durationMs),
              style: TextStyle(
                color: theme.secondaryText,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
