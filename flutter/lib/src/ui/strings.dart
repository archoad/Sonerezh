import '../catalog/catalog_database.dart';

/// Textes de l'interface (français), regroupés pour une traduction ultérieure.
abstract final class S {
  static const appName = 'Sonerezh';

  static const genres = 'Genres';
  static const composers = 'Compositeurs';
  static const artists = 'Artistes';
  static const albums = 'Albums';
  static const compilations = 'Compilations';

  static const unknownGenre = 'Genre inconnu';
  static const unknownComposer = 'Compositeur inconnu';
  static const unknownArtist = 'Artiste inconnu';
  static const unknownAlbum = 'Album inconnu';
  static const untitled = 'Sans titre';

  static const chooseFolder = 'Choisir un dossier…';
  static const rescan = 'Analyser à nouveau';
  static const navidrome = 'Navidrome';
  static const useNavidrome = 'Se connecter à Navidrome';
  static const navidromeIntro =
      'Sonerezh se connecte à Navidrome avec une clé d’API, révocable à tout '
      'moment : ton mot de passe n’est ni demandé ni conservé. Crée une clé '
      'pour cet appareil dans l’interface web de Navidrome, puis colle-la '
      'ci-dessous.';
  static const navidromeServer = 'Serveur';
  static const navidromeApiKey = 'Clé d’API';
  static const navidromeConnect = 'Se connecter';
  static const navidromeSync = 'Synchroniser';
  static const navidromeDisconnect = 'Se déconnecter';
  static const navidromeDisconnectTitle = 'Se déconnecter de Navidrome ?';
  static const navidromeDisconnectBody =
      'La clé est effacée de l’appareil et les morceaux du serveur quittent '
      'la bibliothèque. Les fichiers locaux ne sont pas touchés.';
  static const navidromeNotSynced = 'Pas encore synchronisé';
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
  static const allGenresTitle = 'Tous les genres';
  static const allComposersTitle = 'Tous les compositeurs';
  static const allArtistsTitle = 'Tous les artistes';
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
      'Tous ($n ${n > 1 ? 'artistes' : 'artiste'})';
  static String allAlbums(int n) => 'Tous ($n ${n > 1 ? 'albums' : 'album'})';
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
