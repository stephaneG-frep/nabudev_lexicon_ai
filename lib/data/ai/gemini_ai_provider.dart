import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_provider.dart';
import 'anthropic_ai_provider.dart' show extractAIErrorMessage;

/// Implémentation [AIProvider] utilisant l'API Google Gemini. Contrairement
/// aux API "chat completions" (OpenAI, Mistral, Grok, Perplexity), Gemini
/// utilise son propre format `contents[].parts[].text` et passe la clé API
/// en paramètre de requête plutôt qu'en en-tête.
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
    ).replace(queryParameters: {'key': _apiKey});
    try {
      final response = await _client.post(
        uri,
        headers: {'content-type': 'application/json'},
        body: json.encode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ],
            },
          ],
        }),
      );
      if (response.statusCode != 200) {
        throw AIRequestException(
          'Erreur IA (${response.statusCode}) : ${extractAIErrorMessage(response.body)}',
        );
      }
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      final candidates = decoded['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw const AIRequestException('Réponse IA vide.');
      }
      final content =
          (candidates.first as Map<String, dynamic>)['content']
              as Map<String, dynamic>?;
      final parts = content?['parts'] as List?;
      if (parts == null || parts.isEmpty) {
        throw const AIRequestException('Réponse IA vide.');
      }
      return (parts.first as Map<String, dynamic>)['text'] as String? ?? '';
    } on AIRequestException {
      rethrow;
    } catch (e) {
      throw AIRequestException('Impossible de contacter le service IA : $e');
    }
  }
}
