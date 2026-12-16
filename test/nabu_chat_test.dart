import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/core/providers/repository_providers.dart';
import 'package:nabudev_lexicon_ai/data/ai/ai_provider.dart';
import 'package:nabudev_lexicon_ai/data/ai/null_ai_provider.dart';
import 'package:nabudev_lexicon_ai/data/repositories/term_repository.dart';
import 'package:nabudev_lexicon_ai/presentation/screens/nabu_chat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAi extends AIProvider {
  final prompts = <String>[];

  @override
  bool get isAvailable => true;

  @override
  String get providerName => 'Test';

  @override
  Future<String> generate(String prompt) async {
    prompts.add(prompt);
    return 'RÉPONSE IA';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final repo = TermRepository();
  setUpAll(repo.load);
  setUp(() => SharedPreferences.setMockInitialValues({'ai_consents': ['Test']}));

  Future<void> ask(WidgetTester tester, AIProvider ai, String question, {bool settle = true}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          termRepositoryProvider.overrideWithValue(repo),
          aiProviderProvider.overrideWithValue(ai),
        ],
        child: const MaterialApp(home: NabuChatScreen()),
      ),
    );
    await tester.enterText(find.byType(TextField), question);
    await tester.tap(find.byIcon(Icons.send));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // Pendant la demande d'accord, la barre de chargement tourne sans fin.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets('a definition is answered locally, without calling the AI', (tester) async {
    final ai = _FakeAi();
    await ask(tester, ai, "c'est quoi Docker ?");
    expect(find.textContaining(repo.byId('docker')!.shortDefinition), findsOneWidget);
    expect(ai.prompts, isEmpty);
  });

  testWidgets('an unknown subject goes to the AI', (tester) async {
    final ai = _FakeAi();
    await ask(tester, ai, 'Quelle est la capitale de la France ?');
    expect(find.text('RÉPONSE IA'), findsOneWidget);
    expect(ai.prompts, hasLength(1));
  });

  testWidgets('a broader question goes to the AI with the local definition', (tester) async {
    final ai = _FakeAi();
    await ask(tester, ai, 'Comment centrer une div en CSS ?');
    expect(find.text('RÉPONSE IA'), findsOneWidget);
    expect(ai.prompts.single, contains(repo.byId('css')!.shortDefinition));
  });

  testWidgets('without AI, a broader question falls back to the lexicon', (tester) async {
    await ask(tester, const NullAIProvider(), 'Comment centrer une div en CSS ?');
    expect(find.textContaining(repo.byId('css')!.shortDefinition), findsOneWidget);
  });

  testWidgets('asks before sending a question, and respects a refusal', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final ai = _FakeAi();
    await ask(tester, ai, 'Comment centrer une div en CSS ?', settle: false);
    expect(find.text('Envoyer à Test ?'), findsOneWidget);
    expect(ai.prompts, isEmpty);
    await tester.tap(find.text('Ne pas envoyer'));
    await tester.pumpAndSettle();
    expect(ai.prompts, isEmpty);
    expect(find.textContaining(repo.byId('css')!.shortDefinition), findsOneWidget);
  });

  testWidgets('answers are rendered as Markdown', (tester) async {
    await ask(tester, const NullAIProvider(), "c'est quoi Docker ?");
    expect(find.textContaining('**'), findsNothing);
    expect(find.textContaining('lexique local — Docker'), findsOneWidget);
  });

  testWidgets('without AI, an unknown subject is admitted as such', (tester) async {
    await ask(tester, const NullAIProvider(), 'Quelle est la capitale de la France ?');
    expect(find.textContaining("Je n'ai rien trouvé"), findsOneWidget);
  });
}
