import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/data/models/quiz_models.dart';
import 'package:nabudev_lexicon_ai/data/repositories/user_data_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('favoris', () {
    test('toggle adds then removes a term', () async {
      final repo = UserDataRepository();
      var favorites = await repo.toggleFavorite('flutter');
      expect(favorites, contains('flutter'));

      favorites = await repo.toggleFavorite('flutter');
      expect(favorites, isNot(contains('flutter')));
    });
  });

  group('historique', () {
    test('addToHistory puts the most recent term first and de-duplicates', () async {
      final repo = UserDataRepository();
      await repo.addToHistory('flutter');
      await repo.addToHistory('dart');
      await repo.addToHistory('flutter');

      final history = await repo.getHistoryIds();
      expect(history, ['flutter', 'dart']);
    });

    test('clearHistory empties the list', () async {
      final repo = UserDataRepository();
      await repo.addToHistory('flutter');
      await repo.clearHistory();
      expect(await repo.getHistoryIds(), isEmpty);
    });
  });

  group('collections', () {
    test('default collections are always present', () async {
      final repo = UserDataRepository();
      final collections = await repo.getCollections();
      for (final name in kDefaultCollections) {
        expect(collections.keys, contains(name));
      }
    });

    test('a custom collection can be created, filled and deleted', () async {
      final repo = UserDataRepository();
      await repo.createCollection('Ma sélection');
      var collections = await repo.addTermToCollection('Ma sélection', 'flutter');
      expect(collections['Ma sélection'], contains('flutter'));

      collections = await repo.deleteCollection('Ma sélection');
      expect(collections.keys, isNot(contains('Ma sélection')));
    });

    test('default collections cannot be deleted', () async {
      final repo = UserDataRepository();
      final defaultName = kDefaultCollections.first;
      final collections = await repo.deleteCollection(defaultName);
      expect(collections.keys, contains(defaultName));
    });
  });

  group('progression des parcours', () {
    test('markTermCompleted records progress per parcours without duplicates', () async {
      final repo = UserDataRepository();
      await repo.markTermCompleted('flutter', 'widget');
      final progress = await repo.markTermCompleted('flutter', 'widget');
      expect(progress['flutter'], ['widget']);
    });
  });

  group('quiz', () {
    test('addQuizResult persists results in order', () async {
      final repo = UserDataRepository();
      await repo.addQuizResult(QuizResult(date: DateTime(2026, 1, 1), category: 'Git', score: 6, total: 8));
      final results = await repo.getQuizResults();
      expect(results, hasLength(1));
      expect(results.first.category, 'Git');
      expect(results.first.score, 6);
    });
  });

  group('préférences', () {
    test('onboarding is not done by default, then persists once completed', () async {
      final repo = UserDataRepository();
      expect(await repo.isOnboardingDone(), isFalse);
      await repo.setOnboardingDone(true);
      expect(await repo.isOnboardingDone(), isTrue);
    });
  });
}
