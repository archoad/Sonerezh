import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../library/library_controller.dart';
import '../library/library_location.dart';
import 'app_scope.dart';
import 'desktop/browser_columns.dart';
import 'desktop/player_bar.dart';
import 'desktop/track_list.dart';
import 'navidrome_page.dart';
import 'phone/phone_library.dart';
import 'strings.dart';
import 'theme.dart';
import 'widgets/sonerezh_logo.dart';

/// Largeur à partir de laquelle on passe au navigateur en colonnes
/// (tablette, ordinateur).
const wideLayoutBreakpoint = 700.0;

/// Écran principal : accueil et états particuliers, puis disposition
/// téléphone ou ordinateur selon la largeur.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  AppLifecycleListener? _lifecycle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sur mobile, des fichiers ont pu être copiés pendant que l'application
    // était en arrière-plan (Finder, app Fichiers).
    if (_lifecycle == null && (Platform.isIOS || Platform.isAndroid)) {
      final library = AppScope.of(context).library;
      _lifecycle = AppLifecycleListener(onResume: library.resume);
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.space): () {
            if (app.player.current != null) app.player.togglePlay();
          },
        },
        child: Focus(
          autofocus: true,
          child: ListenableBuilder(
            listenable: Listenable.merge([
              app.library,
              app.browser,
              app.navidrome,
              app.offline,
            ]),
            builder: (context, _) {
              final library = app.library;
              final navidrome = app.navidrome;
              // Avec Navidrome, la bibliothèque locale devient facultative.
              if (!navidrome.connected) {
                if (library.access != AccessStatus.granted) {
                  return _AccessDenied(library: library);
                }
                if (library.root == null || library.rootUnreadable) {
                  return _Welcome(library: library);
                }
              }
              final empty =
                  app.browser.genres.isEmpty &&
                  !library.scanning &&
                  !navidrome.syncing &&
                  (library.lastReport != null || navidrome.connected);
              return LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= wideLayoutBreakpoint;
                  if (empty) return _EmptyLibrary(library: library);
                  if (!wide) {
                    return PhoneLibrary(actions: _actions(context, library));
                  }
                  return const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SafeArea(bottom: false, child: _Toolbar()),
                      Divider(),
                      Expanded(flex: 2, child: BrowserColumns()),
                      Divider(),
                      Expanded(flex: 3, child: TrackList()),
                      Divider(),
                      SafeArea(top: false, child: PlayerBar()),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

List<Widget> _actions(BuildContext context, LibraryController library) => [
  if (library.scanning || AppScope.of(context).navidrome.syncing)
    const Padding(
      padding: EdgeInsets.all(14),
      child: SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    )
  else
    IconButton(
      tooltip: S.rescan,
      icon: const Icon(Icons.refresh),
      onPressed: () {
        library.scan();
        if (!AppScope.of(context).offline.enabled) {
          AppScope.of(context).navidrome.sync();
        }
      },
    ),
  IconButton(
    tooltip: S.navidrome,
    icon: Icon(
      AppScope.of(context).offline.enabled
          ? Icons.cloud_off_outlined
          : AppScope.of(context).navidrome.connected
          ? Icons.cloud_done_outlined
          : Icons.cloud_outlined,
    ),
    onPressed: () => showNavidromePage(context),
  ),
  if (library.location.canChooseFolder)
    IconButton(
      tooltip: S.chooseFolder,
      icon: const Icon(Icons.folder_open),
      onPressed: library.scanning ? null : () => _chooseFolder(library),
    ),
];

Future<void> _chooseFolder(LibraryController library) async {
  final path = await getDirectoryPath(
    initialDirectory: library.root ?? library.location.suggestedRoot(),
    confirmButtonText: 'Choisir',
  );
  if (path != null) await library.setRoot(path);
}

class _Toolbar extends StatelessWidget {
  const _Toolbar();

  @override
  Widget build(BuildContext context) {
    final library = AppScope.of(context).library;
    final theme = Theme.of(context);
    final failures = library.lastReport?.failures.length ?? 0;
    return Container(
      height: 44,
      color: theme.panel,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const SonerezhLogo(size: 26),
          const SizedBox(width: 10),
          Text(
            S.appName,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              library.root ?? '',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.secondaryText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (library.scanning) ...[
            Text(S.scanning(library.scanned), style: theme.textTheme.bodySmall),
          ] else if (failures > 0)
            Text(
              S.scanFailures(failures),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ..._actions(context, library),
        ],
      ),
    );
  }
}

/// Mise en page commune des écrans d'accueil et d'état.
class _Message extends StatelessWidget {
  const _Message({
    this.icon,
    this.logo = false,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  final IconData? icon;

  /// Affiche l'icône de l'application à la place de [icon].
  final bool logo;
  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logo)
                  const SonerezhLogo(size: 96)
                else
                  Icon(icon, size: 56, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.secondaryText,
                  ),
                ),
                const SizedBox(height: 24),
                for (final a in actions) ...[a, const SizedBox(height: 8)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.library});

  final LibraryController library;

  @override
  Widget build(BuildContext context) {
    final suggested = library.location.suggestedRoot();
    return _Message(
      logo: true,
      title: S.welcomeTitle,
      body: library.rootUnreadable ? S.folderUnreadable : S.welcomeBody,
      actions: [
        if (suggested != null && !library.rootUnreadable)
          FilledButton(
            onPressed: () => library.setRoot(suggested),
            child: Text(S.useFolder(suggested)),
          ),
        if (library.location.canChooseFolder)
          OutlinedButton(
            onPressed: () => _chooseFolder(library),
            child: const Text(S.chooseFolder),
          ),
        const _NavidromeButton(),
      ],
    );
  }
}

class _NavidromeButton extends StatelessWidget {
  const _NavidromeButton();

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => showNavidromePage(context),
    icon: const Icon(Icons.cloud_outlined),
    label: const Text(S.useNavidrome),
  );
}

class _AccessDenied extends StatelessWidget {
  const _AccessDenied({required this.library});

  final LibraryController library;

  @override
  Widget build(BuildContext context) {
    final permanently = library.access == AccessStatus.permanentlyDenied;
    return _Message(
      icon: Icons.lock_outline,
      title: S.accessDeniedTitle,
      body: permanently ? S.accessDeniedSettings : S.accessDeniedBody,
      actions: [
        FilledButton(
          onPressed: library.retryAccess,
          child: Text(permanently ? S.openSettings : S.grantAccess),
        ),
        const _NavidromeButton(),
      ],
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.library});

  final LibraryController library;

  @override
  Widget build(BuildContext context) {
    return _Message(
      icon: Icons.music_off_outlined,
      title: S.emptyLibraryTitle,
      body: AppScope.of(context).offline.enabled
          ? S.emptyOffline
          : Platform.isIOS
          ? S.emptyIos
          : S.emptyFolder(library.root ?? ''),
      actions: [
        OutlinedButton.icon(
          onPressed: library.scan,
          icon: const Icon(Icons.refresh),
          label: const Text(S.rescan),
        ),
        if (library.location.canChooseFolder)
          OutlinedButton(
            onPressed: () => _chooseFolder(library),
            child: const Text(S.chooseFolder),
          ),
        if (!AppScope.of(context).navidrome.connected ||
            AppScope.of(context).offline.enabled)
          const _NavidromeButton(),
      ],
    );
  }
}
