import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum AccessStatus { granted, denied, permanentlyDenied }

/// Emplacement de la bibliothèque locale selon la plateforme.
abstract class LibraryLocation {
  const LibraryLocation();

  factory LibraryLocation.forPlatform() {
    if (Platform.isIOS) return const IosLibraryLocation();
    if (Platform.isAndroid) return const AndroidLibraryLocation();
    return const DesktopLibraryLocation();
  }

  /// Dossier imposé par la plateforme, ou `null` si l'utilisateur choisit.
  Future<String?> fixedRoot() async => null;

  /// Dossier proposé au premier lancement.
  String? suggestedRoot() => null;

  /// Vrai si un sélecteur de dossier utilisable par `dart:io` existe.
  bool get canChooseFolder => false;

  /// Demande l'accès en lecture si la plateforme l'exige.
  Future<AccessStatus> ensureAccess() async => AccessStatus.granted;

  /// Vrai si l'accès est déjà accordé ; ne demande rien à l'utilisateur.
  Future<bool> hasAccess() async => true;

  /// Ouvre les réglages de l'application (accès refusé définitivement).
  Future<void> openSettings() async {}
}

/// macOS et Windows : dossier au choix, `~/Music` proposé.
class DesktopLibraryLocation extends LibraryLocation {
  const DesktopLibraryLocation();

  @override
  bool get canChooseFolder => true;

  /// Dans le sandbox macOS, `HOME` désigne le conteneur de l'application,
  /// dont le lien `Music` pointe vers le vrai `~/Music`.
  @override
  String? suggestedRoot() {
    final home = Platform.isWindows
        ? Platform.environment['USERPROFILE']
        : Platform.environment['HOME'];
    if (home == null) return null;
    final music = Directory(p.join(home, 'Music'));
    if (!music.existsSync()) return null;
    try {
      return music.resolveSymbolicLinksSync();
    } on FileSystemException {
      return music.path;
    }
  }
}

/// iOS : le dossier Documents de l'application, visible dans l'app Fichiers
/// (« Sur mon iPhone › Sonerezh ») et dans le Finder. Son chemin absolu
/// change à chaque mise à jour : il est recalculé à chaque lancement.
class IosLibraryLocation extends LibraryLocation {
  const IosLibraryLocation();

  @override
  Future<String?> fixedRoot() async =>
      (await getApplicationDocumentsDirectory()).path;
}

/// Android : le dossier public Musique, lu avec l'autorisation « Musique et
/// audio ». Le sélecteur de dossier Android renvoie une URI `content://`,
/// inutilisable par `dart:io` : pas de choix de dossier pour l'instant.
class AndroidLibraryLocation extends LibraryLocation {
  const AndroidLibraryLocation();

  /// Dossier Musique du stockage partagé de l'utilisateur Android courant,
  /// imposé : file_selector n'y donne qu'une URI content://, inutilisable
  /// par dart:io. L'utilisateur n'est pas toujours le 0 : profil secondaire
  /// d'un téléphone, conducteur (10) d'Android Automotive.
  @override
  Future<String?> fixedRoot() async =>
      musicDirectoryOf((await getExternalStorageDirectory())?.path);

  /// Déduit `<stockage partagé>/Music` du dossier propre à l'appli
  /// (`/storage/emulated/<utilisateur>/Android/data/<appli>/files`).
  static String musicDirectoryOf(String? appExternalDirectory) {
    const fallback = '/storage/emulated/0';
    final path = appExternalDirectory;
    final i = path?.indexOf('/Android/') ?? -1;
    return p.join(i > 0 ? path!.substring(0, i) : fallback, 'Music');
  }

  // Une autorisation absente du manifeste pour la version d'Android
  // (storage depuis Android 13, audio avant) revient « refusée » : seule
  // l'autre compte.
  static const _permissions = [Permission.audio, Permission.storage];

  @override
  Future<bool> hasAccess() async {
    for (final permission in _permissions) {
      if (await permission.isGranted || await permission.isLimited) return true;
    }
    return false;
  }

  @override
  Future<AccessStatus> ensureAccess() async {
    // READ_MEDIA_AUDIO depuis Android 13, READ_EXTERNAL_STORAGE avant.
    final statuses = await _permissions.request();
    if (statuses.values.any((s) => s.isGranted || s.isLimited)) {
      return AccessStatus.granted;
    }
    if (statuses.values.any((s) => s.isPermanentlyDenied)) {
      return AccessStatus.permanentlyDenied;
    }
    return AccessStatus.denied;
  }

  @override
  Future<void> openSettings() => openAppSettings();
}
