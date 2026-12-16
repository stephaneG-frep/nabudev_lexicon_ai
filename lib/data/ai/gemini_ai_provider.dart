import 'package:http/http.dart' as http;

import 'ai_http.dart';
import 'ai_provider.dart';

/// Implémentation [AIProvider] utilisant l'API Google Gemini. Contrairement
/// aux API "chat completions" (OpenAI, Mistral, Grok, Perplexity), Gemini
/// utilise son propre format `contents[].parts[].text`. La clé API passe par
/// l'en-tête `x-goog-api-key`, jamais par l'URL, qui peut finir dans des
/// journaux ou des messages d'erreur.
class GeminiAIProvider extends AIProvider {
  GeminiAIProvider({required String apiKey, http.Client? client})
    : _apiKey = apiKey,
      _client = client ?? http.Client();

  static const _model = 'gemini-2.5-flash';

  final String _apiKey;
  final http.Client _client;

  @override
  bool get isAvailable => _apiKey.isNotEmpty;

  @override
  String get providerName => 'Google Gemini';

  @override
  Future<String> generate(String prompt) async {
    if (!isAvailable) throw const AIUnavailableException();
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent',
    );
    final decoded = await postAiJson(
      _client,
      uri,
      headers: {'x-goog-api-key': _apiKey},
      body: {
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
      },
    );
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw const AIRequestException('Réponse IA vide.');
    }
    final candidate = candidates.first as Map<String, dynamic>;
    final content = candidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    if (parts == null || parts.isEmpty) {
      throw const AIRequestException('Réponse IA vide.');
    }
    return markIfTruncated(
      (parts.first as Map<String, dynamic>)['text'] as String? ?? '',
      truncated: candidate['finishReason'] == 'MAX_TOKENS',
    );
  }
}
