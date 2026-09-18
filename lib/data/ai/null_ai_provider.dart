import 'ai_provider.dart';

/// Fournisseur IA "vide" : utilisé quand aucune clé API n'est configurée.
/// Toute tentative de génération lève [AIUnavailableException] pour que
/// l'UI affiche clairement que la fonction nécessite une IA externe et
/// retombe sur le lexique local.
class NullAIProvider extends AIProvider {
  const NullAIProvider();

  @override
  bool get isAvailable => false;

  @override
  String get providerName => 'Aucun (mode local)';

  @override
  Future<String> generate(String prompt) =>
      throw const AIUnavailableException();
}
