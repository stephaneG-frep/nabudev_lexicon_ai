import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nabudev_lexicon_ai/data/ai/ai_http.dart';
import 'package:nabudev_lexicon_ai/data/ai/ai_provider.dart';
import 'package:nabudev_lexicon_ai/data/ai/anthropic_ai_provider.dart';
import 'package:nabudev_lexicon_ai/data/ai/gemini_ai_provider.dart';
import 'package:nabudev_lexicon_ai/data/ai/openai_compatible_ai_provider.dart';

const _key = 'cle-secrete-123';

Map<String, AIProvider> _providers(http.Client client) => {
  'anthropic': AnthropicAIProvider(apiKey: _key, client: client),
  'gemini': GeminiAIProvider(apiKey: _key, client: client),
  'openai': OpenAICompatibleAIProvider(
    providerName: 'Test',
    apiKey: _key,
    endpoint: Uri.parse('https://exemple.test/v1/chat/completions'),
    model: 'modele',
    client: client,
  ),
};

const _answers = {
  'anthropic': {
    'content': [
      {'type': 'text', 'text': 'Réponse é'},
    ],
  },
  'gemini': {
    'candidates': [
      {
        'content': {
          'parts': [
            {'text': 'Réponse é'},
          ],
        },
      },
    ],
  },
  'openai': {
    'choices': [
      {
        'message': {'content': 'Réponse é'},
      },
    ],
  },
};

Matcher _requestError(Matcher message) =>
    throwsA(isA<AIRequestException>().having((e) => e.message, 'message', message));

void main() {
  for (final name in _answers.keys) {
    group(name, () {
      test('parses the answer and never puts the key in the URL', () async {
        late http.Request sent;
        final client = MockClient((request) async {
          sent = request;
          return http.Response.bytes(utf8.encode(json.encode(_answers[name])), 200);
        });
        expect(await _providers(client)[name]!.generate('question'), 'Réponse é');
        expect(sent.url.toString(), isNot(contains(_key)));
        expect(sent.headers.values.join(' '), contains(_key));
      });

      test('a network failure never exposes the key or the URL', () async {
        final client = MockClient(
          (request) async => throw http.ClientException('échec $_key', request.url),
        );
        await expectLater(
          _providers(client)[name]!.generate('question'),
          _requestError(allOf(isNot(contains(_key)), isNot(contains('http')))),
        );
      });

      test('an API error shows its status and message', () async {
        final client = MockClient(
          (_) async => http.Response('{"error":{"message":"invalid key"}}', 401),
        );
        await expectLater(
          _providers(client)[name]!.generate('question'),
          _requestError(allOf(contains('401'), contains('invalid key'))),
        );
      });
    });
  }

  test('an answer cut by the length limit says so', () async {
    final cut = {
      'anthropic': {..._answers['anthropic']!, 'stop_reason': 'max_tokens'},
      'gemini': {
        'candidates': [
          {...(_answers['gemini']!['candidates']! as List).first as Map, 'finishReason': 'MAX_TOKENS'},
        ],
      },
      'openai': {
        'choices': [
          {...(_answers['openai']!['choices']! as List).first as Map, 'finish_reason': 'length'},
        ],
      },
    };
    for (final name in cut.keys) {
      final client = MockClient(
        (_) async => http.Response.bytes(utf8.encode(json.encode(cut[name])), 200),
      );
      expect(
        await _providers(client)[name]!.generate('question'),
        allOf(startsWith('Réponse é'), contains('Réponse coupée')),
        reason: name,
      );
    }
  });

  test('a request without answer times out', () async {
    final client = MockClient((_) => Completer<http.Response>().future);
    await expectLater(
      postAiJson(
        client,
        Uri.parse('https://exemple.test'),
        headers: const {},
        body: const {},
        timeout: const Duration(milliseconds: 10),
      ),
      _requestError(contains('trop de temps')),
    );
  });

  test('an unreadable answer is reported as such', () async {
    final client = MockClient((_) async => http.Response('<html>', 200));
    await expectLater(
      _providers(client)['openai']!.generate('question'),
      _requestError(contains('illisible')),
    );
  });

  test('the release Android manifest declares the INTERNET permission', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('<uses-permission android:name="android.permission.INTERNET"/>'));
  });
}
