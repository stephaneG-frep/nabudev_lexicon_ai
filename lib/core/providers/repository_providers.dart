import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ai/ai_provider.dart';
import '../../data/ai/ai_provider_factory.dart';
import '../../data/ai/ai_provider_type.dart';
import '../../data/datasources/secure_key_datasource.dart';
import '../../data/models/dev_term.dart';
import '../../data/repositories/term_repository.dart';
import '../../data/repositories/user_data_repository.dart';

final termRepositoryProvider = Provider<TermRepository>((ref) {
  return TermRepository();
});

/// Charge le dataset une seule fois ; les écrans attendent cet état avant
/// d'afficher le lexique (voir écran de démarrage).
final termsLoaderProvider = FutureProvider<List<DevTerm>>((ref) async {
  final repo = ref.watch(termRepositoryProvider);
  await repo.load();
  return repo.allTerms;
});

final userDataRepositoryProvider = Provider<UserDataRepository>((ref) {
  return UserDataRepository();
});

final secureKeyDataSourceProvider = Provider<SecureKeyDataSource>((ref) {
  return SecureKeyDataSource();
});

/// Clés API enregistrées, indexées par [AIProviderType.id]. Un fournisseur
/// absent de la map n'a simplement pas encore été configuré.
class ApiKeysNotifier extends AsyncNotifier<Map<String, String>> {
  @override
  Future<Map<String, String>> build() {
    return ref
        .read(secureKeyDataSourceProvider)
        .getAllApiKeys(AIProviderType.values.map((t) => t.id).toList());
  }

  Future<void> setKey(AIProviderType type, String? key) async {
    await ref.read(secureKeyDataSourceProvider).setApiKey(type.id, key);
    final updated = Map<String, String>.from(state.value ?? const {});
    final trimmed = key?.trim() ?? '';
    if (trimmed.isEmpty) {
      updated.remove(type.id);
    } else {
      updated[type.id] = trimmed;
    }
    state = AsyncData(updated);
  }
}

final apiKeysProvider =
    AsyncNotifierProvider<ApiKeysNotifier, Map<String, String>>(
      ApiKeysNotifier.new,
    );

/// Fournisseur IA choisi par l'utilisateur dans les réglages (Anthropic par
/// défaut).
class SelectedAiProviderNotifier extends AsyncNotifier<AIProviderType> {
  @override
  Future<AIProviderType> build() async {
    final raw = await ref
        .read(userDataRepositoryProvider)
        .getSelectedAiProvider();
    return AIProviderType.fromId(raw);
  }

  Future<void> setProvider(AIProviderType type) async {
    await ref.read(userDataRepositoryProvider).setSelectedAiProvider(type.id);
    state = AsyncData(type);
  }
}

final selectedAiProviderProvider =
    AsyncNotifierProvider<SelectedAiProviderNotifier, AIProviderType>(
      SelectedAiProviderNotifier.new,
    );

/// Fournisseur IA courant : construit à partir du fournisseur sélectionné et
/// de sa clé API ; retombe automatiquement sur le mode local si la clé
/// correspondante n'est pas configurée. L'UI n'a jamais besoin de connaître
/// l'implémentation concrète.
final aiProviderProvider = Provider<AIProvider>((ref) {
  final selected =
      ref.watch(selectedAiProviderProvider).value ?? AIProviderType.anthropic;
  final keys = ref.watch(apiKeysProvider).value ?? const {};
  return buildAiProvider(selected, keys[selected.id]);
});
