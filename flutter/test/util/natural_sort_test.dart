import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/util/natural_sort.dart';

void main() {
  List<String> sorted(List<String> values) => [...values]..sort(compareNatural);

  test('les nombres sont comparés par leur valeur', () {
    expect(sorted(['Danse 10', 'Danse 4', 'Danse 04b', 'Danse 1']), [
      'Danse 1',
      'Danse 4',
      'Danse 04b',
      'Danse 10',
    ]);
  });

  test('mouvements d’une œuvre sans numéro de piste', () {
    expect(
      sorted([
        'BWV 1064 - Concerto In C - 3 - Allegro',
        'BWV 1063 - Concerto In D Minor - 1 - ',
        'BWV 1064 - Concerto In C - 1 - Allegro',
        'BWV 1064 - Concerto In C - 2 - Adagio',
      ]),
      [
        'BWV 1063 - Concerto In D Minor - 1 - ',
        'BWV 1064 - Concerto In C - 1 - Allegro',
        'BWV 1064 - Concerto In C - 2 - Adagio',
        'BWV 1064 - Concerto In C - 3 - Allegro',
      ],
    );
  });

  test('insensible à la casse et aux accents', () {
    expect(sorted(['Évocation', 'zéphyr', 'Etude', 'arabesque']), [
      'arabesque',
      'Etude',
      'Évocation',
      'zéphyr',
    ]);
  });

  test('zéros en tête et départage stable', () {
    expect(compareNatural('Danse 04', 'Danse 4'), isNot(0));
    expect(compareNatural('a', 'a'), 0);
    expect(compareNatural('Opus 0', 'Opus 00'), isNot(0));
  });
}
