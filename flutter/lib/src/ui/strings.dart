import '../catalog/catalog_database.dart';

/// Textes de l'interface (français), regroupés pour une traduction ultérieure.
abstract final class S {
  static const appName = 'Sonerezh';

  static const genres = 'Genres';
  static const composers = 'Compositeurs';
  static const artists = 'Interprètes';
  static const albums = 'Albums';
  static const compilations = 'Compilations';

  static const unknownGenre = 'Genre inconnu';
  static const unknownComposer = 'Compositeur inconnu';
  static const unknownArtist = 'Interprète inconnu';
  static const unknownAlbum = 'Album inconnu';
  static const untitled = 'Sans titre';

  static const chooseFolder = 'Choisir un dossier…';
  static const rescan = 'Analyser à nouveau';
  static const navidrome = 'Navidrome';
  static const useNavidrome = 'Se connecter à Navidrome';
  static const navidromeIntro =
      'Indique l’adresse de ton serveur Navidrome, ton identifiant et ton mot '
      'de passe. Sonerezh s’en sert une seule fois pour créer une clé d’API '
      'propre à cet appareil ; ton mot de passe n’est pas conservé.';
  static const navidromeApiKeyIntro =
      'Colle une clé d’API créée dans l’interface web de Navidrome '
      '(menu Lecteurs).';
  static const navidromeServer = 'Serveur';
  static const navidromeServerHint = 'https://music.example.com';
  static const navidromeUsername = 'Identifiant';
  static const navidromePassword = 'Mot de passe';
  static const navidromeApiKey = 'Clé d’API';
  static const navidromeUseApiKey = 'J’ai déjà une clé d’API';
  static const navidromeUsePassword = 'Me connecter avec mon mot de passe';
  static const navidromeConnect = 'Se connecter';
  static const navidromeSync = 'Synchroniser';
  static const navidromeDisconnect = 'Se déconnecter';
  static const navidromeDisconnectTitle = 'Se déconnecter de Navidrome ?';
  static const navidromeDisconnectBody =
      'La clé est effacée de l’appareil et les morceaux du serveur quittent '
      'la bibliothèque. Les téléchargements Navidrome seront supprimés. '
      'Tes MP3 locaux sont conservés. La clé '
      'reste valable sur le serveur tant que tu ne supprimes pas le lecteur '
      'dans Navidrome.';
  static const navidromeKeyRejected =
      'Navidrome a refusé la clé d’API de cet appareil (lecteur supprimé ou '
      'clé révoquée). Reconnecte-toi pour retrouver tes morceaux.';
  static const navidromeReconnect = 'Se reconnecter';
  static const navidromeNotSynced = 'Pas encore synchronisé';
  static const navidromeStorageLocked =
      'Lecture du stockage sécurisé impossible. Réessaie après '
      'déverrouillage.';
  static const navidromeKeyNotSaved =
      'Impossible de conserver la clé sur cet appareil.';
  static const navidromeChangeServer =
      'Déconnecte le serveur actuel avant d’en changer.';
  static String navidromeRemovalsPending(int count) =>
      'Navidrome n’annonce plus $count morceaux. Les nouveautés sont '
      'ajoutées ; les retraits attendent ta confirmation.';
  static const navidromeInvalidMetadata =
      'Métadonnées Navidrome invalides. Catalogue conservé.';
  static const navidromeLoadFailed =
      'Lecture des réglages Navidrome impossible.';
  static const navidromeSyncFailed =
      'Impossible de synchroniser la bibliothèque.';
  static const navidromeDisconnectFailed = 'Déconnexion incomplète. Réessaie.';
  static const navidromeReviewRemovals = 'Examiner les suppressions';
  static const navidromeRemovalsTitle = 'Confirmer la mise à jour ?';
  static String navidromeRemovalsBody(int count) =>
      '$count morceaux ne sont plus annoncés par Navidrome. Les retirer du '
      'catalogue et effacer leurs copies téléchargées sur cet appareil ?';
  static String navidromeSyncing(int count) =>
      'Synchronisation… $count morceaux';
  static String navidromeSynced(int songs, int albums) =>
      '$songs morceaux, $albums albums';
  static const cancel = 'Annuler';
  static const offline = 'Hors ligne';
  static const emptyOffline =
      'Le mode hors ligne n’affiche que la musique de l’appareil et les albums '
      'téléchargés. Télécharge des albums depuis leur page, ou repasse en '
      'ligne.';
  static const offlineMode = 'Mode hors ligne';
  static const offlineStorageUnavailable =
      'Stockage des téléchargements inaccessible.';
  static const offlineRemoveFailed =
      'Suppression incomplète. Vérifie le stockage de l’appareil.';
  static const offlineSaveFailed =
      'Impossible d’enregistrer le téléchargement. Vérifie le stockage de '
      'l’appareil.';
  static const downloadInterrupted = 'Téléchargement interrompu.';
  static const downloadIncomplete = 'Fichier reçu incomplet.';
  static const trackUnavailable = 'Ce morceau est indisponible.';
  static const playbackFailed =
      'Lecture impossible. Vérifie le fichier ou la connexion.';
  static const offlineModeDetail =
      'N’affiche que la musique de l’appareil et les albums téléchargés, sans '
      'aucun appel au serveur.';
  static String download(int bytes) =>
      bytes > 0 ? 'Télécharger (${fileSize(bytes)})' : 'Télécharger';
  static const downloaded = 'Téléchargé';
  static const removeDownload = 'Retirer de l’appareil';
  static String downloadingTracks(int done, int total) =>
      'Téléchargement… $done/$total';
  static const removeAllDownloads = 'Supprimer les téléchargements';
  static const removeAllDownloadsBody =
      'Les morceaux téléchargés sont effacés de l’appareil ; ils restent '
      'disponibles en ligne sur Navidrome.';
  static const delete = 'Supprimer';
  static String offlineUsage(int files, int bytes) => files == 0
      ? 'Aucun morceau téléchargé'
      : '$files morceaux téléchargés, ${fileSize(bytes)}';

  /// « 312 Mo », « 1,4 Go ».
  static String fileSize(int bytes) {
    const mb = 1000 * 1000;
    if (bytes < 1000 * mb) return '${(bytes / mb).round()} Mo';
    final gb = (bytes / (1000 * mb)).toStringAsFixed(1).replaceAll('.', ',');
    return '$gb Go';
  }

  static const show = 'Afficher';
  static const hide = 'Masquer';
  static const welcomeTitle = 'Bienvenue dans Sonerezh';
  static const welcomeBody =
      'Choisis le dossier qui contient ta musique. Seuls les tags des '
      'fichiers MP3 sont utilisés pour classer les morceaux.';
  static String useFolder(String path) => 'Utiliser $path';
  static const folderUnreadable =
      'Le dossier de musique n’est plus accessible. Choisis-le à nouveau.';
  static String scanning(int count) => 'Analyse… $count fichiers';
  static String scanFailures(int count) =>
      count == 1 ? '1 fichier illisible' : '$count fichiers illisibles';
  static const nothingPlaying = 'Aucune lecture';
  static const play = 'Lecture';
  static const pause = 'Pause';
  static String playItem(String name) => 'Lire $name';
  static String shuffleAlbums(String name) =>
      'Lire $name, albums dans un ordre aléatoire';
  static String shuffleTracks(String name) =>
      'Lire $name dans un ordre aléatoire';
  static const playSelection = 'Lire la sélection';
  static const shuffleSelection =
      'Lire la sélection, albums dans un ordre aléatoire';
  static const queue = 'Liste de lecture';
  static const close = 'Fermer';
  static const search = 'Rechercher';
  static const searchHintGenres = 'Genre, compositeur, interprète…';
  static const searchHintComposers = 'Compositeur, interprète, album…';
  static const searchHintArtists = 'Interprète, album, morceau';
  static const searchHintAlbums = 'Album, morceau';

  /// « Dans Guitare › Bach » ; `null` pour toute la bibliothèque.
  static String? searchScope(BrowseFilter filter) {
    final path = _path(filter);
    return path.isEmpty ? null : 'Dans $path';
  }

  /// « Guitare › Bach », ou « Toute la bibliothèque ».
  static String selection(BrowseFilter filter) {
    final path = _path(filter);
    return path.isEmpty ? 'Toute la bibliothèque' : path;
  }

  static String _path(BrowseFilter filter) {
    final parts = [
      if (filter.genre case final value?) genre(value),
      if (filter.composer case final value?) composer(value),
      if (filter.artist case final value?) artist(value),
    ];
    return parts.join(' › ');
  }

  static const clear = 'Effacer';
  static const noResults = 'Aucun résultat';
  static const showAsList = 'Afficher en liste';
  static const showAsCards = 'Afficher en cartes';
  static const sort = 'Trier';
  static const sortAscending = 'Nom, de A à Z';
  static const sortDescending = 'Nom, de Z à A';
  static const tracks = 'Morceaux';
  static const allComposersTitle = 'Tous les compositeurs';
  static const allArtistsTitle = 'Tous les interprètes';
  static const allAlbumsTitle = 'Tous les albums';
  static const accessDeniedTitle = 'Accès à la musique refusé';
  static const accessDeniedBody =
      'Sonerezh a besoin de l’autorisation « Musique et audio » pour lire '
      'les fichiers MP3 du téléphone.';
  static const accessDeniedSettings =
      'L’autorisation a été refusée définitivement : active-la dans les '
      'réglages de l’application.';
  static const grantAccess = 'Autoriser l’accès';
  static const openSettings = 'Ouvrir les réglages';
  static const emptyServer =
      'Aucun morceau disponible sur Navidrome. Vérifie le serveur ou relance la synchronisation.';
  static const emptyLibraryTitle = 'Aucun morceau';
  static const emptyIos =
      'Copie tes fichiers MP3 dans Sonerezh : depuis un Mac, dans le Finder, '
      'sélectionne ton iPhone puis Fichiers › Sonerezh ; ou, sur l’iPhone, '
      'avec l’app Fichiers dans Sur mon iPhone › Sonerezh. La bibliothèque '
      'se met à jour au retour dans l’application.';
  static String emptyFolder(String path) => 'Aucun fichier MP3 dans $path.';
  static const emptySelection = 'Aucun morceau';

  static String allGenres(int n) => 'Tous ($n ${n > 1 ? 'genres' : 'genre'})';
  static String allComposers(int n) =>
      'Tous ($n ${n > 1 ? 'compositeurs' : 'compositeur'})';
  static String allArtists(int n) =>
      'Tous ($n ${n > 1 ? 'interprètes' : 'interprète'})';
  static String allAlbums(int n) => 'Tous ($n ${n > 1 ? 'albums' : 'album'})';
  static String albumCount(int n) => n > 1 ? '$n albums' : '$n album';
  static String trackCount(int n) => n > 1 ? '$n morceaux' : '$n morceau';

  /// Durée d'un morceau : « 4:38 », « 1:02:05 ».
  static String trackDuration(int? ms) {
    if (ms == null) return '';
    final s = (ms / 1000).round();
    final sec = (s % 60).toString().padLeft(2, '0');
    if (s >= 3600) {
      final m = ((s % 3600) ~/ 60).toString().padLeft(2, '0');
      return '${s ~/ 3600}:$m:$sec';
    }
    return '${s ~/ 60}:$sec';
  }

  /// Durée d'un album : « 52 min », « 1 h 12 min ».
  static String albumDuration(int ms) {
    final minutes = (ms / 60000).round();
    if (minutes < 60) return '$minutes min';
    final m = minutes % 60;
    return m == 0 ? '${minutes ~/ 60} h' : '${minutes ~/ 60} h $m min';
  }

  /// « MP3 320kbps » ; `null` si ni le format ni le débit ne sont connus.
  static String? audioFormat(String? format, int? bitrateKbps) {
    final parts = [
      if (format != null && format.isNotEmpty) format.toUpperCase(),
      if (bitrateKbps != null) '${bitrateKbps}kbps',
    ];
    return parts.isEmpty ? null : parts.join(' ');
  }

  /// « 10 morceaux, 52 min ».
  static String albumSummary(int count, int? ms) => ms == null || ms == 0
      ? trackCount(count)
      : '${trackCount(count)}, ${albumDuration(ms)}';

  static String genre(String value) =>
      value == unknownTagValue ? unknownGenre : value;
  static String composer(String value) =>
      value == unknownTagValue ? unknownComposer : value;
  static String artist(ArtistFacet facet) => switch (facet) {
    CompilationsArtist() => compilations,
    NamedArtist(:final name) => name == unknownTagValue ? unknownArtist : name,
  };
  static String album(String? value) =>
      value == null || value.isEmpty ? unknownAlbum : value;
}
