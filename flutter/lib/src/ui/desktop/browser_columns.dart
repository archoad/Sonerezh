import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/artwork_image.dart';
import '../widgets/genre_icon.dart';
import '../widgets/page_backdrop.dart';
import '../widgets/sonerezh_logo.dart';

/// Les quatre colonnes du navigateur, dans le style d'iTunes.
class BrowserColumns extends StatelessWidget {
  const BrowserColumns({super.key});

  @override
  Widget build(BuildContext context) {
    final browser = AppScope.of(context).browser;
    return ListenableBuilder(
      listenable: browser,
      builder: (context, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: BrowserColumn<String>(
                title: S.genres,
                emblem: null,
                icon: (g) => GenreIcon(genre: g, size: 30),
                allLabel: S.allGenres(browser.genres.length),
                items: browser.genres,
                keyOf: (g) => g,
                label: S.genre,
                selectedKey: browser.genre,
                onSelected: browser.selectGenre,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: BrowserColumn<ComposerEntry>(
                title: S.composers,
                emblem: const GenreIcon.composer(),
                icon: (_) => const GenreIcon.composer(size: 30),
                allLabel: S.allComposers(browser.composers.length),
                items: browser.composers,
                keyOf: (c) => c.name,
                label: (c) => S.composer(c.name),
                selectedKey: browser.composer,
                onSelected: (c) => browser.selectComposer(c?.name),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: BrowserColumn<ArtistFacet>(
                title: S.artists,
                emblem: const GenreIcon.performer(),
                icon: (a) => a is CompilationsArtist
                    ? const GenreIcon.compilations(size: 30)
                    : const GenreIcon.performer(size: 30),
                allLabel: S.allArtists(
                  browser.artists.whereType<NamedArtist>().length,
                ),
                items: browser.artists,
                keyOf: (a) => a,
                label: S.artist,
                selectedKey: browser.artist,
                onSelected: browser.selectArtist,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: BrowserColumn<AlbumEntry>(
                title: S.albums,
                emblem: const GenreIcon.compilations(),
                icon: (a) => ArtworkImage(
                  key: ValueKey(a.artworkRef),
                  artworkRef: a.artworkRef,
                  size: 30,
                ),
                allLabel: S.allAlbums(browser.albums.length),
                items: browser.albums,
                keyOf: (a) => a.key,
                label: (a) => S.album(a.title),
                // Plusieurs interprètes enregistrent la même œuvre : on les
                // distingue, sauf quand l'artiste est déjà choisi.
                detail: browser.artist == null
                    ? (a) => a.compilation ? S.compilations : a.albumArtist
                    : null,
                selectedKey: browser.albumKey,
                onSelected: (a) => browser.selectAlbum(a?.key),
              ),
            ),
          ],
        );
      },
    );
  }
}

class BrowserColumn<T> extends StatelessWidget {
  const BrowserColumn({
    super.key,
    required this.title,
    required this.emblem,
    required this.icon,
    required this.allLabel,
    required this.items,
    required this.keyOf,
    required this.label,
    required this.selectedKey,
    required this.onSelected,
    this.detail,
  });

  final String title;

  /// Dessin de la colonne, en surimpression ; `null` pour Sonerezh.
  final GenreIcon? emblem;

  /// Icône d'une entrée, de 30 px de côté.
  final Widget Function(T item) icon;
  final String allLabel;
  final List<T> items;
  final Object Function(T item) keyOf;
  final String Function(T item) label;
  final String? Function(T item)? detail;
  final Object? selectedKey;
  final ValueChanged<T?> onSelected;

  static const rowHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 26,
          color: theme.panel,
          alignment: Alignment.center,
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Divider(),
        Expanded(
          child: PageBackdrop(
            emblem: emblem,
            child: ListView.builder(
              // Pas la marge de la barre d'état, déjà prise par la barre d'outils.
              padding: EdgeInsets.zero,
              itemExtent: rowHeight,
              itemCount: items.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _Row(
                    icon: const SonerezhLogo(size: 30),
                    label: allLabel,
                    selected: selectedKey == null,
                    onTap: () => onSelected(null),
                  );
                }
                final item = items[index - 1];
                return _Row(
                  icon: icon(item),
                  label: label(item),
                  detail: detail?.call(item),
                  selected: keyOf(item) == selectedKey,
                  onTap: () => onSelected(item),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
  });

  final Widget icon;
  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium;
    return Material(
      color: selected ? theme.selection : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              icon,
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: label,
                    children: [
                      if (detail != null)
                        TextSpan(
                          text: '  $detail',
                          style: TextStyle(color: theme.secondaryText),
                        ),
                    ],
                  ),
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
