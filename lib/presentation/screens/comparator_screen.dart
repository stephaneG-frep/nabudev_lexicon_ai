import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../data/ai/ai_provider.dart';
import '../../data/models/dev_term.dart';
import '../widgets/markdown_text.dart';
import '../widgets/term_picker_sheet.dart';

const List<(String, String)> kSuggestedComparisons = [
  ('sdk', 'api'),
  ('framework', 'library'),
  ('git', 'github'),
  ('compiler', 'interpreter'),
  ('frontend', 'backend'),
  ('rest', 'graphql'),
  ('sql', 'nosql'),
  ('image-docker', 'conteneur'),
  ('authentification', 'autorisation'),
  ('flutter', 'dart'),
];

class ComparatorScreen extends ConsumerStatefulWidget {
  const ComparatorScreen({super.key, this.initialTermIdA, this.initialTermIdB});

  final String? initialTermIdA;
  final String? initialTermIdB;

  @override
  ConsumerState<ComparatorScreen> createState() => _ComparatorScreenState();
}

class _ComparatorScreenState extends ConsumerState<ComparatorScreen> {
  String? _idA;
  String? _idB;
  bool _aiLoading = false;
  String? _aiAnswer;
  String? _aiError;

  @override
  void initState() {
    super.initState();
    _idA = widget.initialTermIdA;
    _idB = widget.initialTermIdB;
  }

  Future<void> _pickTerm(bool isA) async {
    final repo = ref.read(termRepositoryProvider);
    final picked = await showTermPickerSheet(context, repo.allTerms);
    if (picked == null) return;
    setState(() {
      if (isA) {
        _idA = picked;
      } else {
        _idB = picked;
      }
      _aiAnswer = null;
      _aiError = null;
    });
  }

  Future<void> _compareWithAi(DevTerm a, DevTerm b) async {
    setState(() {
      _aiLoading = true;
      _aiAnswer = null;
      _aiError = null;
    });
    final ai = ref.read(aiProviderProvider);
    try {
      final answer = await ai.compare(
        a.name,
        b.name,
        localContext:
            '${a.name} : ${a.shortDefinition}\n${b.name} : ${b.shortDefinition}',
      );
      if (!mounted) return;
      setState(() => _aiAnswer = answer);
    } on AIUnavailableException {
      if (!mounted) return;
      setState(
        () => _aiError =
            'Aucune IA configurée. Ajoute une clé API dans Profil → Réglages.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiError = 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _aiLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(termRepositoryProvider);
    final termA = _idA == null ? null : repo.byId(_idA!);
    final termB = _idB == null ? null : repo.byId(_idB!);

    return Scaffold(
      appBar: AppBar(title: const Text('⚖️ A vs B')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _TermSlot(term: termA, onTap: () => _pickTerm(true)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('vs'),
              ),
              Expanded(
                child: _TermSlot(term: termB, onTap: () => _pickTerm(false)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Comparaisons suggérées',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pair in kSuggestedComparisons)
                if (repo.byId(pair.$1) != null && repo.byId(pair.$2) != null)
                  ActionChip(
                    label: Text(
                      '${repo.byId(pair.$1)!.name} vs ${repo.byId(pair.$2)!.name}',
                    ),
                    onPressed: () => setState(() {
                      _idA = pair.$1;
                      _idB = pair.$2;
                      _aiAnswer = null;
                      _aiError = null;
                    }),
                  ),
            ],
          ),
          if (termA != null && termB != null) ...[
            const SizedBox(height: 24),
            _ComparisonTable(a: termA, b: termB),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _aiLoading ? null : () => _compareWithAi(termA, termB),
              icon: _aiLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: const Text('Approfondir avec l\'IA'),
            ),
            if (_aiError != null) ...[
              const SizedBox(height: 12),
              Text(
                _aiError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_aiAnswer != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: MarkdownText(_aiAnswer!),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _TermSlot extends StatelessWidget {
  const _TermSlot({required this.term, required this.onTap});

  final DevTerm? term;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                term == null ? Icons.add_circle_outline : Icons.check_circle,
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                term?.name ?? 'Choisir un terme',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({required this.a, required this.b});

  final DevTerm a;
  final DevTerm b;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row(context, 'Définition', a.shortDefinition, b.shortDefinition),
        _row(context, 'Catégorie', a.category, b.category),
        _row(context, 'Niveau', a.level.label, b.level.label),
        if (a.examples.isNotEmpty || b.examples.isNotEmpty)
          _row(
            context,
            'Exemples',
            a.examples.join(', '),
            b.examples.join(', '),
          ),
        if (a.commonConfusions.isNotEmpty || b.commonConfusions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'À ne pas confondre',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          for (final c in {...a.commonConfusions, ...b.commonConfusions})
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('• $c'),
            ),
        ],
      ],
    );
  }

  Widget _row(BuildContext context, String label, String left, String right) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(left)),
              const SizedBox(width: 12),
              Expanded(child: Text(right)),
            ],
          ),
        ],
      ),
    );
  }
}
