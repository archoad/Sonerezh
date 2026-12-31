# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## État du dépôt

Seule partie existante : l'application Flutter dans `flutter/`. Étapes 1
(socle : tags, catalogue, analyse locale), 2 (lecture locale, interface
ordinateur) et 3 (interface téléphone, lecture en arrière-plan sur iPhone et
Android), 4 (Navidrome), 5 (hors ligne) et 7 (CarPlay, validée en voiture)
faites ; étape 6 (Android Auto, validée sur l'émulateur Android Automotive)
codée, essai en voiture à faire ; étape 8 (Windows) codée,
non essayée. Sous Windows, `just_audio_windows` (WinRT MediaPlayer) lit et
`audio_service_win` alimente les contrôles multimédia du système (SMTC) via
le même `AudioService.init`. Windows ne se compile pas depuis macOS : job
`windows` de `.github/workflows/flutter_ci.yml` (artefact
`sonerezh-windows`), à côté du job Linux formatage/analyse/tests.

Objectif, contraintes et décisions du projet : page
`~/Documents/Projects/zensical/docs/projects/sonerezh.md` de la base Zensical
(source de vérité, à lire avant toute évolution fonctionnelle).

## Application Flutter (`flutter/`)

Toutes les commandes se lancent depuis `flutter/`.

```bash
flutter pub get                          # dépendances
flutter run -d macos                     # lancer (aussi : ios, android, windows)
flutter analyze                          # analyse statique (flutter_lints)
flutter test                             # tous les tests
flutter test test/<fichier>_test.dart    # un seul fichier de test
flutter test --plain-name "<nom>"        # un seul test par nom
dart format <fichiers modifiés>          # formatage ciblé
dart run build_runner build              # régénère catalog_database.g.dart (drift)
dart run flutter_launcher_icons          # régénère les icônes de toutes les plateformes
```

Icône : sources dans `flutter/assets/icon/` (`sonerezh.svg` original de
l'utilisateur, fond `#08275e`, symbole `#f6cd65` ; `sonerezh.png` pleine page ;
`sonerezh_foreground.png` symbole seul à 640 px de haut pour l'icône adaptative
Android ; `sonerezh_macos.png` carré arrondi de la grille Apple), configuration
dans `flutter_launcher_icons.yaml`. Après génération, annuler la modification
que l'outil fait à tort dans `ios/Runner.xcodeproj/project.pbxproj`
(`ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` doit rester à
`YES`). L'icône de notification Android `drawable-*/ic_stat_sonerezh.png`
(silhouette blanche) est produite à part depuis le SVG. Écran de démarrage
iOS (`ios/Runner/Assets.xcassets/LaunchImage.imageset`) : symbole de
`sonerezh_foreground.png` réduit à 160/320/480 px (`sips -z`) sur le fond
`#08275e` de `LaunchScreen.storyboard`, comme l'écran Android 12+ (icône
adaptative sur `ic_launcher_background`).

Relancer `build_runner` après toute modification des tables ou de
`@DriftDatabase` dans `lib/src/catalog/catalog_database.dart` ; le fichier
`.g.dart` généré n'est pas à éditer à la main.

## Architecture (`flutter/lib/src/`)

Principe : un **catalogue SQLite unique** alimenté par plusieurs sources
(fichiers locaux aujourd'hui, Navidrome ensuite). L'interface et, plus tard,
Android Auto et CarPlay ne lisent que ce catalogue.

- `tags/` : lecteur ID3 en Dart pur (`Id3Reader`, v2.2/2.3/2.4 + repli ID3v1),
  produit un `TrackTags`. Règle du projet : **toute information affichée vient
  des tags**, jamais des noms de fichiers ou de dossiers.
- `catalog/` : base drift. Table `tracks` (identifiée par `source` +
  `sourceId`) et tables de liaison `track_genres` et `track_composers` (tags
  multivalués). Un tag absent est stocké `unknownTagValue` (chaîne vide),
  affiché « Genre inconnu », « Compositeur inconnu », « Interprète inconnu ».
  Navigation sur le modèle du navigateur en colonnes de Musique/iTunes :
  `genres()` → `composers(genre:)` → `artists(genre:, composer:)` →
  `albums(…, artist:)` → `tracksFor(BrowseFilter)`. Chaque paramètre `null`
  vaut « Tous » ; chaque colonne est filtrée par les sélections des colonnes
  précédentes.
- `library/` : `LocalLibraryScanner`, analyse incrémentale (taille + date à la
  seconde), lecture des tags et de la durée MP3 (`TrackFileReader`,
  `mp3_duration.dart`) dans un isolat, écriture par paquets de 200 ;
  `sourceId` = chemin relatif à la racine avec des « / ». `LibraryLocation`
  par plateforme : ordinateur = dossier choisi ; iOS = Documents de l'appli
  (imposé, rempli via Finder/Fichiers) ; Android = dossier `Music` du stockage
  partagé de l'utilisateur courant (`/storage/emulated/<n>/Music`, déduit de
  `getExternalStorageDirectory`) après autorisation (`permission_handler`).
- `navidrome/` : `SubsonicClient` (authentification **par clé d'API seule**,
  extension OpenSubsonic `apiKeyAuthentication` : jamais de `u`, de mot de
  passe ni de jeton `t`/`s` ; HTTPS obligatoire ; la clé ne doit apparaître
  dans aucun journal ni message), `NavidromeAccount` (écran de connexion :
  serveur, identifiant, mot de passe, échangés **une fois** contre une clé
  par l'API native de Navidrome 0.65 : `POST /auth/login` → jeton, clé
  `nds_` + 22 caractères tirée sur l'appareil, `POST /api/player` avec
  `X-ND-Authorization: Bearer` → lecteur « Sonerezh (iPhone) » portant la
  clé ; vérifiée par `ping`, lecteur supprimé si elle est refusée ; mot de
  passe jamais conservé ; une clé existante reste acceptée ; clé refusée
  pendant une synchronisation → `keyRejected`, reconnexion proposée ; à la
  première exécution (`app.installed` absent des préférences) sans morceau
  Navidrome au catalogue, la clé trouvée vient d'une installation
  précédente, car le trousseau iOS survit à la suppression de l'appli, et
  est oubliée), `NavidromeSync` (pages `getAlbumList2` pour
  le drapeau de compilation, puis `search3` vide pour les morceaux ;
  métadonnées OpenSubsonic, valeurs « [Unknown …] » de Navidrome traitées
  comme absentes, `track`/`discNumber` à 0 = absents ; page mal formée =
  échec sans rien écrire, doublons ignorés ; toutes les pages lues
  d'abord, puis une seule transaction annulée si le client est fermé ; si
  le serveur annonce moins de la moitié des morceaux connus et que les
  retraits dépassent 10 ou touchent des copies téléchargées, ajouts écrits
  et retraits suspendus par `RemovalConfirmation`, confirmés depuis la page
  Navidrome par `confirmRemovals`), `NavidromeController`
  (serveur et clé dans `flutter_secure_storage`, trousseau classique sous
  macOS ; changer de serveur exige de déconnecter le précédent ;
  `disconnect` vide la file des morceaux Navidrome par `onSessionEnding`,
  supprime les téléchargements, puis le catalogue et la clé ; `client`
  vaut `null` hors ligne, pendant la déconnexion ou si la clé est refusée).
  Messages d'erreur génériques : ni ceux de `ClientException`, ni ceux du
  serveur, ni ceux du lecteur natif ne sont recopiés (ils peuvent contenir
  l'URL, donc la clé).
- `offline/offline_controller.dart` : téléchargements Navidrome (un à la fois,
  fichier `.part` renommé à la fin, extension d'après le `content-type`,
  pochette dans `offline/art/`), dans `Application Support/offline`, exclu de
  la sauvegarde iCloud par le canal `io.archoad.sonerezh/storage`
  (`AppDelegate.swift`) ; si l'exclusion échoue, les téléchargements
  s'arrêtent. Nom de fichier unique `track-<id>-<horodatage>`, taille reçue
  vérifiée, rattachement par `attachDownload` seulement si le morceau n'a
  pas changé entre-temps ; au chargement, les copies absentes du disque
  (restauration) sont oubliées. Colonne `offlineFile` (base v4). Mode hors ligne
  (`offline.enabled` dans les préférences) : `catalog.streamingHidden` ne
  laisse visibles que le local et le téléchargé, et rien n'appelle le
  serveur.
- `library/track_locator.dart` : adresse du son (fichier ou flux Navidrome)
  et chargement des pochettes par référence `local:<chemin relatif>` ou
  `navidrome:<coverArt>` (`artworkRefOf`). `MediaItem.id` vaut
  `<source>:<sourceId>`, jamais une URL (elle contient la clé).
  `audioUri(verify:)` ne contrôle le disque que pour le morceau de départ
  d'une file (`PlayerController.playQueue`) : un autre fichier absent est
  signalé par `errorStream` quand vient son tour. Passage hors ligne ou fin
  de session : `PlayerController.clearRemote` vide la file si elle contient
  des flux (ou des morceaux Navidrome), une file locale reste intacte.
  Analyse locale : un dossier ou un fichier illisible garde ses morceaux
  au catalogue mais les masque (`catalog.unavailableLocalIds`) ; dossier
  racine inaccessible → `catalog.localAvailable` faux, local masqué sans
  rien effacer.
- `car/media_library.dart` : arborescence d'Android Auto servie par le
  `MediaBrowserService` d'`audio_service` (`getChildren`, `playFromMediaId`,
  `search`, `playFromSearch` de `SonerezhAudioHandler`). Racine : onglets
  Genres, Compositeurs, Interprètes, qui entrent dans la chaîne du navigateur ;
  identifiants de nœud = URI relatives (`albums?g=…&c=…&a=n:…`). Toucher un
  morceau joue sa sélection à partir de lui. Pochettes servies au système
  par `ArtworkProvider.kt` (`content://io.archoad.sonerezh.artwork/<clé>.img`,
  lecture seule de `cache/artwork/`) : ni Android Auto ni l'écran « En cours
  de lecture » ne lisent les fichiers privés. Manifeste :
  `com.google.android.gms.car.application` → `res/xml/automotive_app_desc.xml`.
  Test sans voiture : émulateur Android Automotive (Android Auto téléphone
  n'existe pas en x86_64), utilisateur conducteur 10, lecteur ouvert par
  `am start --user 10 -a android.car.intent.action.MEDIA_TEMPLATE --es
  android.car.intent.extra.MEDIA_COMPONENT
  io.archoad.sonerezh/com.ryanheise.audioservice.AudioService`.
- CarPlay (`ios/Runner/CarPlay.swift` + `car/carplay_bridge.dart`) : scène
  `CPTemplateApplicationScene` déclarée dans `Info.plist`, onglets
  `CPTabBarTemplate` (Genres, Compositeurs ; pas d'Interprètes) →
  `CPListTemplate`, contenu demandé par le canal `io.archoad.sonerezh/carplay`
  (méthode `sections` ; Swift attend `ready` de Dart) à une `MediaLibrary`
  `withArtists: false` : compositeur → albums, une section par album
  (en-tête = album et pochette, lignes = morceaux, `albumGroups`). CarPlay
  limite la profondeur d'une appli audio (cinq écrans avec la racine) et
  l'arrête au-delà (`clientExceededHierarchyDepthLimit`, vu en voiture, pas
  dans le simulateur) : au plus quatre écrans au-dessus des onglets, « À
  l'écoute » compris. Toucher un morceau ouvre `CPNowPlayingTemplate`
  **puis** lance la lecture sans attendre Dart (l'ordre inverse plantait,
  SIGSEGV). Clé Navidrome au trousseau iOS en `first_unlock_this_device`
  (migration des anciens éléments, attente du déverrouillage sinon) et
  chargée sans bloquer le démarrage : CarPlay lance l'appli téléphone
  verrouillé. Moteur Flutter
  **partagé** créé dans `AppDelegate.swift` (`sharedEngine`), écran du
  téléphone branché dessus par `SceneDelegate.swift` (pas de storyboard de
  scène) : CarPlay peut démarrer l'appli sans son interface. Droit
  `com.apple.developer.carplay-audio` (`Runner.entitlements`, accordé par
  Apple) : la signature automatique ne sait pas l'inclure, donc les
  compilations iPhone (`[sdk=iphoneos*]`) sont signées à la main avec le
  profil de développement « Sonerezh CarPlay Dev » (expire le 29 décembre
  2027) ; le simulateur reste en signature automatique. App Store :
  `flutter build ipa --export-options-plist=ios/ExportOptions.plist`
  re-signe l'archive avec « Apple Distribution » et le profil « Sonerezh App
  Store » (même droit, expire le 3 septembre 2027 avec le certificat) ;
  `ITSAppUsesNonExemptEncryption` à faux dans `Info.plist` et manifeste
  `Runner/PrivacyInfo.xcprivacy` (dates de fichiers C617.1, préférences
  CA92.1). Test sans
  voiture : Simulator → I/O → External Displays → CarPlay.
- `util/natural_sort.dart` : `compareNatural`, tri sans casse ni accents, avec
  les nombres comparés par leur valeur. Tous les tris d'affichage passent par
  lui, côté Dart et pas en SQL.
- Couche applicative sans paquet de gestion d'état : des `ChangeNotifier`
  (`LibraryController` : dossier mémorisé par `SharedPreferencesAsync` sous
  `library.root`, analyses ; `BrowserController` : sélections des colonnes,
  une génération par requête pour ignorer les réponses périmées ;
  `PlayerController` : file confiée à `SonerezhAudioHandler`
  (`player/audio_handler.dart`, `audio_service` + `just_audio`)) exposés par
  l'`InheritedWidget` `AppScope` et écoutés avec `ListenableBuilder`.
- `ui/` : `library_page.dart` (états accueil / accès refusé / bibliothèque
  vide, puis `phone/` sous 700 px de large, sinon `desktop/` en colonnes) ;
  `track_groups.dart` pour le regroupement par album commun aux deux ;
  pages Genres, Compositeurs, Interprètes et Albums du téléphone (`phone/browse_page.dart`,
  commune) : liste ou cartes, tri, lecture d'une entrée (préférences
  `genres.cards`, `genres.descending`, idem `composers.`,
  `artists.` et `albums.`), icônes dessinées
  en code d'après les mots du genre, buste pour les compositeurs, chef
  d'orchestre pour les interprètes, disques pour les compilations
  (`widgets/genre_icon.dart`), pochette pour les albums ; recherche limitée à
  la page ouverte (`phone/search_page.dart` : son niveau et les suivants, dans
  sa sélection `BrowseFilter` ; un résultat ouvert change la sélection du
  navigateur, `_openSearch` rétablit celle de la page au retour) ; le `Navigator` imbriqué garde ses pages
  telles que construites : ce qui change doit écouter son contrôleur ;
  rebond iOS sur Android par `ScrollConfiguration` ;
  page d'album du téléphone : fond sombre tiré de la couleur dominante de
  la pochette (`artwork_color.dart`), pochette pleine largeur fondue dans
  ce fond, dessinée derrière la liste (agrandie et collée en haut quand on
  tire vers le bas, rebond iOS aussi sur Android),
  ligne durée · morceaux · téléchargement · lecture, titres défilants
  (`widgets/marquee_text.dart`), compositeur et format (« MP3 320kbps » :
  colonnes `format` et `bitrateKbps`, base v5, mesurées sur les frames MP3
  en local, `suffix` et `bitRate` de Navidrome) ; `strings.dart` regroupe tous les textes français (à traduire
  plus tard) ; pochettes lues à la demande dans les tags (`ArtworkCache`).
- Thème (`ui/theme.dart`) : beige grisé `#B1A88B` partout (surimpression
  et ligne choisie `#A29774`), sans variante sombre du
  système, texte et icônes bleu nuit ; la variante sombre de
  `sonerezhTheme` ne sert qu'à la page d'album du téléphone.
  `widgets/page_backdrop.dart` : dessin de la page en surimpression
  (`emblemOf(BrowseFilter)`, `null` = symbole de Sonerezh), aussi derrière
  chaque colonne et la liste de l'affichage large.
  Bandeau du lecteur (`playerBar`, `#CAC3B0`) plus clair que le fond.
  `widgets/play_button.dart` : boutons ronds en aplat beige foncé
  `#857A5A`, cerclés de `#615A42`, icône beige du fond (`RoundButton`) et
  `PlayTracksButton` avec son `PlayOrder` (`shuffledAlbums` mélange les
  albums en gardant l'ordre de leurs morceaux, `shuffledTracks` mélange les
  morceaux). `widgets/queue_sheet.dart` : liste de lecture en cours.
- Démarrage : `ui/splash_screen.dart` prolonge l'écran natif jusqu'à la fin
  de l'analyse et de la synchronisation, 10 s au plus (`_startupLimit` dans
  `main.dart`), puis elles continuent en arrière-plan. Sous iOS,
  `SceneDelegate` appelle `loadDefaultSplashScreenView()` : avec un moteur
  partagé, l'écran natif ne reste pas tout seul jusqu'à la première image.
- macOS sandbox : entitlements `assets.music.read-only` (accès permanent à
  `~/Music`, pas de signet nécessaire) et `files.user-selected.read-only`
  (dossier choisi ailleurs : accès pour la session seulement, signets
  sécurisés à ajouter). La base drift est dans Application Support
  (`~/Library/Containers/io.archoad.sonerezh/Data/Library/Application Support/io.archoad.sonerezh/`
  sur macOS), jamais dans Documents (visible dans l'app Fichiers sur iOS).
- Configuration native de la lecture en arrière-plan : service et récepteur
  `audio_service` dans `AndroidManifest.xml`, `MainActivity : AudioServiceActivity`,
  `compileSdk = 37` (exigé par `permission_handler`) ; iOS `Info.plist` :
  `UIBackgroundModes` audio, `UIFileSharingEnabled`,
  `LSSupportsOpeningDocumentsInPlace`. Signature iOS : équipe `5M3CVT3B66`,
  automatique.

Règles métier codées dans le catalogue :

- Un morceau Navidrome dont la clé `matchKey` (album + titre sans casse) existe
  aussi en local est masqué partout (clause de `_where`) : la copie locale
  l'emporte.

- L'interface dit « Interprète », jamais « Artiste » (le code garde
  `artist`). Interprète = artiste de l'album (TPE2), à défaut TPE1 (colonne
  `browseArtist`). Dans la bibliothèque de l'utilisateur, TPE1 contient le
  compositeur.
- Album = titre (TALB) + artiste. Compilation (TCMP = 1) = titre seul ; elle
  apparaît sous l'entrée `CompilationsArtist` en tête de la colonne Interprètes,
  mais ses compositeurs figurent normalement dans la colonne Compositeurs.
- Ordre des pistes : TPOS, TRCK, puis ordre naturel du titre. La bibliothèque
  de l'utilisateur n'a **aucun** TRCK/TPOS : l'ordre repose sur les titres
  (« BWV 1064 - … - 1 - Allegro »).
- Tri des compositeurs : clé TSOC si présente, sinon le nom complet tel que
  tagué (« Albert Alain » sous A), comme iTunes.

Les tests construisent des tags synthétiques avec
`test/support/id3_tag_builder.dart` ; ne pas ajouter de vrais MP3 au dépôt.

Validation minimale avant de considérer un changement terminé (décision TD-162
de la base Zensical) : `flutter analyze`, `flutter test` et `dart format` sur les
fichiers modifiés.

## Points d'attention

- Le code importe `package:material_ui/material_ui.dart` (dépendance
  `material_ui` dans `pubspec.yaml`) et non `package:flutter/material.dart` :
  garder cette convention pour les widgets Material.
- SDK Dart `^3.14.4` ; base de données : drift 2.36 (`drift_flutter` pour
  l'ouverture sur chaque plateforme, `NativeDatabase.memory()` dans les tests).
- Plateformes ciblées : Android, iOS, macOS, Windows (pas de web ni de Linux).
- Identifiant d'application `io.archoad.sonerezh` sur toutes les plateformes
  (Android `applicationId` et package Kotlin, bundle iOS/macOS) ; éditeur
  Windows « Archoad ». Ne plus le changer une fois publié.
- `analysis_options.yaml` exclut les dossiers natifs (`android/`, `ios/`,
  `macos/`, `windows/`) et `build/` de l'analyse.
