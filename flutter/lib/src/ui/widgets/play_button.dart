import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';
import '../theme.dart';
import '../track_groups.dart';

/// Bouton rond en dégradé de beige, à l'icône bleu nuit.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 44,
    this.loading = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  /// Remplace l'icône par un indicateur d'attente.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null && !loading ? 0.45 : 1,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: playGradient,
          boxShadow: [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: IconButton(
          tooltip: tooltip,
          style: IconButton.styleFrom(
            minimumSize: Size.zero,
            fixedSize: Size.square(size),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.standard,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: sonerezhBlue,
            disabledForegroundColor: sonerezhBlue,
          ),
          onPressed: loading ? null : onPressed,
          icon: loading
              ? SizedBox.square(
                  dimension: size * 0.4,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: sonerezhBlue,
                  ),
                )
              : Icon(icon, size: size * 0.6),
        ),
      ),
    );
  }
}

/// Lecture ou pause du morceau en cours.
class PlayPauseButton extends StatelessWidget {
  const PlayPauseButton({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final player = AppScope.of(context).player;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) => RoundButton(
        size: size,
        tooltip: player.playing ? S.pause : S.play,
        icon: player.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
        onPressed: player.current == null ? null : player.togglePlay,
      ),
    );
  }
}

/// Ordre de lecture d'une sélection.
enum PlayOrder {
  /// Albums dans l'ordre affiché.
  sequential,

  /// Albums dans un ordre aléatoire, chacun joué dans son ordre.
  shuffledAlbums,

  /// Morceaux dans un ordre aléatoire.
  shuffledTracks,
}

/// Lance la lecture d'une sélection, dans l'ordre [order].
class PlayTracksButton extends StatefulWidget {
  const PlayTracksButton({
    super.key,
    required this.tooltip,
    required this.load,
    this.order = PlayOrder.sequential,
    this.size = 44,
  });

  /// Morceaux d'une sélection du catalogue.
  PlayTracksButton.filter({
    super.key,
    required this.tooltip,
    required BrowseFilter filter,
    this.order = PlayOrder.sequential,
    this.size = 44,
  }) : load = ((catalog) => catalog.tracksFor(filter));

  final String tooltip;

  /// Morceaux à jouer, dans l'ordre affiché.
  final Future<List<TrackItem>> Function(CatalogDatabase catalog) load;
  final PlayOrder order;
  final double size;

  @override
  State<PlayTracksButton> createState() => _PlayTracksButtonState();
}

class _PlayTracksButtonState extends State<PlayTracksButton> {
  var _loading = false;

  Future<void> _play() async {
    final app = AppScope.of(context);
    setState(() => _loading = true);
    try {
      final tracks = await widget.load(app.browser.catalog);
      await app.player.playQueue(switch (widget.order) {
        PlayOrder.sequential => tracks,
        PlayOrder.shuffledAlbums => shuffleAlbums(tracks),
        PlayOrder.shuffledTracks => [...tracks]..shuffle(),
      }, 0);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => RoundButton(
    tooltip: widget.tooltip,
    size: widget.size,
    icon: widget.order == PlayOrder.sequential
        ? Icons.play_arrow_rounded
        : Icons.shuffle_rounded,
    loading: _loading,
    onPressed: _play,
  );
}
