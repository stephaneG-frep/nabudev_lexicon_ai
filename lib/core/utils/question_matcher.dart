import '../../data/models/dev_term.dart';
import 'search_utils.dart';

/// Résultat de l'analyse d'une question posée en langage naturel.
class QuestionMatch {
  const QuestionMatch({required this.terms, required this.coversQuestion});

  static const none = QuestionMatch(terms: [], coversQuestion: false);

  /// Termes du lexique cités dans la question, dans l'ordre d'apparition.
  final List<DevTerm> terms;

  /// true si la question ne porte que sur ces termes (« c'est quoi X ? ») :
  /// le lexique suffit alors pour répondre. false si elle demande autre chose
  /// (« comment centrer une div en CSS ? »).
  final bool coversQuestion;
}

/// Mots fréquents dans une demande de définition, sans valeur pour savoir si
/// la question dépasse le lexique.
const _fillerWords = {
  'comment', 'fonctionne', 'fonctionnent', 'marche', 'sert', 'servent',
  'signifie', 'veut', 'veulent', 'dire', 'definition', 'definir', 'definis',
  'explique', 'expliquer', 'expliques', 'explication', 'comprendre',
  'difference', 'differences', 'comparer', 'compare', 'vs', 'versus',
  'terme', 'mot', 'concept', 'notion', 'langage', 'informatique',
  'developpement', 'bonjour', 'salut', 'merci', 'stp', 'svp', 'plait',
  'peux', 'peut', 'pourrais', 'parle', 'savoir', 'veux', 'voudrais',
  'simplement', 'what', 'is', 'the', 'an', //
};

/// « c'est », « l'API », « qu'est-ce »... : sans ce retrait, le « c » de
/// « c'est » serait pris pour le langage C.
final _elisions = RegExp(
  r"(?<![a-z0-9])(?:(?:c|d|j|l|m|n|s|t|qu|jusqu|lorsqu|puisqu)['’`´]|c(?=\s+est(?![a-z0-9])))",
);

/// Cherche les termes réellement cités dans [question]. Contrairement à la
/// recherche du lexique, une ressemblance vague ne suffit pas.
QuestionMatch matchQuestion(String question, List<DevTerm> allTerms) {
  final tokens = _words(question);
  if (tokens.isEmpty) return QuestionMatch.none;

  final phrases = [
    for (final term in allTerms)
      for (final phrase in _phrasesOf(term)) (term: term, words: phrase),
  ]..sort((a, b) => b.words.length.compareTo(a.words.length));

  final claimedBy = List<String?>.filled(tokens.length, null);
  final found = <({DevTerm term, int position})>[];

  // Les expressions longues passent d'abord : « clé API » l'emporte sur
  // « API ». Deux termes de même nom (« Requête ») sont tous deux retenus.
  void claim(bool Function(String token, String word) same) {
    for (final phrase in phrases) {
      final key = phrase.words.join(' ');
      for (var i = 0; i + phrase.words.length <= tokens.length; i++) {
        var matches = true;
        for (var j = 0; j < phrase.words.length && matches; j++) {
          final owner = claimedBy[i + j];
          matches =
              (owner == null || owner == '$i:$key') &&
              same(tokens[i + j], phrase.words[j]);
        }
        if (!matches) continue;
        for (var j = 0; j < phrase.words.length; j++) {
          claimedBy[i + j] = '$i:$key';
        }
        if (!found.any((f) => f.term.id == phrase.term.id)) {
          found.add((term: phrase.term, position: i));
        }
      }
    }
  }

  claim((token, word) => token == word);
  claim((token, word) => _singular(token) == _singular(word));
  if (found.isEmpty) claim(_isTypo);

  if (found.isEmpty) {
    // « base de données » : aucun terme ne porte ce nom exact, mais certains
    // le contiennent en entier.
    final content = tokens.where((t) => !_isFiller(t)).toList();
    if (content.isEmpty || content.any((t) => t.length < 3)) {
      return QuestionMatch.none;
    }
    final partial = allTerms.where((term) {
      final words = _words(term.name).map(_singular).toSet();
      return content.every((t) => words.contains(_singular(t)));
    });
    return partial.isEmpty
        ? QuestionMatch.none
        : QuestionMatch(terms: partial.take(3).toList(), coversQuestion: true);
  }

  found.sort((a, b) => a.position.compareTo(b.position));
  return QuestionMatch(
    terms: [for (final f in found) f.term],
    coversQuestion: [
      for (var i = 0; i < tokens.length; i++)
        if (claimedBy[i] == null) tokens[i],
    ].every(_isFiller),
  );
}

List<String> _words(String text) => SearchUtils.tokenize(
  SearchUtils.normalize(text).replaceAll(_elisions, ' '),
);

/// Nom et acronyme, plus chaque variante d'un intitulé « HTTPS / TLS ».
Iterable<List<String>> _phrasesOf(DevTerm term) sync* {
  for (final label in [term.name, ?term.acronym]) {
    for (final variant in {label, ...label.split(' / ')}) {
      final words = _words(variant);
      if (words.isNotEmpty) yield words;
    }
  }
}

bool _isFiller(String token) =>
    SearchUtils.stopWords.contains(token) || _fillerWords.contains(token);

String _singular(String word) => word.length > 3 && word.endsWith('s')
    ? word.substring(0, word.length - 1)
    : word;

bool _isTypo(String token, String word) {
  if (token.length < 5 || word.length < 5 || _isFiller(token)) return false;
  return SearchUtils.levenshtein(token, word) <= (word.length >= 8 ? 2 : 1);
}
