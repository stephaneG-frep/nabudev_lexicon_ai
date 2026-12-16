import 'package:http/http.dart' as http;

import 'ai_http.dart';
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
    final decoded = await postAiJson(
      _client,
      Uri.parse(_endpoint),
      headers: {'x-api-key': _apiKey, 'anthropic-version': _anthropicVersion},
      body: {
        'model': _model,
        'max_tokens': kAiMaxTokens,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
      },
    );
    final content = decoded['content'] as List?;
    if (content == null || content.isEmpty) {
      throw const AIRequestException('Réponse IA vide.');
    }
    return markIfTruncated(
      (content.first as Map<String, dynamic>)['text'] as String? ?? '',
      truncated: decoded['stop_reason'] == 'max_tokens',
    );
  }
}
