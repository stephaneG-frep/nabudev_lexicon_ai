import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/user_data_providers.dart';
import 'collections_screen.dart';
import 'favorites_tab.dart';
import 'historique_screen.dart';
import 'how_to_use_screen.dart';
import 'settings_tab.dart';

class ProfilTab extends ConsumerWidget {
  const ProfilTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesCount = ref.watch(favoritesProvider).value?.length ?? 0;
    final historyCount = ref.watch(historyProvider).value?.length ?? 0;
    final quizResults = ref.watch(quizResultsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('👤 Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (quizResults.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Derniers quiz',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    for (final result in quizResults.reversed.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '${result.category} — ${result.score}/${result.total}',
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: ListTile(
              leading: const Icon(Icons.favorite_outline),
              title: const Text('Favoris'),
              trailing: Text('$favoritesCount'),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const FavoritesTab())),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Historique'),
              trailing: Text('$historyCount'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoriqueScreen()),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('Collections'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CollectionsScreen()),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Réglages'),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const SettingsTab())),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Comment utiliser l\'application ?'),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const HowToUseScreen())),
            ),
          ),
        ],
      ),
    );
  }
}
