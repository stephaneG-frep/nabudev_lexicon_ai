import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz_models.dart';

/// Accès bas niveau à SharedPreferences pour toutes les données mutables
/// de l'utilisateur (favoris, historique, collections, progression, quiz,
/// préférences). Le dataset du lexique lui-même reste dans les assets.
class UserPrefsDataSource {
  static const _kFavorites = 'favorites';
  static const _kHistory = 'history';
  static const _kCollections = 'collections';
  static const _kLearningProgress = 'learning_progress';
  static const _kQuizResults = 'quiz_results';
  static const _kThemeMode = 'theme_mode';
  static const _kOnboardingDone = 'onboarding_done';
  static const _kSelectedAiProvider = 'selected_ai_provider';
  static const _kAiConsents = 'ai_consents';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  // --- Favoris ---------------------------------------------------------

  Future<Set<String>> getFavorites() async {
    final prefs = await _prefs;
    return (prefs.getStringList(_kFavorites) ?? const []).toSet();
  }

  Future<void> saveFavorites(Set<String> ids) async {
    final prefs = await _prefs;
    await prefs.setStringList(_kFavorites, ids.toList());
  }

  // --- Historique --------------------------------------------------------

  /// Liste d'entrées `{id, timestamp}` triée du plus récent au plus ancien.
  Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_kHistory);
    if (raw == null) return [];
    return (json.decode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveHistory(List<Map<String, dynamic>> entries) async {
    final prefs = await _prefs;
    await prefs.setString(_kHistory, json.encode(entries));
  }

  // --- Collections ---------------------------------------------------------

  /// `{ nomCollection: [ids de termes] }`
  Future<Map<String, List<String>>> getCollections() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_kCollections);
    if (raw == null) return {};
    final decoded = json.decode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, (v as List).cast<String>()));
  }

  Future<void> saveCollections(Map<String, List<String>> collections) async {
    final prefs = await _prefs;
    await prefs.setString(_kCollections, json.encode(collections));
  }

  // --- Progression parcours ---------------------------------------------

  /// `{ pathId: [ids de termes complétés] }`
  Future<Map<String, List<String>>> getLearningProgress() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_kLearningProgress);
    if (raw == null) return {};
    final decoded = json.decode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, (v as List).cast<String>()));
  }

  Future<void> saveLearningProgress(Map<String, List<String>> progress) async {
    final prefs = await _prefs;
    await prefs.setString(_kLearningProgress, json.encode(progress));
  }

  // --- Quiz ---------------------------------------------------------------

  Future<List<QuizResult>> getQuizResults() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_kQuizResults);
    if (raw == null) return [];
    return (json.decode(raw) as List)
        .map((e) => QuizResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addQuizResult(QuizResult result) async {
    final results = await getQuizResults();
    results.add(result);
    final prefs = await _prefs;
    await prefs.setString(
      _kQuizResults,
      json.encode(results.map((e) => e.toJson()).toList()),
    );
  }

  // --- Préférences --------------------------------------------------------

  Future<String?> getThemeMode() async {
    final prefs = await _prefs;
    return prefs.getString(_kThemeMode);
  }

  Future<void> setThemeMode(String mode) async {
    final prefs = await _prefs;
    await prefs.setString(_kThemeMode, mode);
  }

  Future<bool> isOnboardingDone() async {
    final prefs = await _prefs;
    return prefs.getBool(_kOnboardingDone) ?? false;
  }

  Future<void> setOnboardingDone(bool done) async {
    final prefs = await _prefs;
    await prefs.setBool(_kOnboardingDone, done);
  }

  /// Fournisseurs IA auxquels l'utilisateur accepte d'envoyer ses textes
  /// sans confirmation.
  Future<Set<String>> getAiConsents() async {
    final prefs = await _prefs;
    return (prefs.getStringList(_kAiConsents) ?? const []).toSet();
  }

  Future<void> saveAiConsents(Set<String> providers) async {
    final prefs = await _prefs;
    await prefs.setStringList(_kAiConsents, providers.toList());
  }

  Future<String?> getSelectedAiProvider() async {
    final prefs = await _prefs;
    return prefs.getString(_kSelectedAiProvider);
  }

  Future<void> setSelectedAiProvider(String providerId) async {
    final prefs = await _prefs;
    await prefs.setString(_kSelectedAiProvider, providerId);
  }
}
