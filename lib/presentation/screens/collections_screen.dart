import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';
import '../../data/repositories/user_data_repository.dart';
import '../widgets/term_card.dart';
import 'term_detail_screen.dart';

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  Future<void> _createCollection(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle collection'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nom de la collection'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(collectionsProvider.notifier).create(name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionsAsync = ref.watch(collectionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Collections'),
        actions: [
          IconButton(
            tooltip: 'Créer une collection',
            icon: const Icon(Icons.add),
            onPressed: () => _createCollection(context, ref),
          ),
        ],
      ),
      body: collectionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erreur : $err')),
        data: (collections) {
          final names = collections.keys.toList();
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: names.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final name = names[index];
              final count = collections[name]?.length ?? 0;
              final isDefault = kDefaultCollections.contains(name);
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(name),
                  subtitle: Text('$count terme${count > 1 ? 's' : ''}'),
                  trailing: isDefault
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => ref
                              .read(collectionsProvider.notifier)
                              .delete(name),
                        ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CollectionDetailScreen(collectionName: name),
                    ),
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

class CollectionDetailScreen extends ConsumerWidget {
  const CollectionDetailScreen({super.key, required this.collectionName});

  final String collectionName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionsAsync = ref.watch(collectionsProvider);
    final repo = ref.watch(termRepositoryProvider);
    final termIds = collectionsAsync.value?[collectionName] ?? const [];
    final terms = termIds.map(repo.byId).whereType().toList();

    return Scaffold(
      appBar: AppBar(title: Text(collectionName)),
      body: terms.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aucun terme dans cette collection pour le moment.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: terms.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final term = terms[index];
                return Dismissible(
                  key: ValueKey(term.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) => ref
                      .read(collectionsProvider.notifier)
                      .removeTerm(collectionName, term.id),
                  child: TermCard(
                    term: term,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TermDetailScreen(termId: term.id),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
