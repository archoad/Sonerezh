import 'package:material_ui/material_ui.dart';

import '../navidrome/navidrome_controller.dart';
import '../offline/offline_controller.dart';
import 'app_scope.dart';
import 'strings.dart';
import 'theme.dart';

/// Ouvre la page de connexion à Navidrome.
Future<void> showNavidromePage(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => const NavidromePage()));

/// Connexion à un serveur Navidrome par clé d'API, et synchronisation.
class NavidromePage extends StatefulWidget {
  const NavidromePage({super.key});

  @override
  State<NavidromePage> createState() => _NavidromePageState();
}

class _NavidromePageState extends State<NavidromePage> {
  final _server = TextEditingController(
    text: NavidromeController.defaultServer,
  );
  final _apiKey = TextEditingController();
  var _obscure = true;

  @override
  void dispose() {
    _server.dispose();
    _apiKey.dispose();
    super.dispose();
  }

  Future<void> _connect(NavidromeController navidrome) async {
    FocusScope.of(context).unfocus();
    if (await navidrome.connect(_server.text, _apiKey.text)) {
      _apiKey.clear();
    }
  }

  Future<void> _disconnect(NavidromeController navidrome) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(S.navidromeDisconnectTitle),
        content: const Text(S.navidromeDisconnectBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.navidromeDisconnect),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      if (!mounted) return;
      await AppScope.of(context).offline.removeAll();
      await navidrome.disconnect();
    }
  }

  @override
  Widget build(BuildContext context) {
    final navidrome = AppScope.of(context).navidrome;
    final offline = AppScope.of(context).offline;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(S.navidrome)),
      body: ListenableBuilder(
        listenable: Listenable.merge([navidrome, offline]),
        builder: (context, _) {
          final error = navidrome.error;
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (navidrome.connected) ...[
                      _Status(navidrome: navidrome),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: navidrome.syncing || offline.enabled
                            ? null
                            : navidrome.sync,
                        icon: const Icon(Icons.sync),
                        label: const Text(S.navidromeSync),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: navidrome.syncing
                            ? null
                            : () => _disconnect(navidrome),
                        child: const Text(S.navidromeDisconnect),
                      ),
                      const SizedBox(height: 28),
                      _OfflineSection(offline: offline),
                    ] else ...[
                      Text(
                        S.navidromeIntro,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _server,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: S.navidromeServer,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _apiKey,
                        obscureText: _obscure,
                        autocorrect: false,
                        enableSuggestions: false,
                        onSubmitted: (_) => _connect(navidrome),
                        decoration: InputDecoration(
                          labelText: S.navidromeApiKey,
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: _obscure ? S.show : S.hide,
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: navidrome.connecting
                            ? null
                            : () => _connect(navidrome),
                        child: navidrome.connecting
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(S.navidromeConnect),
                      ),
                    ],
                    if (error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        error,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.navidrome});

  final NavidromeController navidrome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final report = navidrome.lastReport;
    final String detail;
    if (navidrome.syncing) {
      detail = S.navidromeSyncing(navidrome.synced);
    } else if (report != null) {
      detail = S.navidromeSynced(report.songs, report.albums);
    } else {
      detail = S.navidromeNotSynced;
    }
    return Row(
      children: [
        Icon(Icons.cloud_done_outlined, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                navidrome.server?.host ?? '',
                style: theme.textTheme.titleMedium,
              ),
              Text(
                detail,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.secondaryText,
                ),
              ),
            ],
          ),
        ),
        if (navidrome.syncing)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }
}

class _OfflineSection extends StatefulWidget {
  const _OfflineSection({required this.offline});

  final OfflineController offline;

  @override
  State<_OfflineSection> createState() => _OfflineSectionState();
}

class _OfflineSectionState extends State<_OfflineSection> {
  late Future<({int files, int bytes})> _usage = widget.offline.usage();
  var _pending = 0;

  @override
  void didUpdateWidget(_OfflineSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recalcule la place occupée quand un téléchargement se termine.
    if (widget.offline.pendingCount != _pending) {
      _pending = widget.offline.pendingCount;
      _usage = widget.offline.usage();
    }
  }

  Future<void> _removeAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(S.removeAllDownloads),
        content: const Text(S.removeAllDownloadsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.offline.removeAll();
    setState(() => _usage = widget.offline.usage());
  }

  @override
  Widget build(BuildContext context) {
    final offline = widget.offline;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.offline, style: theme.textTheme.titleMedium),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(S.offlineMode),
          subtitle: const Text(S.offlineModeDetail),
          value: offline.enabled,
          onChanged: offline.setEnabled,
        ),
        FutureBuilder(
          future: _usage,
          builder: (context, snapshot) {
            final usage = snapshot.data;
            return Text(
              usage == null ? '' : S.offlineUsage(usage.files, usage.bytes),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.secondaryText,
              ),
            );
          },
        ),
        if (offline.error != null) ...[
          const SizedBox(height: 8),
          Text(
            offline.error!,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: offline.downloading ? null : _removeAll,
            icon: const Icon(Icons.delete_outline),
            label: const Text(S.removeAllDownloads),
          ),
        ),
      ],
    );
  }
}
