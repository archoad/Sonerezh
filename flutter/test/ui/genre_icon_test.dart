import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/ui/widgets/genre_icon.dart';

void main() {
  test('dessin choisi d’après les mots du genre', () {
    const expected = {
      'Classique Clarinette': GenreGlyph.clarinet,
      'Classique Clavecin': GenreGlyph.harpsichord,
      'Classique Flûte': GenreGlyph.flute,
      'Classique Guitare': GenreGlyph.guitar,
      'Classique Harpe': GenreGlyph.harp,
      'Classique Musique sacrée': GenreGlyph.sacred,
      'Musique religieuse': GenreGlyph.sacred,
      'Classique Opéras et Choeurs': GenreGlyph.opera,
      'Classique Orchestre': GenreGlyph.orchestra,
      'Classique Orgue': GenreGlyph.organ,
      'Classique Piano Solos': GenreGlyph.piano,
      'Classique Trompette et Orgue': GenreGlyph.trumpetAndOrgan,
      'Classique Violoncelle': GenreGlyph.cello,
      'Classique': GenreGlyph.note,
      '': GenreGlyph.note,
    };
    expected.forEach(
      (genre, glyph) => expect(genreGlyphOf(genre).glyph, glyph, reason: genre),
    );
  });

  test('concertos : même instrument, avec l’orchestre', () {
    expect(genreGlyphOf('Classique Violon Concertos'), (
      glyph: GenreGlyph.violin,
      concerto: true,
    ));
    expect(genreGlyphOf('Classique Piano Solos').concerto, isFalse);
  });
}
