import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/quiz_models.dart';
import 'repository_providers.dart';

// --- Favoris -----------------------------------------------------------

class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() {
    return ref.read(userDataRepositoryProvider).getFavorites();
  }

  Future<void> toggle(String termId) async {
    final repo = ref.read(userDataRepositoryProvider);
    state = AsyncData(await repo.toggleFavorite(termId));
  }

  bool isFavorite(String termId) => state.value?.contains(termId) ?? false;
}

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

// --- Historique ----------------------------------------------------------

class HistoryNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() {
    return ref.read(userDataRepositoryProvider).getHistoryIds();
  }

  Future<void> addTerm(String termId) async {
    final repo = ref.read(userDataRepositoryProvider);
    await repo.addToHistory(termId);
    state = AsyncData(await repo.getHistoryIds());
  }

  Future<void> clear() async {
    final repo = ref.read(userDataRepositoryProvider);
    await repo.clearHistory();
    state = const AsyncData([]);
  }
}

final historyProvider = AsyncNotifierProvider<HistoryNotifier, List<String>>(
  HistoryNotifier.new,
);

// --- Collections -----------------------------------------------------------

class CollectionsNotifier extends AsyncNotifier<Map<String, List<String>>> {
  @override
  Future<Map<String, List<String>>> build() {
    return ref.read(userDataRepositoryProvider).getCollections();
  }

  Future<void> addTerm(String collection, String termId) async {
    final repo = ref.read(userDataRepositoryProvider);
    state = AsyncData(await repo.addTermToCollection(collection, termId));
  }

  Future<void> removeTerm(String collection, String termId) async {
    final repo = ref.read(userDataRepositoryProvider);
    state = AsyncData(await repo.removeTermFromCollection(collection, termId));
  }

  Future<void> create(String name) async {
    final repo = ref.read(userDataRepositoryProvider);
    state = AsyncData(await repo.createCollection(name));
  }

  Future<void> delete(String name) async {
    final repo = ref.read(userDataRepositoryProvider);
    state = AsyncData(await repo.deleteCollection(name));
  }
}

final collectionsProvider =
    AsyncNotifierProvider<CollectionsNotifier, Map<String, List<String>>>(
      CollectionsNotifier.new,
    );

// --- Progression parcours ------------------------------------------------

class LearningProgressNotifier
    extends AsyncNotifier<Map<String, List<String>>> {
  @override
  Future<Map<String, List<String>>> build() {
    return ref.read(userDataRepositoryProvider).getLearningProgress();
  }

  Future<void> setCompleted(
    String pathId,
    String termId, {
    required bool completed,
  }) async {
    final repo = ref.read(userDataRepositoryProvider);
    state = AsyncData(
      completed
          ? await repo.markTermCompleted(pathId, termId)
          : await repo.unmarkTermCompleted(pathId, termId),
    );
  }
}

final learningProgressProvider =
    AsyncNotifierProvider<LearningProgressNotifier, Map<String, List<String>>>(
      LearningProgressNotifier.new,
    );

// --- Quiz ------------------------------------------------------------------

class QuizResultsNotifier extends AsyncNotifier<List<QuizResult>> {
  @override
  Future<List<QuizResult>> build() {
    return ref.read(userDataRepositoryProvider).getQuizResults();
  }

  Future<void> addResult(QuizResult result) async {
    final repo = ref.read(userDataRepositoryProvider);
    await repo.addQuizResult(result);
    state = AsyncData(await repo.getQuizResults());
  }
}

final quizResultsProvider =
    AsyncNotifierProvider<QuizResultsNotifier, List<QuizResult>>(
      QuizResultsNotifier.new,
    );

// --- Thème -------------------------------------------------------------

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final raw = await ref.read(userDataRepositoryProvider).getThemeMode();
    return _fromKey(raw);
  }

  Future<void> setMode(ThemeMode mode) async {
    await ref.read(userDataRepositoryProvider).setThemeMode(mode.name);
    state = AsyncData(mode);
  }

  ThemeMode _fromKey(String? key) {
    return ThemeMode.values.firstWhere(
      (m) => m.name == key,
      orElse: () => ThemeMode.system,
    );
  }
}

final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

// --- Onboarding ------------------------------------------------------------

class OnboardingNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.read(userDataRepositoryProvider).isOnboardingDone();
  }

  Future<void> complete() async {
    await ref.read(userDataRepositoryProvider).setOnboardingDone(true);
    state = const AsyncData(true);
  }
}

final onboardingDoneProvider = AsyncNotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

// --- Accord d'envoi à l'IA -------------------------------------------------

class AiConsentNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() {
    return ref.read(userDataRepositoryProvider).getAiConsents();
  }

  Future<void> accept(String provider) =>
      _save({...?state.value, provider});

  Future<void> reset() => _save({});

  Future<void> _save(Set<String> providers) async {
    await ref.read(userDataRepositoryProvider).saveAiConsents(providers);
    state = AsyncData(providers);
  }
}

final aiConsentProvider = AsyncNotifierProvider<AiConsentNotifier, Set<String>>(
  AiConsentNotifier.new,
);
