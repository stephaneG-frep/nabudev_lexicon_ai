import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/categories.dart';
import '../../core/providers/repository_providers.dart';
import '../widgets/category_card.dart';
import '../widgets/term_card.dart';
import 'category_terms_screen.dart';
import 'term_detail_screen.dart';

class LexiqueTab extends ConsumerStatefulWidget {
  const LexiqueTab({super.key});

  @override
  ConsumerState<LexiqueTab> createState() => _LexiqueTabState();
}

class _LexiqueTabState extends ConsumerState<LexiqueTab> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(termRepositoryProvider);
    final results = _query.trim().isEmpty ? const [] : repo.search(_query);
    final categoriesWithTerms = kCategories
        .where((c) => repo.byCategory(c.id).isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('📚 Lexique')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cherche un terme, un tag, une techno…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _query.trim().isEmpty
                  ? GridView.builder(
                      itemCount: categoriesWithTerms.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.05,
                          ),
                      itemBuilder: (context, index) {
                        final category = categoriesWithTerms[index];
                        return CategoryCard(
                          category: category,
                          termCount: repo.byCategory(category.id).length,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  CategoryTermsScreen(categoryId: category.id),
                            ),
                          ),
                        );
                      },
                    )
                  : results.isEmpty
                  ? const Center(child: Text('Aucun résultat.'))
                  : ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final term = results[index];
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
            ),
          ],
        ),
      ),
    );
  }
}
