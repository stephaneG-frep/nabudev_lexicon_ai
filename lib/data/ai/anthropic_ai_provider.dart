import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_provider.dart';

/// Implémentation [AIProvider] utilisant l'API Anthropic (Claude).
/// La clé API est fournie par l'appelant (lue depuis le stockage sécurisé
/// par [SecureKeyDataSource]) — elle n'est jamais codée en dur ici.
class AnthropicAIProvider extends AIProvider {
  AnthropicAIProvider({required this._apiKey, http.Client? client})
    : _client = client ?? http.Client();

  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _model = 'claude-haiku-4-5';
  static const _anthropicVersion = '2023-06-01';

  final String _apiKey;
  final http.Client _client;

  @override
  bool get isAvailable => _apiKey.isNotEmpty;

  @override
  String get providerName => 'Anthropic Claude';

  @override
  Future<String> generate(String prompt) async {
    if (!isAvailable) throw const AIUnavailableException();
    try {
      final response = await _client.post(
        Uri.parse(_endpoint),
        headers: {
          'content-type': 'application/json',
          'x-api-key': _apiKey,
          'anthropic-version': _anthropicVersion,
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
      final content = decoded['content'] as List?;
      if (content == null || content.isEmpty) {
        throw const AIRequestException('Réponse IA vide.');
      }
      return (content.first as Map<String, dynamic>)['text'] as String? ?? '';
    } on AIRequestException {
      rethrow;
    } catch (e) {
      throw AIRequestException('Impossible de contacter le service IA : $e');
    }
  }
}

/// Extrait un message d'erreur lisible d'une réponse JSON d'API IA, avec
/// repli sur le corps brut si le format n'est pas reconnu. Partagé par
/// toutes les implémentations [AIProvider] basées sur HTTP/JSON.
String extractAIErrorMessage(String body) {
  try {
    final decoded = json.decode(body) as Map<String, dynamic>;
    final error = decoded['error'];
    if (error is Map<String, dynamic>) {
      return error['message'] as String? ?? body;
    }
    if (error is String) return error;
    return body;
  } catch (_) {
    return body;
  }
}
