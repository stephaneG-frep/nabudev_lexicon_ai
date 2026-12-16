import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/utils/term_detector.dart';
import '../../data/ai/ai_provider.dart';
import '../../data/models/dev_term.dart';
import '../widgets/ai_consent.dart';
import '../widgets/markdown_text.dart';
import 'term_detail_screen.dart';

class ErrorExplainerScreen extends ConsumerStatefulWidget {
  const ErrorExplainerScreen({super.key});

  @override
  ConsumerState<ErrorExplainerScreen> createState() =>
      _ErrorExplainerScreenState();
}

class _ErrorExplainerScreenState extends ConsumerState<ErrorExplainerScreen> {
  final _controller = TextEditingController();
  List<DevTerm>? _detected;
  bool _aiLoading = false;
  String? _aiAnswer;
  String? _aiError;

  Future<void> _explain() async {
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
        task:
            "Explique cette erreur de développement : que signifie-t-elle globalement, quelles sont ses "
            'causes plausibles, et quelles vérifications l\'utilisateur devrait faire. Distingue bien ce qui '
            'est certain de ce qui est une simple hypothèse, et ne prétends jamais connaître la cause exacte '
            'si les informations sont insuffisantes.',
      );
      if (!mounted) return;
      setState(() => _aiAnswer = answer);
    } on AIUnavailableException {
      if (!mounted) return;
      setState(
        () => _aiError = "L'analyse complète nécessite une IA configurée (Profil → Réglages). Les termes détectés ci-dessous restent disponibles.",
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
      appBar: AppBar(title: const Text('🐛 Explique mon erreur')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Colle un message d\'erreur (Flutter, Dart, JavaScript, Git, Gradle, Linux...), '
            'Nabu identifie les termes connus et tente une explication, sans jamais prétendre '
            'être certain quand les informations manquent.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 6,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'Colle ton message d\'erreur ici...',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _aiLoading ? null : _explain,
            icon: const Icon(Icons.bug_report_outlined),
            label: const Text('Analyser'),
          ),
          if (_detected != null) ...[
            const SizedBox(height: 24),
            Text(
              'Termes détectés',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (_detected!.isEmpty)
              const Text(
                'Aucun terme du lexique local détecté dans ce message.',
              )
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
            Text('Analyse', style: Theme.of(context).textTheme.titleMedium),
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
