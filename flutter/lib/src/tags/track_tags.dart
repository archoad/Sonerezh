import 'dart:typed_data';

/// Pochette embarquée dans les tags (frame APIC/PIC).
class Artwork {
  const Artwork({required this.mimeType, required this.bytes});

  final String mimeType;
  final Uint8List bytes;
}

/// Informations d'un morceau, lues uniquement à partir de ses tags.
///
/// Les champs multivalués (genres, compositeurs) sont des listes : ID3v2.4
/// sépare les valeurs par un caractère nul. Une liste vide signifie que le tag
/// est absent.
class TrackTags {
  const TrackTags({
    this.title,
    this.artist,
    this.albumArtist,
    this.album,
    this.albumSort,
    this.composers = const [],
    this.composerSort,
    this.genres = const [],
    this.compilation = false,
    this.trackNumber,
    this.discNumber,
    this.grouping,
    this.work,
    this.durationMs,
    this.bitrateKbps,
    this.format,
    this.hasArtwork = false,
    this.artwork,
  });

  /// TIT2.
  final String? title;

  /// TPE1 : interprète du morceau.
  final String? artist;

  /// TPE2 : artiste de l'album (interprète principal en classique).
  final String? albumArtist;

  /// TALB.
  final String? album;

  /// TSOA : clé de tri de l'album.
  final String? albumSort;

  /// TCOM.
  final List<String> composers;

  /// TSOC : clé de tri du compositeur (frame iTunes).
  final String? composerSort;

  /// TCON, références numériques ID3v1 résolues.
  final List<String> genres;

  /// TCMP = 1 : album de type compilation (convention iTunes / Musique).
  final bool compilation;

  /// TRCK (partie avant le « / »).
  final int? trackNumber;

  /// TPOS (partie avant le « / »).
  final int? discNumber;

  /// GRP1 : regroupement iTunes.
  final String? grouping;

  /// TIT1 : œuvre (iTunes) ou groupe de contenu (ID3).
  final String? work;

  /// TLEN, en millisecondes, rarement présent.
  final int? durationMs;

  /// Débit en kbit/s (moyen si variable), mesuré sur le flux audio.
  final int? bitrateKbps;

  /// Format du fichier, en minuscules (« mp3 », « flac »…).
  final String? format;

  /// Vrai si une pochette est présente, même quand ses octets ne sont pas lus.
  final bool hasArtwork;

  /// Octets de la pochette, seulement si la lecture les a demandés.
  final Artwork? artwork;

  /// Copie avec les caractéristiques mesurées sur le flux audio.
  TrackTags withAudio({int? durationMs, int? bitrateKbps, String? format}) =>
      TrackTags(
        title: title,
        artist: artist,
        albumArtist: albumArtist,
        album: album,
        albumSort: albumSort,
        composers: composers,
        composerSort: composerSort,
        genres: genres,
        compilation: compilation,
        trackNumber: trackNumber,
        discNumber: discNumber,
        grouping: grouping,
        work: work,
        durationMs: durationMs,
        bitrateKbps: bitrateKbps,
        format: format,
        hasArtwork: hasArtwork,
        artwork: artwork,
      );
}
