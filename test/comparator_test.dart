import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/data/repositories/term_repository.dart';
import 'package:nabudev_lexicon_ai/presentation/screens/comparator_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every suggested comparison pair resolves to two existing terms', () async {
    final repo = TermRepository();
    await repo.load();

    for (final pair in kSuggestedComparisons) {
      final a = repo.byId(pair.$1);
      final b = repo.byId(pair.$2);
      expect(a, isNotNull, reason: '${pair.$1} should exist in the dataset');
      expect(b, isNotNull, reason: '${pair.$2} should exist in the dataset');
      expect(a!.id, isNot(b!.id), reason: 'A comparison should not compare a term with itself');
    }
  });
}
