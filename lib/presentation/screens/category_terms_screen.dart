import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/categories.dart';
import '../../core/providers/repository_providers.dart';
import '../widgets/term_card.dart';
import 'term_detail_screen.dart';

class CategoryTermsScreen extends ConsumerWidget {
  const CategoryTermsScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = categoryById(categoryId);
    final repo = ref.watch(termRepositoryProvider);
    final terms = repo.byCategory(categoryId);

    return Scaffold(
      appBar: AppBar(title: Text('${category.emoji} ${category.label}')),
      body: terms.isEmpty
          ? const Center(
              child: Text('Aucun terme dans cette catégorie pour le moment.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: terms.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final term = terms[index];
                return TermCard(
                  term: term,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TermDetailScreen(termId: term.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
