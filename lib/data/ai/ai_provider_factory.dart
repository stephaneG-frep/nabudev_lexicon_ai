import 'ai_provider.dart';
import 'ai_provider_type.dart';
import 'anthropic_ai_provider.dart';
import 'gemini_ai_provider.dart';
import 'null_ai_provider.dart';
import 'openai_compatible_ai_provider.dart';

/// Construit le fournisseur IA concret correspondant à [type], initialisé
/// avec [apiKey]. Retourne [NullAIProvider] si aucune clé n'est fournie,
/// afin que l'UI n'ait jamais à distinguer "pas de clé" de "pas de
/// fournisseur".
AIProvider buildAiProvider(AIProviderType type, String? apiKey) {
  final key = apiKey?.trim() ?? '';
  if (key.isEmpty) return const NullAIProvider();

  switch (type) {
    case AIProviderType.anthropic:
      return AnthropicAIProvider(apiKey: key);
    case AIProviderType.gemini:
      return GeminiAIProvider(apiKey: key);
    case AIProviderType.openai:
      return OpenAICompatibleAIProvider(
        providerName: type.label,
        apiKey: key,
        endpoint: Uri.parse('https://api.openai.com/v1/chat/completions'),
        model: 'gpt-4o-mini',
      );
    case AIProviderType.mistral:
      return OpenAICompatibleAIProvider(
        providerName: type.label,
        apiKey: key,
        endpoint: Uri.parse('https://api.mistral.ai/v1/chat/completions'),
        model: 'mistral-small-latest',
      );
    case AIProviderType.grok:
      return OpenAICompatibleAIProvider(
        providerName: type.label,
        apiKey: key,
        endpoint: Uri.parse('https://api.x.ai/v1/chat/completions'),
        model: 'grok-3-mini',
      );
    case AIProviderType.perplexity:
      return OpenAICompatibleAIProvider(
        providerName: type.label,
        apiKey: key,
        endpoint: Uri.parse('https://api.perplexity.ai/chat/completions'),
        model: 'sonar',
      );
  }
}
