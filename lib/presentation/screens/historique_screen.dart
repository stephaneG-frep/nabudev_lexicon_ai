import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';
import '../widgets/term_card.dart';
import 'term_detail_screen.dart';

class HistoriqueScreen extends ConsumerWidget {
  const HistoriqueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);
    final repo = ref.watch(termRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        actions: [
          IconButton(
            tooltip: 'Effacer l\'historique',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => ref.read(historyProvider.notifier).clear(),
          ),
        ],
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erreur : $err')),
        data: (ids) {
          final terms = ids.map(repo.byId).whereType().toList();
          if (terms.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aucun terme consulté pour le moment.\nTon historique se remplira au fil de tes lectures.',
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
