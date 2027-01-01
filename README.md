<p align="center">
  <img src="flutter/assets/icon/sonerezh_macos.png" width="140" alt="Icône de Sonerezh : clé de sol et triskell dorés sur fond bleu nuit">
</p>

<h1 align="center">Sonerezh</h1>

<p align="center">
  Un lecteur de musique pensé pour le classique.<br>
  <em>Sonerezh signifie « musique » en breton.</em>
</p>

<p align="center">
  <a href="https://github.com/archoad/Sonerezh/actions/workflows/flutter_ci.yml"><img src="https://github.com/archoad/Sonerezh/actions/workflows/flutter_ci.yml/badge.svg?branch=main" alt="Flutter CI"></a>
</p>

La plupart des lecteurs classent la musique par artiste et par album. En
classique, on cherche plutôt un genre, puis un compositeur, puis une
interprétation. Sonerezh suit cet ordre :

**Genre → Compositeur → Interprète → Album**

Il lit les fichiers de l'appareil et ceux d'un serveur
[Navidrome](https://www.navidrome.org), réunis dans une seule bibliothèque.

<p align="center">
  <img src="docs/screenshots/genres.png" width="200" alt="Page Genres">
  <img src="docs/screenshots/compositeurs.png" width="200" alt="Compositeurs d'un genre">
  <img src="docs/screenshots/album.png" width="200" alt="Page d'un album">
  <img src="docs/screenshots/lecture.png" width="200" alt="Page de lecture">
</p>

<p align="center"><sub>Captures réalisées avec une bibliothèque fictive.</sub></p>

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Plateformes](#plateformes)
- [Préparer sa bibliothèque](#préparer-sa-bibliothèque)
- [Se connecter à Navidrome](#se-connecter-à-navidrome)
- [Compiler l'application](#compiler-lapplication)
- [Développement](#développement)
- [Vie privée](#vie-privée)
- [Limites connues](#limites-connues)
- [Licence](#licence)

## Fonctionnalités

**Navigation**
- Classement d'après les tags uniquement, jamais d'après les noms de fichiers
  ou de dossiers.
- Pages en liste ou en cartes, tri de A à Z ou de Z à A, réglages mémorisés
  pour chaque page.
- Recherche limitée à la page ouverte : dans un genre, seuls ses compositeurs,
  interprètes, albums et morceaux sont proposés.
- Icône dessinée pour chaque famille d'instruments, choisie d'après le nom du
  genre.
- Compilations regroupées à part, avec leurs compositeurs dans la liste
  générale.

**Lecture**
- Lecture d'un genre, d'un compositeur, d'un interprète ou d'un album en un
  geste.
- Lecture aléatoire **par albums** : l'ordre des albums est mélangé, mais
  chaque œuvre est jouée dans l'ordre de ses mouvements.
- Lecture aléatoire des morceaux d'un album.
- Liste de lecture en cours : toucher un morceau y passe directement.
- Lecture en arrière-plan et commandes du système (écran verrouillé, casque,
  touches multimédia).

**Navidrome et hors ligne**
- Synchronisation du catalogue et lecture en flux dans le format d'origine.
- Téléchargement des albums pour l'écoute hors ligne.
- Mode hors ligne sans aucun appel au serveur.
- Un morceau présent à la fois sur l'appareil et sur le serveur n'apparaît
  qu'une fois ; la copie locale est utilisée.

**En voiture**
- CarPlay : genres, compositeurs, albums et lecture.
- Android Auto : navigation, recherche au clavier et à la voix.

## Plateformes

| Plateforme | Version minimale | Affichage | État |
| --- | --- | --- | --- |
| iPhone | iOS 15 | Téléphone | Testé sur appareil |
| iPad | iPadOS 15 | Colonnes | Testé sur appareil |
| CarPlay | – | Voiture | Validé en voiture |
| Android | Celle de Flutter | Téléphone ou colonnes | Testé sur émulateur |
| Android Auto | – | Voiture | Testé sur émulateur, pas encore en voiture |
| macOS | macOS 12 | Colonnes | Compilé, dernière interface à essayer |
| Windows | – | Colonnes | Compilé par la CI, pas encore essayé sur un PC |

L'affichage en colonnes s'active à partir de 700 px de large.

Sonerezh n'est pas encore publié sur les stores : il faut le compiler. Pour
Windows, chaque exécution réussie de la
[CI](https://github.com/archoad/Sonerezh/actions/workflows/flutter_ci.yml)
fournit une archive `sonerezh-windows`, conservée 14 jours (compte GitHub
nécessaire pour la télécharger).

## Préparer sa bibliothèque

### Où placer les fichiers

Pour la musique locale, Sonerezh lit les fichiers **MP3**.

| Plateforme | Emplacement |
| --- | --- |
| iPhone, iPad | Dossier Sonerezh, rempli depuis le Finder ou l'app Fichiers |
| Android | Dossier `Music` du stockage partagé |
| macOS, Windows | Dossier au choix |

L'analyse est incrémentale : seuls les fichiers nouveaux ou modifiés sont
relus.

### Tags utilisés

Sonerezh lit les tags ID3v2.2, 2.3 et 2.4, et ID3v1 à défaut.

| Information | Tag ID3 | Remarque |
| --- | --- | --- |
| Genre | `TCON` | Plusieurs valeurs possibles |
| Compositeur | `TCOM` | Plusieurs valeurs possibles, tri par `TSOC` s'il existe |
| Interprète | `TPE2` | `TPE1` à défaut |
| Album | `TALB` | |
| Titre | `TIT2` | |
| Disque et piste | `TPOS`, `TRCK` | À défaut, ordre naturel des titres |
| Compilation | `TCMP` | |
| Pochette | `APIC` | |

Un tag absent n'exclut pas le morceau : il est rangé sous « Compositeur
inconnu », « Genre inconnu », etc.

## Se connecter à Navidrome

Il faut un serveur accessible en **HTTPS**. La connexion par mot de passe
demande **Navidrome 0.65** ou plus récent.

1. Ouvre la page Navidrome avec l'icône en forme de nuage.
2. Indique l'adresse du serveur (par exemple `https://music.example.com`), ton
   identifiant et ton mot de passe.
3. Sonerezh crée une clé d'API propre à l'appareil, puis synchronise le
   catalogue.

Le mot de passe sert une seule fois et n'est pas conservé. La clé apparaît dans
Navidrome comme un lecteur nommé d'après l'appareil, « Sonerezh (iPhone) » par
exemple. Supprimer ce lecteur révoque l'accès de l'appareil. Tu peux aussi
saisir une clé d'API existante.

Si le serveur n'annonce plus que moins de la moitié des morceaux connus, et
que les retraits sont nombreux ou touchent des albums téléchargés, Sonerezh
ajoute les nouveautés mais garde les morceaux absents. Vérifie le serveur
avant de choisir **Examiner les suppressions** dans les réglages Navidrome.
Une nouvelle synchronisation vérifie la liste avant de retirer les morceaux
et leurs copies téléchargées. Une réorganisation des dossiers du serveur,
qui change les identifiants sans réduire la bibliothèque, ne demande rien.

Pour changer de serveur, déconnecte le précédent. Cette opération retire ses
téléchargements de l'appareil et vide la file si elle contient des morceaux
Navidrome. Le passage hors ligne interrompt les transferts et vide les files
qui contiennent des flux réseau. Les files entièrement locales restent disponibles.

## Compiler l'application

### Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install), canal stable, avec
  Dart 3.14.4 ou plus récent ;
- Xcode pour iOS et macOS, le SDK Android pour Android, Visual Studio avec la
  charge de travail C++ pour Windows.

### Lancer

```bash
git clone https://github.com/archoad/Sonerezh.git
cd Sonerezh/flutter
flutter pub get
flutter run -d macos      # ou un appareil listé par « flutter devices »
```

### Construire

```bash
flutter build ios --release
flutter build apk --release
flutter build macos --release
flutter build windows --release   # depuis Windows
```

### Particularités

- **iPhone et iPad** : le projet est signé avec l'équipe et le profil de son
  auteur. Pour ta propre version, change l'équipe, l'identifiant d'application
  et le profil dans Xcode. Le droit `com.apple.developer.carplay-audio` est
  accordé par Apple au cas par cas ; sans lui, retire-le de
  `ios/Runner/Runner.entitlements`, ce qui désactive CarPlay. Le simulateur ne
  demande aucun profil.
- **Android** : la version `release` est signée avec la clé de débogage, ce qui
  suffit pour une installation personnelle, pas pour le Play Store.

## Développement

```bash
cd flutter
flutter analyze                    # analyse statique
flutter test                       # tests
dart format lib test               # formatage
dart run build_runner build        # après une modification de la base de données
```

La CI vérifie le formatage, l'analyse et les tests, puis compile la version
Windows, à chaque envoi sur `main` et sur chaque pull request.

### Architecture

Toutes les sources alimentent un même catalogue SQLite. L'interface, CarPlay et
Android Auto ne lisent que lui.

```mermaid
flowchart LR
  local[Fichiers MP3] --> catalogue[(Catalogue SQLite)]
  navidrome[Serveur Navidrome] --> catalogue
  catalogue --> interface[Téléphone, tablette, ordinateur]
  catalogue --> voiture[CarPlay, Android Auto]
```

| Dossier de `flutter/lib/src/` | Rôle |
| --- | --- |
| `tags/` | Lecture des tags ID3, de la durée et du débit |
| `catalog/` | Base de données et requêtes de navigation |
| `library/` | Analyse du dossier local, accès aux fichiers et aux pochettes |
| `navidrome/` | Connexion, client Subsonic et synchronisation |
| `offline/` | Téléchargements et mode hors ligne |
| `browser/` | Sélection Genre → Compositeur → Interprète → Album |
| `player/` | File de lecture et contrôles du système |
| `car/` | Android Auto et CarPlay |
| `ui/` | Interface : `phone/`, `desktop/` et composants communs |

La partie native de CarPlay se trouve dans `flutter/ios/Runner/CarPlay.swift`.

Principales bibliothèques : [drift](https://pub.dev/packages/drift),
[just_audio](https://pub.dev/packages/just_audio),
[audio_service](https://pub.dev/packages/audio_service) et
[flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage).

### Contribuer

Les signalements et les pull requests sont les bienvenus. Avant de proposer une
modification, lance le formatage, l'analyse et les tests. N'ajoute aucun
fichier audio au dépôt : les tests fabriquent leurs propres tags.

## Vie privée

- Ni compte Sonerezh, ni publicité, ni mesure d'audience.
- L'application ne communique qu'avec le serveur Navidrome que tu as choisi.
- La clé d'API est conservée dans le stockage sécurisé du système.
- Les téléchargements sont exclus de la sauvegarde iCloud.

## Limites connues

- La musique locale se limite au MP3.
- L'interface n'existe qu'en français.
- La recherche de morceaux tient compte des accents, contrairement à celle des
  genres, compositeurs, interprètes et albums.
- Sous macOS, un dossier choisi hors de `~/Music` doit être choisi à nouveau
  à chaque lancement.
- Linux et le web ne sont pas pris en charge.

## Licence

Sonerezh est un logiciel libre distribué sous la licence
[GNU General Public License](LICENSE), version 3 ou (à votre choix) toute
version ultérieure (GPL-3.0-or-later) : vous pouvez
l'utiliser, l'étudier, le modifier et le redistribuer, à condition que toute
version redistribuée, modifiée ou non, reste sous la même licence et soit
accompagnée de son code source.
