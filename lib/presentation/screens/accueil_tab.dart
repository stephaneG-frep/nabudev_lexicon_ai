import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/categories.dart';
import '../../core/providers/repository_providers.dart';
import '../../core/utils/daily_pick.dart';
import '../widgets/term_picker_sheet.dart';
import 'comparator_screen.dart';
import 'concept_map_screen.dart';
import 'decoder_screen.dart';
import 'error_explainer_screen.dart';
import 'favorites_tab.dart';
import 'term_detail_screen.dart';

class AccueilTab extends ConsumerWidget {
  const AccueilTab({super.key, required this.onNavigateToTab});

  final void Function(int tabIndex) onNavigateToTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(termRepositoryProvider);
    final terms = repo.allTerms;

    return Scaffold(
      appBar: AppBar(title: const Text('NabuDev Lexicon AI')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Bonjour 👋', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Quel terme veux-tu comprendre ?',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onNavigateToTab(1),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.search),
                    SizedBox(width: 12),
                    Text('Rechercher un mot...'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (terms.isNotEmpty) ...[
            Builder(
              builder: (context) {
                final term = terms[dailyIndex(DateTime.now(), terms.length)];
                final category = categoryById(term.category);
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TermDetailScreen(termId: term.id),
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(gradient: category.gradient),
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '💡 MOT DU JOUR',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${category.emoji} ${term.name}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            term.shortDefinition,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 10),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'Comprendre',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 18,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _ActionCard(
                emoji: '🤖',
                label: 'Demander à Nabu',
                onTap: () => onNavigateToTab(2),
              ),
              _ActionCard(
                emoji: '🔍',
                label: 'Décode une phrase',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DecoderScreen()),
                ),
              ),
              _ActionCard(
                emoji: '🐛',
                label: 'Explique une erreur',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ErrorExplainerScreen(),
                  ),
                ),
              ),
              _ActionCard(
                emoji: '⚖️',
                label: 'Comparer deux concepts',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ComparatorScreen()),
                ),
              ),
              _ActionCard(
                emoji: '🕸️',
                label: 'Carte des concepts',
                onTap: () async {
                  final picked = await showTermPickerSheet(context, terms);
                  if (picked == null || !context.mounted) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ConceptMapScreen(termId: picked),
                    ),
                  );
                },
              ),
              _ActionCard(
                emoji: '📚',
                label: 'Explorer les catégories',
                onTap: () => onNavigateToTab(1),
              ),
              _ActionCard(
                emoji: '🎯',
                label: 'Continuer mon apprentissage',
                onTap: () => onNavigateToTab(3),
              ),
              _ActionCard(
                emoji: '⭐',
                label: 'Mes favoris',
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const FavoritesTab())),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
