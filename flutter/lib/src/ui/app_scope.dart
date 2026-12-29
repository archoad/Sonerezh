import 'package:material_ui/material_ui.dart';

import '../browser/browser_controller.dart';
import '../library/library_controller.dart';
import '../navidrome/navidrome_controller.dart';
import '../offline/offline_controller.dart';
import '../player/player_controller.dart';
import 'artwork_cache.dart';

/// Donne accès aux contrôleurs de l'application dans l'arbre des widgets.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.library,
    required this.navidrome,
    required this.offline,
    required this.browser,
    required this.player,
    required this.artwork,
    required super.child,
  });

  final LibraryController library;
  final NavidromeController navidrome;
  final OfflineController offline;
  final BrowserController browser;
  final PlayerController player;
  final ArtworkCache artwork;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
