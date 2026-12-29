# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## État du dépôt

Seule partie existante : l'application Flutter dans `flutter/`. Étapes 1
(socle : tags, catalogue, analyse locale), 2 (lecture locale, interface
ordinateur) et 3 (interface téléphone, lecture en arrière-plan sur iPhone et
Android) faites. Pas encore de Navidrome, de mode hors ligne, d'Android Auto,
de CarPlay ni de lecture sous Windows (`just_audio` et `audio_service` n'y ont
pas d'implémentation : le gestionnaire audio y tourne sans `AudioService.init`).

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
```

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
  affiché « Genre inconnu », « Compositeur inconnu », « Artiste inconnu ».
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
  (imposé, rempli via Finder/Fichiers) ; Android = `/storage/emulated/0/Music`
  après autorisation (`permission_handler`).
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
  `track_groups.dart` pour le regroupement par album commun aux deux ; `strings.dart` regroupe tous les textes français (à traduire
  plus tard) ; pochettes lues à la demande dans les tags (`ArtworkCache`).
- macOS sandbox : entitlements `assets.music.read-only` (accès permanent à
  `~/Music`, pas de signet nécessaire) et `files.user-selected.read-only`
  (dossier choisi ailleurs : accès pour la session seulement, signets
  sécurisés à ajouter). La base drift est dans Application Support
  (`~/Library/Containers/io.archoad.sonerezh/Data/Library/Application Support/`
  sur macOS), jamais dans Documents (visible dans l'app Fichiers sur iOS).
- Configuration native de la lecture en arrière-plan : service et récepteur
  `audio_service` dans `AndroidManifest.xml`, `MainActivity : AudioServiceActivity`,
  `compileSdk = 37` (exigé par `permission_handler`) ; iOS `Info.plist` :
  `UIBackgroundModes` audio, `UIFileSharingEnabled`,
  `LSSupportsOpeningDocumentsInPlace`. Signature iOS : équipe `5M3CVT3B66`,
  automatique.

Règles métier codées dans le catalogue :

- Artiste = **interprète** = artiste de l'album (TPE2), à défaut TPE1 (colonne
  `browseArtist`). Dans la bibliothèque de l'utilisateur, TPE1 contient le
  compositeur.
- Album = titre (TALB) + artiste. Compilation (TCMP = 1) = titre seul ; elle
  apparaît sous l'entrée `CompilationsArtist` en tête de la colonne Artistes,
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
