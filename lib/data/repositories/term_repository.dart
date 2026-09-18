import '../../core/utils/search_utils.dart';
import '../datasources/term_local_datasource.dart';
import '../models/dev_term.dart';

class TermRepository {
  TermRepository({TermLocalDataSource? dataSource})
    : _dataSource = dataSource ?? const TermLocalDataSource();

  final TermLocalDataSource _dataSource;

  List<DevTerm> _terms = const [];
  Map<String, DevTerm> _byId = const {};
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<DevTerm> get allTerms => _terms;

  Future<void> load() async {
    if (_loaded) return;
    final loaded = await _dataSource.loadAll();
    // Trie alphabétiquement pour un affichage stable des listes.
    loaded.sort((a, b) => a.name.compareTo(b.name));
    _terms = loaded;
    _byId = {for (final t in loaded) t.id: t};
    _loaded = true;
  }

  DevTerm? byId(String id) => _byId[id];

  List<DevTerm> byCategory(String category) =>
      _terms.where((t) => t.category == category).toList();

  List<DevTerm> relatedOf(DevTerm term) {
    return term.relatedTerms
        .map((id) => _byId[id])
        .whereType<DevTerm>()
        .toList();
  }

  /// Recherche locale sur nom, acronyme, catégorie, tags, technologies,
  /// avec tolérance raisonnable aux fautes de frappe.
  List<DevTerm> search(String query) {
    final tokens = SearchUtils.tokenize(query);
    if (tokens.isEmpty) return const [];

    final scored = <MapEntry<DevTerm, int>>[];
    for (final term in _terms) {
      final score = _scoreTerm(term, tokens);
      if (score > 0) scored.add(MapEntry(term, score));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }

  int _scoreTerm(DevTerm term, List<String> tokens) {
    final haystacks = <String, int>{
      SearchUtils.normalize(term.name): 10,
      if (term.acronym != null) SearchUtils.normalize(term.acronym!): 9,
      SearchUtils.normalize(term.category): 4,
      SearchUtils.normalize(term.subcategory): 4,
      for (final tag in term.tags) SearchUtils.normalize(tag): 5,
      for (final tech in term.technologies) SearchUtils.normalize(tech): 5,
    };

    var total = 0;
    for (final token in tokens) {
      var bestForToken = 0;
      haystacks.forEach((field, weight) {
        if (field == token) {
          bestForToken = _max(bestForToken, weight * 2);
        } else if (field.contains(token) ||
            (field.length >= 3 && token.contains(field))) {
          // Le sens `token.contains(field)` est réservé aux champs d'au
          // moins 3 caractères : sinon un champ très court (ex. le langage
          // "C") matcherait n'importe quel token qui contient la lettre "c".
          bestForToken = _max(bestForToken, weight);
        } else if (field
            .split(' ')
            .any((w) => SearchUtils.isFuzzyMatch(token, w))) {
          bestForToken = _max(bestForToken, (weight / 2).floor());
        }
      });
      total += bestForToken;
    }
    return total;
  }

  int _max(int a, int b) => a > b ? a : b;
}
