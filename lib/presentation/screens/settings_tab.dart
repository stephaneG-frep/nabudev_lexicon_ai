import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';
import '../../data/ai/ai_provider_type.dart';

class SettingsTab extends ConsumerStatefulWidget {
  const SettingsTab({super.key});

  @override
  ConsumerState<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<SettingsTab> {
  final _apiKeyController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final selectedProviderAsync = ref.watch(selectedAiProviderProvider);
    final apiKeysAsync = ref.watch(apiKeysProvider);
    final activeProvider = ref.watch(aiProviderProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Apparence', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: themeModeAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Erreur : $err'),
              ),
              data: (mode) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  expandedInsets: EdgeInsets.zero,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: _ThemeLabel('Système'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: _ThemeLabel('Clair'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: _ThemeLabel('Sombre'),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (selection) => ref
                      .read(themeModeProvider.notifier)
                      .setMode(selection.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Intelligence artificielle',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fournisseur actif : ${activeProvider.providerName}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Le lexique fonctionne entièrement sans clé API. Choisis un "
                    "fournisseur et ajoute sa clé pour débloquer les explications "
                    "approfondies et comparaisons générées par l'IA.",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  selectedProviderAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: LinearProgressIndicator(),
                    ),
                    error: (err, _) => Text('Erreur : $err'),
                    data: (selected) {
                      final keys = apiKeysAsync.value ?? const {};
                      final hasKey = keys.containsKey(selected.id);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RadioGroup<AIProviderType>(
                            groupValue: selected,
                            onChanged: (value) {
                              if (value == null) return;
                              ref
                                  .read(selectedAiProviderProvider.notifier)
                                  .setProvider(value);
                              _apiKeyController.clear();
                            },
                            child: Column(
                              children: [
                                for (final type in AIProviderType.values)
                                  RadioListTile<AIProviderType>(
                                    contentPadding: EdgeInsets.zero,
                                    value: type,
                                    title: Row(
                                      children: [
                                        Expanded(child: Text(type.label)),
                                        if (keys.containsKey(type.id))
                                          const Icon(
                                            Icons.check_circle,
                                            size: 16,
                                            color: Colors.green,
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _apiKeyController,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              labelText: 'Clé API — ${selected.label}',
                              hintText: hasKey ? 'Clé déjà enregistrée' : null,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              FilledButton(
                                onPressed: () async {
                                  final key = _apiKeyController.text.trim();
                                  if (key.isEmpty) return;
                                  await ref
                                      .read(apiKeysProvider.notifier)
                                      .setKey(selected, key);
                                  _apiKeyController.clear();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Clé API enregistrée.'),
                                    ),
                                  );
                                },
                                child: const Text('Enregistrer'),
                              ),
                              TextButton(
                                onPressed: !hasKey
                                    ? null
                                    : () async {
                                        await ref
                                            .read(apiKeysProvider.notifier)
                                            .setKey(selected, null);
                                        _apiKeyController.clear();
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Clé API supprimée.'),
                                          ),
                                        );
                                      },
                                child: const Text('Supprimer'),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Confidentialité', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text("Redemander avant d'envoyer un texte à l'IA"),
              subtitle: const Text(
                'Annule les choix « Ne plus me demander » enregistrés.',
              ),
              enabled: ref.watch(aiConsentProvider).value?.isNotEmpty ?? false,
              onTap: () => ref.read(aiConsentProvider.notifier).reset(),
            ),
          ),
          const SizedBox(height: 24),
          Text('Données', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Effacer l\'historique de consultation'),
              onTap: () async {
                await ref.read(historyProvider.notifier).clear();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Historique effacé.')),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final termsAsync = ref.watch(termsLoaderProvider);
              return Text(
                termsAsync.maybeWhen(
                  data: (terms) =>
                      '${terms.length} termes chargés dans le lexique local.',
                  orElse: () => '',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Libellé toujours sur une ligne : il rétrécit si la police du téléphone est
/// trop grande, au lieu de couper le mot.
class _ThemeLabel extends StatelessWidget {
  const _ThemeLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}
