class LearningPath {
  const LearningPath({
    required this.id,
    required this.title,
    required this.emoji,
    required this.termIds,
  });

  final String id;
  final String title;
  final String emoji;
  final List<String> termIds;
}

/// Parcours guidés couvrant les cinq grands thèmes du lexique. Les listes de
/// termes suivent un ordre pédagogique progressif (des bases vers les
/// notions plus avancées).
const List<LearningPath> kLearningPaths = [
  LearningPath(
    id: 'flutter',
    title: 'Comprendre Flutter',
    emoji: '💙',
    termIds: [
      'dart',
      'widget',
      'buildcontext',
      'state-management',
      'package',
      'dependency',
      'sdk',
      'gradle',
      'apk',
    ],
  ),
  LearningPath(
    id: 'git',
    title: 'Comprendre Git',
    emoji: '🔀',
    termIds: [
      'depot',
      'commit',
      'branche',
      'merge',
      'remote',
      'push',
      'pull',
      'pull-request',
    ],
  ),
  LearningPath(
    id: 'api',
    title: 'Comprendre les API',
    emoji: '🔌',
    termIds: [
      'http',
      'request',
      'response',
      'endpoint',
      'json',
      'rest',
      'authentification',
      'jwt',
    ],
  ),
  LearningPath(
    id: 'devops',
    title: 'Comprendre DevOps',
    emoji: '⚙️',
    termIds: [
      'build',
      'artifact',
      'ci-cd',
      'pipeline',
      'docker',
      'deploiement',
      'staging',
      'production',
    ],
  ),
  LearningPath(
    id: 'ia',
    title: "Comprendre l'IA",
    emoji: '🤖',
    termIds: [
      'machine-learning',
      'reseau-de-neurones',
      'transformer',
      'token',
      'llm',
      'prompt',
      'embedding',
      'rag',
      'ai-agent',
    ],
  ),
];

LearningPath? learningPathById(String id) {
  for (final path in kLearningPaths) {
    if (path.id == id) return path;
  }
  return null;
}
