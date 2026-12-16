import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/categories.dart';
import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';
import '../../data/ai/ai_provider.dart';
import '../../data/models/dev_term.dart';
import '../widgets/markdown_text.dart';

class TermDetailScreen extends ConsumerStatefulWidget {
  const TermDetailScreen({super.key, required this.termId});

  final String termId;

  @override
  ConsumerState<TermDetailScreen> createState() => _TermDetailScreenState();
}

class _TermDetailScreenState extends ConsumerState<TermDetailScreen> {
  bool _aiLoading = false;
  String? _aiAnswer;
  String? _aiError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyProvider.notifier).addTerm(widget.termId);
    });
  }

  Future<void> _askAi(DevTerm term) async {
    final ai = ref.read(aiProviderProvider);
    setState(() {
      _aiLoading = true;
      _aiError = null;
      _aiAnswer = null;
    });
    try {
      final answer = await ai.explain(
        termName: term.name,
        localContext: term.technicalExplanation,
        level: term.level.label,
      );
      if (!mounted) return;
      setState(() => _aiAnswer = answer);
    } on AIUnavailableException {
      if (!mounted) return;
      setState(
        () => _aiError =
            "Aucune IA configurée. Ajoute une clé API dans Réglages.",
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiError = 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _aiLoading = false);
    }
  }

  Future<void> _showCollectionPicker(
    BuildContext context,
    String termId,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Consumer(
        builder: (context, sheetRef, _) {
          final collectionsAsync = sheetRef.watch(collectionsProvider);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: collectionsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Text('Erreur : $err'),
                data: (collections) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ajouter à une collection',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final name in collections.keys)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(name),
                        value: collections[name]?.contains(termId) ?? false,
                        onChanged: (checked) {
                          final notifier = sheetRef.read(
                            collectionsProvider.notifier,
                          );
                          if (checked ?? false) {
                            notifier.addTerm(name, termId);
                          } else {
                            notifier.removeTerm(name, termId);
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(termRepositoryProvider);
    final term = repo.byId(widget.termId);

    if (term == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Terme introuvable.')),
      );
    }

    final category = categoryById(term.category);
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.value?.contains(term.id) ?? false;
    final related = repo.relatedOf(term);

    return Scaffold(
      appBar: AppBar(
        title: Text(term.name),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () =>
                ref.read(favoritesProvider.notifier).toggle(term.id),
          ),
          IconButton(
            tooltip: 'Ajouter à une collection',
            icon: const Icon(Icons.playlist_add),
            onPressed: () => _showCollectionPicker(context, term.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: category.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${category.emoji} ${category.label}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Chip(label: Text('${term.level.emoji} ${term.level.label}')),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            term.shortDefinition,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          _Section(
            title: '💬 Explication simple',
            body: term.simpleExplanation,
          ),
          _Section(
            title: '🔬 Explication technique',
            body: term.technicalExplanation,
          ),
          if (term.analogy != null)
            _Section(title: '🧩 Analogie', body: term.analogy!),
          if (term.whatFor != null)
            _Section(title: '🎯 À quoi ça sert', body: term.whatFor!),
          if (term.whereEncountered != null)
            _Section(
              title: '📍 Où on le rencontre',
              body: term.whereEncountered!,
            ),
          if (term.examples.isNotEmpty)
            _ChipSection(title: '📎 Exemples', values: term.examples),
          if (term.technologies.isNotEmpty)
            _ChipSection(
              title: '🛠️ Technologies liées',
              values: term.technologies,
            ),
          for (final example in term.codeExamples)
            _CodeExampleCard(
              language: example.language,
              code: example.code,
              caption: example.caption,
            ),
          if (term.commonConfusions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '⚠️ Confusions fréquentes',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final confusion in term.commonConfusions)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('• $confusion'),
              ),
          ],
          if (related.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '🔗 Termes liés',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in related)
                  ActionChip(
                    label: Text(r.name),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TermDetailScreen(termId: r.id),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _aiLoading ? null : () => _askAi(term),
            icon: _aiLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: const Text("Demander plus de détails à l'IA"),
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
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(body, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ChipSection extends StatelessWidget {
  const _ChipSection({required this.title, required this.values});

  final String title;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final v in values) Chip(label: Text(v))],
          ),
        ],
      ),
    );
  }
}

class _CodeExampleCard extends StatelessWidget {
  const _CodeExampleCard({
    required this.language,
    required this.code,
    this.caption,
  });

  final String language;
  final String code;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (caption != null) ...[
            Text(caption!, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              code,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
