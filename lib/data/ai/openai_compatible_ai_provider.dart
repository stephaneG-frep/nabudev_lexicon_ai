import 'package:http/http.dart' as http;

import 'ai_http.dart';
import 'ai_provider.dart';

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
    final decoded = await postAiJson(
      _client,
      _endpoint,
      headers: {'authorization': 'Bearer $_apiKey'},
      body: {
        'model': _model,
        'max_tokens': kAiMaxTokens,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
      },
    );
    final choices = decoded['choices'] as List?;
    if (choices == null || choices.isEmpty) {
      throw const AIRequestException('Réponse IA vide.');
    }
    final choice = choices.first as Map<String, dynamic>;
    final message = choice['message'] as Map<String, dynamic>?;
    return markIfTruncated(
      message?['content'] as String? ?? '',
      truncated: choice['finish_reason'] == 'length',
    );
  }
}
