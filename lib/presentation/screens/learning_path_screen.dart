import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/learning_paths.dart';
import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';
import 'quiz_screen.dart';
import 'term_detail_screen.dart';

class LearningPathScreen extends ConsumerWidget {
  const LearningPathScreen({super.key, required this.pathId});

  final String pathId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = learningPathById(pathId);
    if (path == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Parcours introuvable.')),
      );
    }

    final repo = ref.watch(termRepositoryProvider);
    final terms = path.termIds.map(repo.byId).whereType().toList();
    final progressAsync = ref.watch(learningProgressProvider);
    final completed = progressAsync.value?[path.id]?.toSet() ?? <String>{};

    return Scaffold(
      appBar: AppBar(title: Text('${path.emoji} ${path.title}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: terms.isEmpty ? 0 : completed.length / terms.length,
          ),
          const SizedBox(height: 8),
          Text('${completed.length} / ${terms.length} termes maîtrisés'),
          const SizedBox(height: 16),
          for (var i = 0; i < terms.length; i++) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(terms[i].name),
                subtitle: Text(
                  terms[i].shortDefinition,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Checkbox(
                  value: completed.contains(terms[i].id),
                  onChanged: (checked) => ref
                      .read(learningProgressProvider.notifier)
                      .setCompleted(
                        path.id,
                        terms[i].id,
                        completed: checked ?? false,
                      ),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TermDetailScreen(termId: terms[i].id),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => QuizScreen(pathId: path.id)),
            ),
            icon: const Icon(Icons.quiz),
            label: const Text('Tester mes connaissances sur ce parcours'),
          ),
        ],
      ),
    );
  }
}
