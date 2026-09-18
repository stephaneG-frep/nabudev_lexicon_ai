/// Exception levée lorsqu'aucun fournisseur IA n'est configuré. L'UI doit
/// l'intercepter pour retomber proprement sur le lexique local.
class AIUnavailableException implements Exception {
  const AIUnavailableException([
    this.message = 'Aucun fournisseur IA configuré.',
  ]);
  final String message;

  @override
  String toString() => message;
}

class AIRequestException implements Exception {
  const AIRequestException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Abstraction du fournisseur IA. Une implémentation "Null" permet à
/// l'application de fonctionner intégralement sans IA (lexique, recherche,
/// fiches, favoris, quiz, parcours, historique) ; plusieurs implémentations
/// concrètes (Anthropic, OpenAI, Gemini, Mistral, Grok, Perplexity...)
/// peuvent être branchées sans changer l'UI.
///
/// Les sous-classes n'ont qu'à implémenter [generate] : les prompts métier
/// (explain/compare/analyze) sont communs à tous les fournisseurs.
abstract class AIProvider {
  const AIProvider();

  bool get isAvailable;
  String get providerName;

  Future<String> generate(String prompt);

  Future<String> explain({
    required String termName,
    required String localContext,
    required String level,
    String? angle,
  }) {
    final anglePart = angle != null ? '\nConsigne particulière : $angle.' : '';
    return generate(
      'Tu es Nabu, assistant pédagogique pour développeurs francophones dans '
      "l'application NabuDev Lexicon AI. Explique le terme technique "
      '"$termName" à un niveau "$level".\n'
      'Voici ce que le lexique local sait déjà à son sujet :\n$localContext\n'
      'Complète ou reformule cette explication de façon claire, concise, en '
      'français, sans inventer de faits.$anglePart',
    );
  }

  Future<String> compare(String termA, String termB, {String? localContext}) {
    final context = localContext != null
        ? '\nContexte local :\n$localContext'
        : '';
    return generate(
      'Compare les deux concepts de développement logiciel "$termA" et '
      '"$termB" pour un développeur francophone : définitions, '
      'ressemblances, différences, cas d\'usage typiques, et un moyen '
      'mnémotechnique pour ne plus les confondre.$context',
    );
  }

  Future<String> analyze(String text, {required String task}) {
    return generate(
      'Tâche : $task\n\nTexte à analyser (langage de développement logiciel) '
      ':\n"""\n$text\n"""\n'
      'Réponds en français, de façon structurée et concise, en distinguant '
      'clairement ce qui est certain de ce qui est une hypothèse.',
    );
  }
}
