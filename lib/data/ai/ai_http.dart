import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_provider.dart';

/// Délai maximal d'attente d'une réponse IA complète.
const kAiRequestTimeout = Duration(seconds: 60);

/// Longueur maximale demandée pour une réponse, en tokens.
const kAiMaxTokens = 1500;

/// Signale à la fin de [text] que le fournisseur a interrompu sa réponse
/// faute de place, pour qu'elle ne passe pas pour complète.
String markIfTruncated(String text, {required bool truncated}) => truncated
    ? '$text\n\n*Réponse coupée : longueur maximale atteinte.*'
    : text;

/// Envoie [body] en JSON et retourne la réponse décodée. Partagé par toutes
/// les implémentations [AIProvider] basées sur HTTP/JSON.
///
/// Tout échec devient une [AIRequestException] au message affichable : les
/// exceptions réseau brutes ne sont jamais recopiées, car elles contiennent
/// l'URL de la requête et des détails techniques inutiles à l'utilisateur.
Future<Map<String, dynamic>> postAiJson(
  http.Client client,
  Uri uri, {
  required Map<String, String> headers,
  required Map<String, dynamic> body,
  Duration timeout = kAiRequestTimeout,
}) async {
  final http.Response response;
  try {
    response = await client
        .post(
          uri,
          headers: {'content-type': 'application/json', ...headers},
          body: json.encode(body),
        )
        .timeout(timeout);
  } on TimeoutException {
    throw const AIRequestException(
      'Le service IA met trop de temps à répondre. Réessaie dans un instant.',
    );
  } catch (_) {
    throw const AIRequestException(
      'Impossible de contacter le service IA. Vérifie ta connexion internet.',
    );
  }

  final text = utf8.decode(response.bodyBytes, allowMalformed: true);
  if (response.statusCode != 200) {
    throw AIRequestException(
      'Erreur IA (${response.statusCode}) : ${extractAIErrorMessage(text)}',
    );
  }
  try {
    return json.decode(text) as Map<String, dynamic>;
  } catch (_) {
    throw const AIRequestException('Réponse IA illisible.');
  }
}

/// Extrait un message d'erreur lisible d'une réponse JSON d'API IA, avec
/// repli sur le corps brut si le format n'est pas reconnu.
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
