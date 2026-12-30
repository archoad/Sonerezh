import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../../util/natural_sort.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/page_backdrop.dart';
import 'browse_page.dart';

typedef _Results = ({
  List<String> genres,
  List<ComposerEntry> composers,
  List<ArtistFacet> artists,
  List<AlbumEntry> albums,
  List<TrackItem> tracks,
});

/// Niveau de navigation d'où part la recherche.
enum BrowseLevel {
  genres(S.searchHintGenres),
  composers(S.searchHintComposers),
  artists(S.searchHintArtists),
  albums(S.searchHintAlbums);

  const BrowseLevel(this.hint);

  final String hint;
}

/// Recherche au fil de la frappe dans la page ouverte : ses entrées et
/// celles des niveaux suivants, limitées à sa sélection.
class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    required this.from,
    required this.within,
    required this.onOpen,
  });

  /// Les niveaux précédents, déjà choisis, ne sont pas cherchés.
  final BrowseLevel from;

  /// Sélection de la page ouverte.
  final BrowseFilter within;

  /// Ouvre un résultat, une fois sélectionné dans le navigateur.
  final ValueChanged<BrowseFilter> onOpen;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _limit = 12;

  final _query = TextEditingController();
  Timer? _debounce;
  var _generation = 0;
  _Results? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), _search);
    setState(() {}); // Croix d'effacement.
  }

  Future<void> _search() async {
    final generation = ++_generation;
    final text = _query.text.trim();
    _Results? results;
    if (text.isNotEmpty) {
      final catalog = AppScope.of(context).browser.catalog;
      final folded = foldText(text);
      bool matches(String value) => foldText(value).contains(folded);
      final BrowseFilter(:genre, :composer, :artist) = widget.within;
      bool searched(BrowseLevel level) => level.index >= widget.from.index;
      final genres = searched(BrowseLevel.genres)
          ? await catalog.genres()
          : const <String>[];
      final composers = searched(BrowseLevel.composers)
          ? await catalog.composers(genre: genre)
          : const <ComposerEntry>[];
      final artists = searched(BrowseLevel.artists)
          ? await catalog.artists(genre: genre, composer: composer)
          : const <ArtistFacet>[];
      final albums = await catalog.albums(
        genre: genre,
        composer: composer,
        artist: artist,
      );
      final tracks = await catalog.search(text, within: widget.within);
      results = (
        genres: genres.where(matches).toList(),
        composers: composers
            .where((c) => matches(c.name))
            .take(_limit)
            .toList(),
        artists: artists
            .where((a) => matches(S.artist(a)))
            .take(_limit)
            .toList(),
        albums: albums
            .where((a) => matches(a.title) || matches(a.albumArtist ?? ''))
            .take(_limit)
            .toList(),
        tracks: tracks,
      );
    }
    if (mounted && generation == _generation) {
      setState(() => _results = results);
    }
  }

  Future<void> _open(BrowseFilter filter) async {
    await AppScope.of(context).browser.select(filter);
    if (mounted) widget.onOpen(filter);
  }

  void _clear() {
    _query.clear();
    _debounce?.cancel();
    _search();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final results = _results;
    final within = widget.within;
    final scope = S.searchScope(within);
    final secondary = TextStyle(color: theme.secondaryText);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _query,
          autofocus: true,
          autocorrect: false,
          textInputAction: TextInputAction.search,
          onChanged: _changed,
          decoration: InputDecoration(
            hintText: widget.from.hint,
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_query.text.isNotEmpty)
            IconButton(
              tooltip: S.clear,
              icon: const Icon(Icons.close),
              onPressed: _clear,
            ),
        ],
        bottom: scope == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(28),
                child: Container(
                  height: 28,
                  alignment: AlignmentDirectional.topStart,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    scope,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
      ),
      body: PageBackdrop(
        emblem: emblemOf(within),
        child: results == null
            ? const SizedBox.shrink()
            : results.genres.isEmpty &&
                  results.composers.isEmpty &&
                  results.artists.isEmpty &&
                  results.albums.isEmpty &&
                  results.tracks.isEmpty
            ? Center(child: Text(S.noResults, style: secondary))
            : CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  ..._section(S.genres, results.genres, (i) {
                    final genre = results.genres[i];
                    return BrowseRow(
                      BrowseItem.genre(
                        genre,
                        onTap: () => _open(within.and(genre: genre)),
                      ),
                    );
                  }),
                  ..._section(S.composers, results.composers, (i) {
                    final composer = results.composers[i];
                    return BrowseRow(
                      BrowseItem.composer(
                        composer.name,
                        within: within,
                        onTap: () => _open(within.and(composer: composer.name)),
                      ),
                    );
                  }),
                  ..._section(S.artists, results.artists, (i) {
                    final artist = results.artists[i];
                    return BrowseRow(
                      BrowseItem.artist(
                        artist,
                        within: within,
                        onTap: () => _open(within.and(artist: artist)),
                      ),
                    );
                  }),
                  ..._section(S.albums, results.albums, (i) {
                    final album = results.albums[i];
                    return BrowseRow(
                      BrowseItem.album(
                        album,
                        within: within,
                        onTap: () => _open(within.and(albumKey: album.key)),
                      ),
                    );
                  }),
                  ..._section(S.tracks, results.tracks, (i) {
                    final track = results.tracks[i];
                    return ListTile(
                      leading: ArtworkImage(
                        artworkRef: artworkRefOf(track.row),
                        size: 48,
                      ),
                      title: Text(
                        track.row.title ?? S.untitled,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        S.composer(track.composers),
                        style: secondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        S.trackDuration(track.row.durationMs),
                        style: secondary,
                      ),
                      onTap: () => app.player.playQueue(results.tracks, i),
                    );
                  }),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
      ),
    );
  }

  List<Widget> _section(
    String title,
    List<Object> items,
    Widget Function(int) builder,
  ) => [
    if (items.isNotEmpty) ...[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: items.length,
        itemBuilder: (_, i) => builder(i),
      ),
    ],
  ];
}
