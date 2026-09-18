import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stockage sécurisé des clés API IA saisies par l'utilisateur, une par
/// fournisseur. Jamais de clé en dur dans le dépôt : les clés n'existent
/// que dans le keystore/keychain du téléphone de l'utilisateur.
class SecureKeyDataSource {
  SecureKeyDataSource({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _keyPrefix = 'nabu_ai_api_key_';

  final FlutterSecureStorage _storage;

  Future<String?> getApiKey(String providerId) =>
      _storage.read(key: '$_keyPrefix$providerId');

  Future<void> setApiKey(String providerId, String? key) async {
    final storageKey = '$_keyPrefix$providerId';
    if (key == null || key.isEmpty) {
      await _storage.delete(key: storageKey);
    } else {
      await _storage.write(key: storageKey, value: key);
    }
  }

  /// Charge les clés déjà configurées parmi [providerIds] ; les fournisseurs
  /// sans clé enregistrée sont simplement absents du résultat.
  Future<Map<String, String>> getAllApiKeys(List<String> providerIds) async {
    final result = <String, String>{};
    for (final id in providerIds) {
      final value = await getApiKey(id);
      if (value != null && value.isNotEmpty) result[id] = value;
    }
    return result;
  }
}
