import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/categories.dart';
import '../../core/constants/learning_paths.dart';
import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';
import '../../core/utils/quiz_generator.dart';
import '../../data/models/dev_term.dart';
import '../../data/models/quiz_models.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, this.categoryId, this.pathId});

  final String? categoryId;
  final String? pathId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  List<QuizQuestion> _questions = const [];
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;
  bool _saved = false;
  bool _ready = false;

  String get _label {
    if (widget.categoryId != null) {
      return categoryById(widget.categoryId!).label;
    }
    if (widget.pathId != null) {
      return learningPathById(widget.pathId!)?.title ?? 'Quiz';
    }
    return 'Lexique complet';
  }

  void _buildQuiz(List<DevTerm> allTerms) {
    List<DevTerm> pool = allTerms;
    if (widget.categoryId != null) {
      pool = allTerms.where((t) => t.category == widget.categoryId).toList();
    } else if (widget.pathId != null) {
      final path = learningPathById(widget.pathId!);
      if (path != null) {
        final ids = path.termIds.toSet();
        pool = allTerms.where((t) => ids.contains(t.id)).toList();
      }
    }
    _questions = QuizGenerator().generate(pool, count: 8);
    _ready = true;
  }

  void _select(int optionIndex) {
    if (_answered) return;
    final question = _questions[_index];
    setState(() {
      _selected = optionIndex;
      _answered = true;
      if (optionIndex == question.correctIndex) _score++;
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
  }

  Future<void> _finish() async {
    if (_saved) {
      setState(() {});
      return;
    }
    _saved = true;
    await ref
        .read(quizResultsProvider.notifier)
        .addResult(
          QuizResult(
            date: DateTime.now(),
            category: _label,
            score: _score,
            total: _questions.length,
          ),
        );
    setState(() {});
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
      _answered = false;
      _saved = false;
      _ready = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final terms = ref.watch(termsLoaderProvider).value ?? const [];
    if (!_ready && terms.isNotEmpty) {
      _buildQuiz(terms);
    }

    if (_questions.length < 4) {
      return Scaffold(
        appBar: AppBar(title: Text('Quiz — $_label')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Pas assez de termes dans cette sélection pour générer un quiz.',
            ),
          ),
        ),
      );
    }

    final isFinished = _index + 1 >= _questions.length && _answered && _saved;
    if (isFinished) {
      return _ResultScreen(
        score: _score,
        total: _questions.length,
        onRestart: _restart,
      );
    }

    final question = _questions[_index];
    return Scaffold(
      appBar: AppBar(title: Text('Quiz — $_label')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: (_index + 1) / _questions.length),
            const SizedBox(height: 8),
            Text(
              'Question ${_index + 1} / ${_questions.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 16),
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: question.options.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final isCorrect = i == question.correctIndex;
                  final isSelected = i == _selected;
                  Color? color;
                  if (_answered) {
                    if (isCorrect) {
                      color = Colors.green.withValues(alpha: 0.18);
                    } else if (isSelected) {
                      color = Colors.red.withValues(alpha: 0.18);
                    }
                  }
                  return Card(
                    color: color,
                    child: ListTile(
                      title: Text(question.options[i]),
                      trailing: _answered && isCorrect
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : (_answered && isSelected
                                ? const Icon(Icons.cancel, color: Colors.red)
                                : null),
                      onTap: () => _select(i),
                    ),
                  );
                },
              ),
            ),
            if (_answered) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(question.explanation),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _index + 1 >= _questions.length ? _finish : _next,
                child: Text(
                  _index + 1 >= _questions.length
                      ? 'Voir le score'
                      : 'Question suivante',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultScreen extends StatelessWidget {
  const _ResultScreen({
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : score / total;
    return Scaffold(
      appBar: AppBar(title: const Text('Résultat')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ratio >= 0.7 ? '🎉' : (ratio >= 0.4 ? '💪' : '📚'),
                style: const TextStyle(fontSize: 56),
              ),
              const SizedBox(height: 16),
              Text(
                '$score / $total bonnes réponses',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onRestart,
                child: const Text('Refaire un quiz'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
