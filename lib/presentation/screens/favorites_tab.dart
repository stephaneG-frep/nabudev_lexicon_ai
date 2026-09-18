import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';
import '../widgets/term_card.dart';
import 'term_detail_screen.dart';

class FavoritesTab extends ConsumerWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final repo = ref.watch(termRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favoris')),
      body: favoritesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erreur : $err')),
        data: (ids) {
          final terms = ids.map(repo.byId).whereType().toList();
          if (terms.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aucun favori pour le moment.\nAppuie sur le cœur d\'une fiche pour l\'ajouter ici.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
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
          );
        },
      ),
    );
  }
}
