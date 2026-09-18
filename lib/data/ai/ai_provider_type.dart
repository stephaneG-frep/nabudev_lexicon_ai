/// Fournisseurs IA pris en charge. `id` sert de clé de stockage (clé API
/// sécurisée, préférence du fournisseur sélectionné) et ne doit donc pas
/// changer une fois publié.
enum AIProviderType {
  anthropic('anthropic', 'Anthropic Claude'),
  openai('openai', 'OpenAI'),
  gemini('gemini', 'Google Gemini'),
  mistral('mistral', 'Mistral AI'),
  grok('grok', 'xAI Grok'),
  perplexity('perplexity', 'Perplexity');

  const AIProviderType(this.id, this.label);

  final String id;
  final String label;

  static AIProviderType fromId(String? id) {
    return AIProviderType.values.firstWhere(
      (type) => type.id == id,
      orElse: () => AIProviderType.anthropic,
    );
  }
}
