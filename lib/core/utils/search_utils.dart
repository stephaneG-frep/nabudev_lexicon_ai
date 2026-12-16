/// Utilitaires de recherche locale : normalisation (accents, casse) et
/// tolérance aux fautes de frappe via la distance de Levenshtein.
class SearchUtils {
  SearchUtils._();

  static const Map<String, String> _diacritics = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'á': 'a',
    'ã': 'a',
    'ç': 'c',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'í': 'i',
    'ô': 'o',
    'ö': 'o',
    'ó': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ú': 'u',
    'ñ': 'n',
    'œ': 'oe',
    'æ': 'ae',
  };

  /// Met en minuscule, retire les accents et les espaces superflus.
  static String normalize(String input) {
    final lower = input.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_diacritics[char] ?? char);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Mots grammaticaux ignorés par la recherche (sous leur forme normalisée).
  static const Set<String> stopWords = {
    'a', 'au', 'aux', 'avec', 'ca', 'ce', 'cela', 'ces', 'cest', 'cet',
    'cette', 'd', 'dans', 'de', 'des', 'du', 'elle', 'en', 'entre', 'es',
    'est', 'et', 'il', 'ils', 'je', 'l', 'la', 'le', 'les', 'ma', 'me',
    'mes', 'moi', 'mon', 'nous', 'on', 'ou', 'par', 'pour', 'qu', 'que',
    'quel', 'quelle', 'quelles', 'quels', 'qui', 'quoi', 'sa', 'se', 'ses',
    'son', 'sont', 'sur', 'ta', 'te', 'tes', 'toi', 'ton', 'tu', 'un',
    'une', 'vous', //
  };

  static final RegExp _alphanumeric = RegExp('[a-z0-9]');

  /// Retire la ponctuation d'un texte déjà normalisé. `+` et `#` sont gardés
  /// pour distinguer « C », « C++ » et « C# ».
  static String stripPunctuation(String input) {
    return input.replaceAll(RegExp(r'[^a-z0-9_\s+#]'), ' ');
  }

  static List<String> tokenize(String input) {
    // Normaliser d'abord : une fois les accents retirés, les lettres ne
    // risquent plus d'être prises pour de la ponctuation.
    return stripPunctuation(normalize(input))
        .split(' ')
        .where(_alphanumeric.hasMatch)
        .toList();
  }

  /// Distance de Levenshtein classique (édition simple), utilisée pour la
  /// tolérance aux fautes de frappe sur des mots courts.
  static int levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var previousRow = List<int>.generate(b.length + 1, (i) => i);
    var currentRow = List<int>.filled(b.length + 1, 0);

    for (var i = 0; i < a.length; i++) {
      currentRow[0] = i + 1;
      for (var j = 0; j < b.length; j++) {
        final cost = a[i] == b[j] ? 0 : 1;
        currentRow[j + 1] = [
          currentRow[j] + 1,
          previousRow[j + 1] + 1,
          previousRow[j] + cost,
        ].reduce((v, e) => v < e ? v : e);
      }
      final tmp = previousRow;
      previousRow = currentRow;
      currentRow = tmp;
    }
    return previousRow[b.length];
  }

  /// true si [word] est "proche" de [target] compte tenu de fautes de frappe
  /// raisonnables (tolérance proportionnelle à la longueur du mot).
  static bool isFuzzyMatch(String word, String target) {
    if (word.isEmpty || target.isEmpty) return false;
    // Le raccourci "l'un contient l'autre" n'est fiable qu'à partir de 3
    // caractères : en dessous, presque toute requête contiendrait un terme
    // très court (ex. le langage "C"), produisant de faux positifs.
    if (word.length >= 3 &&
        target.length >= 3 &&
        (target.contains(word) || word.contains(target))) {
      return true;
    }
    final maxLen = word.length > target.length ? word.length : target.length;
    final tolerance = maxLen <= 4 ? 1 : (maxLen / 4).floor().clamp(1, 3);
    return levenshtein(word, target) <= tolerance;
  }
}
