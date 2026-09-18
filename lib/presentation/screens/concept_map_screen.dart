import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/categories.dart';
import '../../core/providers/repository_providers.dart';
import '../../data/models/dev_term.dart';
import 'term_detail_screen.dart';

class ConceptMapScreen extends ConsumerWidget {
  const ConceptMapScreen({super.key, required this.termId});

  final String termId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(termRepositoryProvider);
    final term = repo.byId(termId);

    if (term == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Terme introuvable.')),
      );
    }

    final related = repo.relatedOf(term);
    final category = categoryById(term.category);

    return Scaffold(
      appBar: AppBar(title: const Text('🕸️ Carte des concepts')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RootNode(term: term, category: category),
          const SizedBox(height: 8),
          if (related.isEmpty)
            const Padding(
              padding: EdgeInsets.only(left: 24, top: 12),
              child: Text('Aucun terme lié référencé pour celui-ci.'),
            )
          else
            for (final child in related)
              _BranchNode(term: child, parentId: term.id),
          const SizedBox(height: 20),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TermDetailScreen(termId: term.id),
                ),
              ),
              icon: const Icon(Icons.article_outlined),
              label: const Text('Voir la fiche complète'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RootNode extends StatelessWidget {
  const _RootNode({required this.term, required this.category});

  final DevTerm term;
  final CategoryInfo category;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: category.gradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${category.emoji} ${term.name}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            term.shortDefinition,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _BranchNode extends ConsumerWidget {
  const _BranchNode({required this.term, required this.parentId});

  final DevTerm term;
  final String parentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = categoryById(term.category);
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Icon(Icons.subdirectory_arrow_right, size: 18),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ConceptMapScreen(termId: term.id),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Text(
                        category.emoji,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              term.name,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              term.shortDefinition,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
