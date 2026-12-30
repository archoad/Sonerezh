/// Comparaison « naturelle » pour l'affichage : insensible à la casse et aux
/// accents, et les suites de chiffres sont comparées par leur valeur
/// (« Danse 4 » avant « Danse 10 »).
int compareNatural(String a, String b) {
  final ka = foldText(a);
  final kb = foldText(b);
  var i = 0;
  var j = 0;
  while (i < ka.length && j < kb.length) {
    final ca = ka.codeUnitAt(i);
    final cb = kb.codeUnitAt(j);
    if (_isDigit(ca) && _isDigit(cb)) {
      final si = i;
      final sj = j;
      while (i < ka.length && _isDigit(ka.codeUnitAt(i))) {
        i++;
      }
      while (j < kb.length && _isDigit(kb.codeUnitAt(j))) {
        j++;
      }
      final na = ka.substring(si, i).replaceFirst(RegExp('^0+(?=.)'), '');
      final nb = kb.substring(sj, j).replaceFirst(RegExp('^0+(?=.)'), '');
      if (na.length != nb.length) return na.length - nb.length;
      final c = na.compareTo(nb);
      if (c != 0) return c;
      continue;
    }
    if (ca != cb) return ca - cb;
    i++;
    j++;
  }
  final remaining = (ka.length - i) - (kb.length - j);
  if (remaining != 0) return remaining;
  // Départage stable sur la chaîne d'origine (casse, accents).
  return a.compareTo(b);
}

bool _isDigit(int c) => c >= 0x30 && c <= 0x39;

/// Texte sans casse ni accents, pour comparer et chercher.
String foldText(String s) {
  final out = StringBuffer();
  for (final rune in s.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    out.write(_diacritics[ch] ?? ch);
  }
  return out.toString();
}

const _diacritics = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'æ': 'ae',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'œ': 'oe',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'ß': 'ss',
  'č': 'c',
  'ć': 'c',
  'ď': 'd',
  'ě': 'e',
  'ł': 'l',
  'ń': 'n',
  'ň': 'n',
  'ř': 'r',
  'š': 's',
  'ś': 's',
  'ť': 't',
  'ů': 'u',
  'ž': 'z',
  'ź': 'z',
  'ż': 'z',
  'ő': 'o',
  'ű': 'u',
};
