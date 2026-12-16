import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/core/providers/repository_providers.dart';
import 'package:nabudev_lexicon_ai/data/repositories/term_repository.dart';
import 'package:nabudev_lexicon_ai/data/repositories/user_data_repository.dart';
import 'package:nabudev_lexicon_ai/presentation/screens/learning_path_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final repo = TermRepository();
  setUpAll(repo.load);

  testWidgets('a term can be checked then unchecked', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [termRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: LearningPathScreen(pathId: 'git')),
      ),
    );
    await tester.pumpAndSettle();
    final box = find.byType(Checkbox).first;

    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(box).value, isTrue);
    expect(find.text('1 / 8 termes maîtrisés'), findsOneWidget);

    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(box).value, isFalse);
    expect((await UserDataRepository().getLearningProgress())['git'], isEmpty);
  });
}
