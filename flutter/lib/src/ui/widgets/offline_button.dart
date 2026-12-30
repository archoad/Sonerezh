import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog_database.dart';
import '../app_scope.dart';
import '../strings.dart';

/// Téléchargement d'un album (ou d'une liste de morceaux) pour l'écoute hors
/// ligne. Rien n'est affiché si aucun morceau ne vient de Navidrome.
class OfflineButton extends StatelessWidget {
  const OfflineButton({
    super.key,
    required this.tracks,
    this.compact = false,
    this.confirmRemoval = false,
  });

  final List<TrackItem> tracks;

  /// Icône seule plutôt qu'un bouton avec texte.
  final bool compact;

  /// En mode [compact], demande confirmation avant de supprimer les
  /// téléchargements (écran tactile : toucher l'icône par mégarde).
  final bool confirmRemoval;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final offline = app.offline;
    return ListenableBuilder(
      listenable: Listenable.merge([offline, app.navidrome]),
      builder: (context, _) {
        final remote = [
          for (final t in tracks)
            if (t.row.source == TrackSource.navidrome) t.row,
        ];
        if (remote.isEmpty) return const SizedBox.shrink();
        final saved = remote.where((r) => r.offlineFile != null).length;
        final pending = remote.where((r) => offline.isPending(r.id)).length;
        final missingBytes = remote
            .where((r) => r.offlineFile == null)
            .fold<int>(0, (sum, r) => sum + (r.fileSize ?? 0));
        final theme = Theme.of(context);

        if (pending > 0) {
          final label = S.downloadingTracks(saved, remote.length);
          final indicator = SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: remote.isEmpty ? null : saved / remote.length,
            ),
          );
          if (compact) {
            return Tooltip(
              message: label,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: indicator,
              ),
            );
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [indicator, const SizedBox(width: 10), Text(label)],
          );
        }

        if (saved == remote.length) {
          void remove() => offline.remove(remote);
          if (compact) {
            return IconButton(
              tooltip: '${S.downloaded} · ${S.removeDownload}',
              icon: Icon(Icons.download_done, color: theme.colorScheme.primary),
              onPressed: confirmRemoval
                  ? () => _confirmRemove(context, remove)
                  : remove,
            );
          }
          return TextButton.icon(
            onPressed: () => _confirmRemove(context, remove),
            icon: const Icon(Icons.download_done),
            label: const Text(S.downloaded),
          );
        }

        final canDownload = !offline.enabled && app.navidrome.connected;
        void start() => offline.download(remote);
        if (compact) {
          return IconButton(
            tooltip: S.download(missingBytes),
            icon: const Icon(Icons.download_outlined),
            onPressed: canDownload ? start : null,
          );
        }
        return OutlinedButton.icon(
          onPressed: canDownload ? start : null,
          icon: const Icon(Icons.download_outlined),
          label: Text(S.download(missingBytes)),
        );
      },
    );
  }

  static Future<void> _confirmRemove(
    BuildContext context,
    VoidCallback remove,
  ) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.delete_outline),
          title: const Text(S.removeDownload),
          onTap: () => Navigator.pop(context, true),
        ),
      ),
    );
    if (confirmed == true) remove();
  }
}
