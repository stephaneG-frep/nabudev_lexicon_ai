enum DifficultyLevel {
  beginner('beginner', 'Débutant', '🟢'),
  intermediate('intermediate', 'Intermédiaire', '🟠'),
  advanced('advanced', 'Avancé', '🔴');

  const DifficultyLevel(this.key, this.label, this.emoji);

  final String key;
  final String label;
  final String emoji;

  static DifficultyLevel fromKey(String key) {
    return DifficultyLevel.values.firstWhere(
      (level) => level.key == key,
      orElse: () => DifficultyLevel.beginner,
    );
  }
}
