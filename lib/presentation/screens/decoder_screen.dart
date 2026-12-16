import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/utils/term_detector.dart';
import '../../data/ai/ai_provider.dart';
import '../../data/models/dev_term.dart';
import '../widgets/ai_consent.dart';
import '../widgets/markdown_text.dart';
import 'term_detail_screen.dart';

class DecoderScreen extends ConsumerStatefulWidget {
  const DecoderScreen({super.key});

  @override
  ConsumerState<DecoderScreen> createState() => _DecoderScreenState();
}

class _DecoderScreenState extends ConsumerState<DecoderScreen> {
  final _controller = TextEditingController();
  List<DevTerm>? _detected;
  bool _aiLoading = false;
  String? _aiAnswer;
  String? _aiError;

  Future<void> _decode() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final allTerms = ref.read(termsLoaderProvider).value ?? const [];
    setState(() {
      _detected = detectTerms(text, allTerms);
      _aiAnswer = null;
      _aiError = null;
    });

    final ai = ref.read(aiProviderProvider);
    if (ai.isAvailable && !await confirmAiSend(context, ref)) {
      if (!mounted) return;
      setState(
        () => _aiError =
            "Texte non envoyé à l'IA. Les termes détectés restent disponibles.",
      );
      return;
    }
    if (!mounted) return;
    setState(() => _aiLoading = true);
    try {
      final answer = await ai.analyze(
        text,
        task: 'Reformule ce texte technique en une phrase simple et claire, compréhensible sans jargon.',
      );
      if (!mounted) return;
      setState(() => _aiAnswer = answer);
    } on AIUnavailableException {
      if (!mounted) return;
      setState(
        () => _aiError = 'La reformulation simplifiée nécessite une IA configurée (Profil → Réglages). Les termes détectés ci-dessous restent disponibles.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiError = 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _aiLoading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🔍 Décode cette phrase')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Colle une phrase technique, Nabu repère les termes connus et te propose une reformulation simple.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Ex. : Le pipeline CI build l\'artifact Docker avant le déploiement en staging.',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _aiLoading ? null : _decode,
            icon: const Icon(Icons.travel_explore),
            label: const Text('Décoder'),
          ),
          if (_detected != null) ...[
            const SizedBox(height: 24),
            Text(
              'Termes détectés',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (_detected!.isEmpty)
              const Text('Aucun terme du lexique local détecté dans ce texte.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final term in _detected!)
                    ActionChip(
                      label: Text(term.name),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TermDetailScreen(termId: term.id),
                        ),
                      ),
                    ),
                ],
              ),
            for (final term in _detected!)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('• ${term.name} : ${term.shortDefinition}'),
              ),
          ],
          if (_aiLoading) ...[
            const SizedBox(height: 20),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_aiError != null) ...[
            const SizedBox(height: 16),
            Text(
              _aiError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_aiAnswer != null) ...[
            const SizedBox(height: 16),
            Text(
              'Reformulation simple',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: MarkdownText(_aiAnswer!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
