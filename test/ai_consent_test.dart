import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/core/providers/repository_providers.dart';
import 'package:nabudev_lexicon_ai/data/ai/ai_provider.dart';
import 'package:nabudev_lexicon_ai/data/ai/null_ai_provider.dart';
import 'package:nabudev_lexicon_ai/data/repositories/term_repository.dart';
import 'package:nabudev_lexicon_ai/data/repositories/user_data_repository.dart';
import 'package:nabudev_lexicon_ai/presentation/screens/decoder_screen.dart';
import 'package:nabudev_lexicon_ai/presentation/screens/error_explainer_screen.dart';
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
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (name, screen, button) in [
    ('decoder', const DecoderScreen(), 'Décoder'),
    ('error explainer', const ErrorExplainerScreen(), 'Analyser'),
  ]) {
    group(name, () {
      Future<void> open(WidgetTester tester, AIProvider ai) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              termRepositoryProvider.overrideWithValue(repo),
              aiProviderProvider.overrideWithValue(ai),
            ],
            child: MaterialApp(home: screen),
          ),
        );
        await tester.enterText(find.byType(TextField), 'docker password=secret');
      }

      Future<void> submit(WidgetTester tester) async {
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();
      }

      testWidgets('sends nothing when the user refuses', (tester) async {
        final ai = _FakeAi();
        await open(tester, ai);
        await submit(tester);
        await tester.tap(find.text('Ne pas envoyer'));
        await tester.pumpAndSettle();
        expect(ai.prompts, isEmpty);
        expect(find.textContaining("Texte non envoyé à l'IA"), findsOneWidget);
      });

      testWidgets('asks every time by default', (tester) async {
        final ai = _FakeAi();
        await open(tester, ai);
        await submit(tester);
        await tester.tap(find.text('Envoyer'));
        await tester.pumpAndSettle();
        expect(ai.prompts, hasLength(1));
        expect(find.text('RÉPONSE IA'), findsOneWidget);

        await submit(tester);
        expect(find.text('Envoyer à Test ?'), findsOneWidget);
      });

      testWidgets('stops asking once the choice is remembered', (tester) async {
        final ai = _FakeAi();
        await open(tester, ai);
        await submit(tester);
        await tester.tap(find.byType(Checkbox));
        await tester.pump();
        await tester.tap(find.text('Envoyer'));
        await tester.pumpAndSettle();
        expect(await UserDataRepository().getAiConsents(), {'Test'});

        await submit(tester);
        expect(find.text('Envoyer à Test ?'), findsNothing);
        expect(ai.prompts, hasLength(2));
      });

      testWidgets('does not ask when no AI is configured', (tester) async {
        await open(tester, const NullAIProvider());
        await submit(tester);
        expect(find.byType(AlertDialog), findsNothing);
      });
    });
  }
}
