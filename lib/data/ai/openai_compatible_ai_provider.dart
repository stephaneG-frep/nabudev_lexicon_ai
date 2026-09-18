import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_provider.dart';
import 'anthropic_ai_provider.dart' show extractAIErrorMessage;

/// Implémentation [AIProvider] générique pour les API qui suivent le format
/// "chat completions" popularisé par OpenAI (`{model, messages}` en entrée,
/// `choices[0].message.content` en sortie). Couvre OpenAI, Mistral AI,
/// xAI (Grok) et Perplexity, qui exposent toutes ce même contrat.
class OpenAICompatibleAIProvider extends AIProvider {
  OpenAICompatibleAIProvider({
    required this.providerName,
    required String apiKey,
    required Uri endpoint,
    required String model,
    http.Client? client,
  }) : _apiKey = apiKey,
       _endpoint = endpoint,
       _model = model,
       _client = client ?? http.Client();

  @override
  final String providerName;

  final String _apiKey;
  final Uri _endpoint;
  final String _model;
  final http.Client _client;

  @override
  bool get isAvailable => _apiKey.isNotEmpty;

  @override
  Future<String> generate(String prompt) async {
    if (!isAvailable) throw const AIUnavailableException();
    try {
      final response = await _client.post(
        _endpoint,
        headers: {
          'content-type': 'application/json',
          'authorization': 'Bearer $_apiKey',
        },
        body: json.encode({
          'model': _model,
          'max_tokens': 600,
          'messages': [
            {'role': 'user', 'content': prompt},
          ],
        }),
      );
      if (response.statusCode != 200) {
        throw AIRequestException(
          'Erreur IA (${response.statusCode}) : ${extractAIErrorMessage(response.body)}',
        );
      }
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      final choices = decoded['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        throw const AIRequestException('Réponse IA vide.');
      }
      final message =
          (choices.first as Map<String, dynamic>)['message']
              as Map<String, dynamic>?;
      return message?['content'] as String? ?? '';
    } on AIRequestException {
      rethrow;
    } catch (e) {
      throw AIRequestException('Impossible de contacter le service IA : $e');
    }
  }
}
