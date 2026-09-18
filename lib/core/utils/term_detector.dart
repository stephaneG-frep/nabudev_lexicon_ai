import '../../data/models/dev_term.dart';
import 'search_utils.dart';

/// Repère, dans un texte libre, les termes du lexique local dont le nom ou
/// l'acronyme apparaît comme un mot entier (insensible à la casse et aux
/// accents). Utilisé par le décodeur de jargon et l'explicateur d'erreurs.
List<DevTerm> detectTerms(String text, List<DevTerm> allTerms) {
  final normalizedText = SearchUtils.normalize(text);
  if (normalizedText.isEmpty) return const [];

  final found = <DevTerm>[];
  for (final term in allTerms) {
    final candidates = [term.name, if (term.acronym != null) term.acronym!];
    for (final candidate in candidates) {
      final normalizedCandidate = SearchUtils.normalize(candidate);
      if (normalizedCandidate.isEmpty || normalizedCandidate.length < 2) {
        continue;
      }
      final pattern = RegExp(
        '(?<![a-z0-9])${RegExp.escape(normalizedCandidate)}(?![a-z0-9])',
      );
      if (pattern.hasMatch(normalizedText)) {
        found.add(term);
        break;
      }
    }
  }
  return found;
}
