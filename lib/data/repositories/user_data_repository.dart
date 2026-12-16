import '../datasources/user_prefs_datasource.dart';
import '../models/quiz_models.dart';

const List<String> kDefaultCollections = [
  'À apprendre',
  'À revoir',
  'Flutter',
  'Web',
  'Git',
  'DevOps',
  'IA',
];

class UserDataRepository {
  UserDataRepository({UserPrefsDataSource? dataSource})
    : _ds = dataSource ?? UserPrefsDataSource();

  final UserPrefsDataSource _ds;

  // --- Favoris -------------------------------------------------------------

  Future<Set<String>> getFavorites() => _ds.getFavorites();

  Future<Set<String>> toggleFavorite(String termId) async {
    final favorites = await _ds.getFavorites();
    if (favorites.contains(termId)) {
      favorites.remove(termId);
    } else {
      favorites.add(termId);
    }
    await _ds.saveFavorites(favorites);
    return favorites;
  }

  // --- Historique ------------------------------------------------------------

  static const int _historyLimit = 200;

  Future<List<String>> getHistoryIds() async {
    final entries = await _ds.getHistory();
    return entries.map((e) => e['id'] as String).toList();
  }

  Future<void> addToHistory(String termId) async {
    final entries = await _ds.getHistory();
    entries.removeWhere((e) => e['id'] == termId);
    entries.insert(0, {
      'id': termId,
      'timestamp': DateTime.now().toIso8601String(),
    });
    if (entries.length > _historyLimit) {
      entries.removeRange(_historyLimit, entries.length);
    }
    await _ds.saveHistory(entries);
  }

  Future<void> clearHistory() => _ds.saveHistory([]);

  // --- Collections -----------------------------------------------------------

  Future<Map<String, List<String>>> getCollections() async {
    final collections = await _ds.getCollections();
    for (final defaultName in kDefaultCollections) {
      collections.putIfAbsent(defaultName, () => []);
    }
    return collections;
  }

  Future<Map<String, List<String>>> addTermToCollection(
    String collectionName,
    String termId,
  ) async {
    final collections = await getCollections();
    final list = collections.putIfAbsent(collectionName, () => []);
    if (!list.contains(termId)) list.add(termId);
    await _ds.saveCollections(collections);
    return collections;
  }

  Future<Map<String, List<String>>> removeTermFromCollection(
    String collectionName,
    String termId,
  ) async {
    final collections = await getCollections();
    collections[collectionName]?.remove(termId);
    await _ds.saveCollections(collections);
    return collections;
  }

  Future<Map<String, List<String>>> createCollection(String name) async {
    final collections = await getCollections();
    collections.putIfAbsent(name, () => []);
    await _ds.saveCollections(collections);
    return collections;
  }

  Future<Map<String, List<String>>> deleteCollection(String name) async {
    final collections = await getCollections();
    if (!kDefaultCollections.contains(name)) {
      collections.remove(name);
      await _ds.saveCollections(collections);
    }
    return collections;
  }

  // --- Progression parcours ---------------------------------------------------

  Future<Map<String, List<String>>> getLearningProgress() =>
      _ds.getLearningProgress();

  Future<Map<String, List<String>>> markTermCompleted(
    String pathId,
    String termId,
  ) async {
    final progress = await _ds.getLearningProgress();
    final list = progress.putIfAbsent(pathId, () => []);
    if (!list.contains(termId)) list.add(termId);
    await _ds.saveLearningProgress(progress);
    return progress;
  }

  Future<Map<String, List<String>>> unmarkTermCompleted(
    String pathId,
    String termId,
  ) async {
    final progress = await _ds.getLearningProgress();
    progress[pathId]?.remove(termId);
    await _ds.saveLearningProgress(progress);
    return progress;
  }

  // --- Quiz --------------------------------------------------------------

  Future<List<QuizResult>> getQuizResults() => _ds.getQuizResults();

  Future<void> addQuizResult(QuizResult result) => _ds.addQuizResult(result);

  // --- Préférences ---------------------------------------------------------

  Future<String?> getThemeMode() => _ds.getThemeMode();

  Future<void> setThemeMode(String mode) => _ds.setThemeMode(mode);

  Future<bool> isOnboardingDone() => _ds.isOnboardingDone();

  Future<void> setOnboardingDone(bool done) => _ds.setOnboardingDone(done);

  Future<Set<String>> getAiConsents() => _ds.getAiConsents();

  Future<void> saveAiConsents(Set<String> providers) =>
      _ds.saveAiConsents(providers);

  Future<String?> getSelectedAiProvider() => _ds.getSelectedAiProvider();

  Future<void> setSelectedAiProvider(String providerId) =>
      _ds.setSelectedAiProvider(providerId);
}
