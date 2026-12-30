import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/genre_icon.dart';
import '../widgets/page_backdrop.dart';
import '../widgets/play_button.dart';
import '../widgets/sonerezh_logo.dart';

/// Entrée d'une [BrowsePage] : un genre, un compositeur, un interprète, un
/// album, ou « Tous ».
class BrowseItem {
  BrowseItem.genre(String genre, {required this.onTap})
    : label = S.genre(genre),
      icon = GenreIcon(genre: genre, size: null),
      subtitle = null,
      filter = BrowseFilter(genre: genre),
      shuffle = null,
      first = false,
      unknown = genre == unknownTagValue;

  /// Compositeur, dans la sélection [within].
  BrowseItem.composer(
    String composer, {
    BrowseFilter within = const BrowseFilter(),
    required this.onTap,
  }) : label = S.composer(composer),
       icon = const GenreIcon.composer(size: null),
       subtitle = null,
       filter = within.and(composer: composer),
       shuffle = null,
       first = false,
       unknown = composer == unknownTagValue;

  /// Interprète ou compilations, dans la sélection [within].
  BrowseItem.artist(
    ArtistFacet artist, {
    BrowseFilter within = const BrowseFilter(),
    required this.onTap,
  }) : label = S.artist(artist),
       icon = artist is CompilationsArtist
           ? const GenreIcon.compilations(size: null)
           : const GenreIcon.performer(size: null),
       subtitle = null,
       filter = within.and(artist: artist),
       shuffle = null,
       first = artist is CompilationsArtist,
       unknown = artist == const NamedArtist(unknownTagValue);

  /// Album, représenté par sa pochette, dans la sélection [within].
  BrowseItem.album(
    AlbumEntry album, {
    BrowseFilter within = const BrowseFilter(),
    required this.onTap,
  }) : label = S.album(album.title),
       subtitle = [
         ?(album.compilation ? S.compilations : album.albumArtist),
         if (album.durationMs case final duration?) S.albumDuration(duration),
       ].join(' · '),
       icon = LayoutBuilder(
         builder: (_, constraints) {
           final size = constraints.biggest.shortestSide;
           return ArtworkImage(
             // Pas de pochette d'un autre album pendant un changement de tri.
             key: ValueKey(album.artworkRef),
             artworkRef: album.artworkRef,
             size: size,
             // Même arrondi que les icônes des autres pages.
             radius: math.min(size * 0.225, 20),
           );
         },
       ),
       filter = within.and(albumKey: album.key),
       shuffle = PlayOrder.shuffledTracks,
       first = false,
       unknown = album.title.isEmpty;

  /// Entrée « Tous », au logo de Sonerezh : toute la sélection [within].
  BrowseItem.all(
    this.label, {
    BrowseFilter within = const BrowseFilter(),
    required this.onTap,
  }) : icon = LayoutBuilder(
         builder: (_, constraints) => SonerezhLogo(
           size: constraints.biggest.shortestSide,
           maxRadius: 20,
         ),
       ),
       subtitle = null,
       filter = within,
       shuffle = PlayOrder.shuffledAlbums,
       first = true,
       unknown = false;

  final String label;

  /// Seconde ligne, plus discrète.
  final String? subtitle;

  /// Dessin carré qui remplit la place disponible.
  final Widget icon;

  /// Morceaux du bouton lecture.
  final BrowseFilter filter;

  /// Second bouton, qui joue dans un ordre aléatoire ; `null` pour ne pas
  /// en afficher.
  final PlayOrder? shuffle;

  /// Reste en tête quel que soit le tri (« Tous », compilations).
  final bool first;

  /// Tag absent (« Genre inconnu ») : reste à la fin quel que soit le tri.
  final bool unknown;
  final VoidCallback onTap;

  Widget get playButton =>
      PlayTracksButton.filter(tooltip: S.playItem(label), filter: filter);

  Widget? get shuffleButton => switch (shuffle) {
    final order? => PlayTracksButton.filter(
      tooltip: order == PlayOrder.shuffledAlbums
          ? S.shuffleAlbums(label)
          : S.shuffleTracks(label),
      filter: filter,
      order: order,
    ),
    null => null,
  };

  bool get hasSubtitle => subtitle?.isNotEmpty ?? false;
}

/// Page de navigation du téléphone (genres, compositeurs, interprètes, albums),
/// en liste ou en cartes, avec recherche, choix de l'affichage et tri dans la
/// barre du haut.
class BrowsePage extends StatefulWidget {
  const BrowsePage({
    super.key,
    required this.title,
    required this.emblem,
    required this.preferenceKey,
    this.all,
    required this.items,
    required this.onSearch,
    this.actions = const [],
  });

  final String title;

  /// Dessin de la page, devant le titre et en surimpression sur le fond ;
  /// `null` pour le logo de Sonerezh.
  final GenreIcon? emblem;

  /// Préfixe sous lequel l'affichage et le tri sont mémorisés.
  final String preferenceKey;

  /// Entrée « Tous », toujours en tête ; `null` pour ne pas en afficher.
  final BrowseItem? all;

  /// Entrées de A à Z, relues à chaque changement du navigateur.
  final List<BrowseItem> Function() items;
  final VoidCallback onSearch;

  /// Actions supplémentaires, à droite de la barre.
  final List<Widget> actions;

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {
  final _preferences = SharedPreferencesAsync();
  var _cards = false;
  var _descending = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final cards =
        await _preferences.getBool('${widget.preferenceKey}.cards') ?? false;
    final descending =
        await _preferences.getBool('${widget.preferenceKey}.descending') ??
        false;
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _descending = descending;
    });
  }

  void _setCards(bool value) {
    setState(() => _cards = value);
    _preferences.setBool('${widget.preferenceKey}.cards', value);
  }

  void _setDescending(bool value) {
    setState(() => _descending = value);
    _preferences.setBool('${widget.preferenceKey}.descending', value);
  }

  List<BrowseItem> _items() {
    final items = widget.items();
    return [
      ?widget.all,
      if (_descending) ...[
        ...items.where((i) => i.first),
        ...items.reversed.where((i) => !i.first && !i.unknown),
        ...items.where((i) => i.unknown),
      ] else
        ...items,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    return Scaffold(
      body: PageBackdrop(
        emblem: widget.emblem,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              titleSpacing: Navigator.of(context).canPop() ? 0 : 16,
              title: Row(
                children: [
                  SizedBox.square(
                    dimension: 32,
                    child: FittedBox(
                      child: widget.emblem ?? const SonerezhLogo(size: 52),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      widget.title,
                      // Un nom long tient sur deux lignes.
                      style: widget.title.length > 14
                          ? const TextStyle(fontSize: 16, height: 1.2)
                          : null,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: S.search,
                  icon: const Icon(Icons.search),
                  onPressed: widget.onSearch,
                ),
                IconButton(
                  tooltip: _cards ? S.showAsList : S.showAsCards,
                  icon: Icon(_cards ? Icons.view_list : Icons.grid_view),
                  onPressed: () => _setCards(!_cards),
                ),
                PopupMenuButton<bool>(
                  tooltip: S.sort,
                  icon: const Icon(Icons.sort),
                  initialValue: _descending,
                  onSelected: _setDescending,
                  itemBuilder: (_) => [
                    for (final descending in const [false, true])
                      CheckedPopupMenuItem(
                        value: descending,
                        checked: descending == _descending,
                        child: Text(
                          descending ? S.sortDescending : S.sortAscending,
                        ),
                      ),
                  ],
                ),
                ...widget.actions,
              ],
            ),
            ListenableBuilder(
              listenable: browser,
              builder: (context, _) {
                final items = _items();
                if (_cards) {
                  return SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.74,
                          ),
                      itemCount: items.length,
                      itemBuilder: (_, i) => _BrowseCard(items[i]),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  sliver: SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) => BrowseRow(items[i]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne : icône, nom, boutons de lecture.
class BrowseRow extends StatelessWidget {
  const BrowseRow(this.item, {super.key});

  final BrowseItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          children: [
            SizedBox.square(dimension: 52, child: item.icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.hasSubtitle) _Subtitle(item.subtitle!),
                ],
              ),
            ),
            if (item.shuffleButton case final button?) ...[
              const SizedBox(width: 10),
              button,
            ],
            const SizedBox(width: 10),
            item.playButton,
          ],
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.secondaryText),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _BrowseCard extends StatelessWidget {
  const _BrowseCard(this.item);

  final BrowseItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: item.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                Positioned.fill(child: item.icon),
                if (item.shuffleButton case final button?)
                  Positioned(right: 8, bottom: 8, child: button),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          item.label,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 13,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                          maxLines: item.hasSubtitle ? 2 : 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item.hasSubtitle) _Subtitle(item.subtitle!),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                item.playButton,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
