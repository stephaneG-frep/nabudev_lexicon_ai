import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/providers/user_data_providers.dart';

/// Demande l'accord de l'utilisateur avant d'envoyer un texte qu'il a saisi
/// ou collé au fournisseur IA actif. Retourne true si l'envoi est accepté.
///
/// Le choix « ne plus demander » vaut pour un seul fournisseur : en changer
/// repose la question, puisque le destinataire du texte n'est plus le même.
Future<bool> confirmAiSend(BuildContext context, WidgetRef ref) async {
  final provider = ref.read(aiProviderProvider).providerName;
  final accepted = await ref.read(aiConsentProvider.future);
  if (accepted.contains(provider)) return true;
  if (!context.mounted) return false;

  final remember = await showDialog<bool>(
    context: context,
    builder: (_) => _AiConsentDialog(provider: provider),
  );
  if (remember == null) return false;
  if (remember) await ref.read(aiConsentProvider.notifier).accept(provider);
  return true;
}

/// Se ferme avec null en cas de refus, sinon avec l'état de la case
/// « ne plus demander ».
class _AiConsentDialog extends StatefulWidget {
  const _AiConsentDialog({required this.provider});

  final String provider;

  @override
  State<_AiConsentDialog> createState() => _AiConsentDialogState();
}

class _AiConsentDialogState extends State<_AiConsentDialog> {
  bool _remember = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text('Envoyer à ${widget.provider} ?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ton texte va quitter ton téléphone pour être analysé par '
            '${widget.provider}.\n\n'
            "Vérifie qu'il ne contient ni mot de passe, ni clé API, ni donnée "
            "personnelle ou confidentielle. Les messages d'erreur en "
            'contiennent parfois.',
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Ne plus me demander pour ce fournisseur'),
            value: _remember,
            onChanged: (value) => setState(() => _remember = value ?? false),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Ne pas envoyer'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_remember),
          child: const Text('Envoyer'),
        ),
      ],
    );
  }
}
