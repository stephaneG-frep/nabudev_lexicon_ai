import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/learning_paths.dart';
import '../../core/providers/user_data_providers.dart';
import 'learning_path_screen.dart';
import 'quiz_screen.dart';

class ApprendreTab extends ConsumerWidget {
  const ApprendreTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(learningProgressProvider);
    final progress = progressAsync.value ?? const {};

    return Scaffold(
      appBar: AppBar(title: const Text('🎓 Apprendre')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Parcours guidés',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          for (final path in kLearningPaths) ...[
            _PathCard(
              path: path,
              completedCount: progress[path.id]?.length ?? 0,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LearningPathScreen(pathId: path.id),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 16),
          Text('Quiz', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.shuffle),
              title: const Text('Quiz sur tout le lexique'),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const QuizScreen())),
            ),
          ),
          const SizedBox(height: 8),
          for (final path in kLearningPaths)
            Card(
              child: ListTile(
                leading: Text(path.emoji, style: const TextStyle(fontSize: 20)),
                title: Text('Quiz : ${path.title}'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(pathId: path.id),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({
    required this.path,
    required this.completedCount,
    required this.onTap,
  });

  final LearningPath path;
  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = path.termIds.length;
    final ratio = total == 0 ? 0.0 : completedCount / total;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(path.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      path.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text('$completedCount/$total'),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: ratio, minHeight: 6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
