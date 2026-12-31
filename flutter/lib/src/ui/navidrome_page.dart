import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../navidrome/navidrome_controller.dart';
import '../offline/offline_controller.dart';
import 'app_scope.dart';
import 'strings.dart';
import 'theme.dart';
import 'widgets/page_backdrop.dart';

/// Ouvre la page de connexion à Navidrome.
Future<void> showNavidromePage(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => const NavidromePage()));

/// Connexion à un serveur Navidrome (identifiant et mot de passe, échangés
/// une fois contre une clé d'API, ou clé existante), et synchronisation.
class NavidromePage extends StatefulWidget {
  const NavidromePage({super.key});

  @override
  State<NavidromePage> createState() => _NavidromePageState();
}

class _NavidromePageState extends State<NavidromePage> {
  final _server = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _apiKey = TextEditingController();
  var _obscure = true;
  var _useApiKey = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Clé refusée : reconnexion au même serveur.
    final server = AppScope.of(context).navidrome.server;
    if (_server.text.isEmpty && server != null) {
      _server.text = server.toString();
    }
  }

  @override
  void dispose() {
    _server.dispose();
    _username.dispose();
    _password.dispose();
    _apiKey.dispose();
    super.dispose();
  }

  Future<void> _connect(NavidromeController navidrome) async {
    FocusScope.of(context).unfocus();
    final bool ok;
    if (_useApiKey) {
      ok = await navidrome.connect(_server.text, _apiKey.text);
    } else {
      ok = await navidrome.signIn(
        _server.text,
        _username.text,
        _password.text,
        deviceName: _deviceName(context),
      );
      // Ni le système ni Sonerezh ne gardent le mot de passe.
      TextInput.finishAutofillContext(shouldSave: false);
    }
    if (ok && mounted) {
      _password.clear();
      _apiKey.clear();
    }
  }

  /// Nom du lecteur créé dans Navidrome, pour reconnaître l'appareil dans
  /// la liste des lecteurs (et le révoquer).
  static String _deviceName(BuildContext context) {
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final String kind;
    if (Platform.isIOS) {
      kind = tablet ? 'iPad' : 'iPhone';
    } else if (Platform.isAndroid) {
      kind = tablet ? 'tablette Android' : 'Android';
    } else if (Platform.isMacOS) {
      kind = 'Mac';
    } else if (Platform.isWindows) {
      kind = 'Windows';
    } else {
      kind = 'appareil';
    }
    return 'Sonerezh ($kind)';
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
      await navidrome.disconnect();
    }
  }

  Future<void> _confirmRemovals(NavidromeController navidrome) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(S.navidromeRemovalsTitle),
        content: Text(S.navidromeRemovalsBody(navidrome.pendingRemovals)),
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
    if (accepted == true && mounted) await navidrome.confirmRemovals();
  }

  Widget _secretField(
    NavidromeController navidrome, {
    required TextEditingController controller,
    required String label,
    String? autofill,
  }) => TextField(
    controller: controller,
    obscureText: _obscure,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: autofill == null ? null : [autofill],
    textInputAction: TextInputAction.done,
    onSubmitted: (_) => _connect(navidrome),
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: _obscure ? S.show : S.hide,
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final navidrome = AppScope.of(context).navidrome;
    final offline = AppScope.of(context).offline;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(S.navidrome)),
      body: PageBackdrop(
        child: ListenableBuilder(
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
                      if (navidrome.disconnecting || !navidrome.loaded) ...[
                        const Center(child: CircularProgressIndicator()),
                      ] else if (navidrome.connected &&
                          !navidrome.keyRejected) ...[
                        _Status(navidrome: navidrome),
                        if (navidrome.pendingRemovals > 0 && !offline.enabled)
                          TextButton(
                            onPressed: () => _confirmRemovals(navidrome),
                            child: const Text(S.navidromeReviewRemovals),
                          ),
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
                        if (navidrome.connected || navidrome.orphaned)
                          OutlinedButton(
                            onPressed: navidrome.connecting
                                ? null
                                : () => _disconnect(navidrome),
                            child: const Text(S.navidromeDisconnect),
                          ),
                        if (offline.enabled) _OfflineSection(offline: offline),
                        Text(
                          _useApiKey
                              ? S.navidromeApiKeyIntro
                              : S.navidromeIntro,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 20),
                        AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _server,
                                keyboardType: TextInputType.url,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                enableSuggestions: false,
                                autofillHints: const [AutofillHints.url],
                                decoration: const InputDecoration(
                                  labelText: S.navidromeServer,
                                  hintText: S.navidromeServerHint,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (_useApiKey)
                                _secretField(
                                  navidrome,
                                  controller: _apiKey,
                                  label: S.navidromeApiKey,
                                )
                              else ...[
                                TextField(
                                  controller: _username,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  autofillHints: const [AutofillHints.username],
                                  decoration: const InputDecoration(
                                    labelText: S.navidromeUsername,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _secretField(
                                  navidrome,
                                  controller: _password,
                                  label: S.navidromePassword,
                                  autofill: AutofillHints.password,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: navidrome.connecting || offline.enabled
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
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: navidrome.connecting
                              ? null
                              : () => setState(() => _useApiKey = !_useApiKey),
                          child: Text(
                            _useApiKey
                                ? S.navidromeUsePassword
                                : S.navidromeUseApiKey,
                          ),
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
    if (confirmed != true || !mounted) return;
    try {
      await widget.offline.removeAll();
    } on FileSystemException {
      // Le contrôleur affiche le détail dans la section hors ligne.
    }
    if (mounted) setState(() => _usage = widget.offline.usage());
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
          onChanged: AppScope.of(context).navidrome.connecting
              ? null
              : offline.setEnabled,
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
