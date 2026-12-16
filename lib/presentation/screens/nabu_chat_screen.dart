import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/repository_providers.dart';
import '../../core/utils/question_matcher.dart';
import '../../data/ai/ai_provider.dart';
import '../../data/models/dev_term.dart';
import '../widgets/ai_consent.dart';
import '../widgets/markdown_text.dart';
import 'comparator_screen.dart';
import 'quiz_screen.dart';
import 'term_detail_screen.dart';

enum _Role { user, assistant }

class _ChatMessage {
  _ChatMessage({
    required this.role,
    required this.text,
    this.term,
    this.relatedTerms = const [],
  });
  final _Role role;
  final String text;
  final DevTerm? term;
  final List<DevTerm> relatedTerms;
}

class NabuChatScreen extends ConsumerStatefulWidget {
  const NabuChatScreen({super.key});

  @override
  ConsumerState<NabuChatScreen> createState() => _NabuChatScreenState();
}

class _NabuChatScreenState extends ConsumerState<NabuChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  DevTerm? _lastTerm;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _messages.add(
      _ChatMessage(
        role: _Role.assistant,
        text:
            "Bonjour, je suis Nabu 👋 Pose-moi une question sur un terme technique "
            "(« c'est quoi une toolchain ? », « différence entre SDK et framework ? »...), "
            "je commence toujours par regarder dans le lexique local.",
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(role: _Role.user, text: trimmed));
      _loading = true;
    });
    _scrollToBottom();

    final match = matchQuestion(
      trimmed,
      ref.read(termRepositoryProvider).allTerms,
    );
    final ai = ref.read(aiProviderProvider);
    if (match.terms.isNotEmpty) _lastTerm = match.terms.first;

    // Le lexique répond seul aux demandes de définition. Une question plus
    // large va à l'IA, ou au lexique faute d'IA configurée.
    if (match.coversQuestion || (match.terms.isNotEmpty && !ai.isAvailable)) {
      setState(() {
        _messages.add(_localAnswer(match.terms));
        _loading = false;
      });
      _scrollToBottom();
      return;
    }

    if (ai.isAvailable && !await confirmAiSend(context, ref)) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          match.terms.isNotEmpty
              ? _localAnswer(match.terms)
              : _ChatMessage(
                  role: _Role.assistant,
                  text:
                      "Question non envoyée à l'IA, et je n'ai rien trouvé "
                      'dans le lexique local pour ça.',
                ),
        );
        _loading = false;
      });
      _scrollToBottom();
      return;
    }

    _ChatMessage reply;
    try {
      final context = match.terms
          .map((t) => '\n- ${t.name} : ${t.shortDefinition}')
          .join();
      final answer = await ai.generate(
        'Tu es Nabu, assistant pédagogique pour développeurs francophones. '
        'Réponds en français, de façon claire et concise, à cette question : "$trimmed"'
        '${context.isEmpty ? '' : '\nDéfinitions du lexique local :$context'}',
      );
      reply = _ChatMessage(
        role: _Role.assistant,
        text: answer,
        relatedTerms: match.terms,
      );
    } on AIUnavailableException {
      reply = _ChatMessage(
        role: _Role.assistant,
        text:
            "Je n'ai rien trouvé dans le lexique local pour ça, et aucune IA n'est "
            'configurée pour aller plus loin. Tu peux ajouter une clé API dans '
            'Profil → Réglages, ou reformuler ta question avec un terme plus précis.',
      );
    } catch (e) {
      reply = _ChatMessage(role: _Role.assistant, text: 'Erreur IA : $e');
    }
    if (!mounted) return;
    setState(() {
      _messages.add(reply);
      _loading = false;
    });
    _scrollToBottom();
  }

  _ChatMessage _localAnswer(List<DevTerm> terms) {
    if (terms.length == 1) {
      final term = terms.single;
      return _ChatMessage(
        role: _Role.assistant,
        text:
            '🗂️ Dans le lexique local — **${term.name}**\n\n'
            '${term.shortDefinition}\n\n${term.simpleExplanation}',
        term: term,
        relatedTerms: ref.read(termRepositoryProvider).relatedOf(term),
      );
    }
    return _ChatMessage(
      role: _Role.assistant,
      text: [
        '🗂️ Dans le lexique local',
        for (final term in terms) '**${term.name}** : ${term.shortDefinition}',
      ].join('\n\n'),
      relatedTerms: terms,
    );
  }

  Future<void> _quickAction(String angle) async {
    final term = _lastTerm;
    if (term == null) return;
    setState(() {
      _messages.add(_ChatMessage(role: _Role.user, text: angle));
      _loading = true;
    });
    _scrollToBottom();

    final ai = ref.read(aiProviderProvider);
    try {
      final answer = await ai.explain(
        termName: term.name,
        localContext: term.technicalExplanation,
        level: term.level.label,
        angle: angle,
      );
      setState(() {
        _messages.add(_ChatMessage(role: _Role.assistant, text: answer));
        _loading = false;
      });
    } on AIUnavailableException {
      setState(() {
        _messages.add(
          _ChatMessage(
            role: _Role.assistant,
            text:
                'Cette action nécessite une IA configurée (Profil → Réglages). '
                'En attendant, voici ce que le lexique local sait déjà : '
                '${term.technicalExplanation}',
          ),
        );
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(
          _ChatMessage(role: _Role.assistant, text: 'Erreur IA : $e'),
        );
        _loading = false;
      });
    }
    _scrollToBottom();
  }

  void _showAnalogy() {
    final term = _lastTerm;
    if (term == null) return;
    setState(() {
      _messages.add(
        _ChatMessage(role: _Role.user, text: 'Donne-moi une analogie'),
      );
      _messages.add(
        _ChatMessage(
          role: _Role.assistant,
          text:
              term.analogy ??
              "Le lexique local n'a pas encore d'analogie pour ce terme.",
        ),
      );
    });
    _scrollToBottom();
  }

  void _showCode() {
    final term = _lastTerm;
    if (term == null) return;
    setState(() {
      _messages.add(_ChatMessage(role: _Role.user, text: 'Montre-moi du code'));
      if (term.codeExamples.isEmpty) {
        _messages.add(
          _ChatMessage(
            role: _Role.assistant,
            text: "Pas d'exemple de code pour ce terme dans le lexique local.",
          ),
        );
      } else {
        final example = term.codeExamples.first;
        _messages.add(
          _ChatMessage(
            role: _Role.assistant,
            text: '```${example.language}\n${example.code}\n```',
          ),
        );
      }
    });
    _scrollToBottom();
  }

  void _showRelatedTerms() {
    final term = _lastTerm;
    if (term == null) return;
    final repo = ref.read(termRepositoryProvider);
    final related = repo.relatedOf(term);
    setState(() {
      _messages.add(_ChatMessage(role: _Role.user, text: 'Termes liés'));
      _messages.add(
        _ChatMessage(
          role: _Role.assistant,
          text: related.isEmpty
              ? 'Aucun terme lié référencé pour celui-ci.'
              : 'Termes liés à ${term.name} :',
          relatedTerms: related,
        ),
      );
    });
    _scrollToBottom();
  }

  void _openCompare() {
    final term = _lastTerm;
    if (term == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ComparatorScreen(initialTermIdA: term.id),
      ),
    );
  }

  void _openQuiz() {
    final term = _lastTerm;
    if (term == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => QuizScreen(categoryId: term.category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🤖 Nabu IA')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) =>
                  _MessageBubble(message: _messages[index]),
            ),
          ),
          if (_lastTerm != null)
            _QuickActionsBar(
              onSimpler: () =>
                  _quickAction('encore plus simple, pour un débutant complet'),
              onTechnical: () =>
                  _quickAction('niveau avancé et très technique'),
              onAnalogy: _showAnalogy,
              onCode: _showCode,
              onCompare: _openCompare,
              onRelated: _showRelatedTerms,
              onQuiz: _openQuiz,
            ),
          if (_loading) const LinearProgressIndicator(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Pose ta question à Nabu...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _loading ? null : () => _send(_controller.text),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsBar extends StatelessWidget {
  const _QuickActionsBar({
    required this.onSimpler,
    required this.onTechnical,
    required this.onAnalogy,
    required this.onCode,
    required this.onCompare,
    required this.onRelated,
    required this.onQuiz,
  });

  final VoidCallback onSimpler;
  final VoidCallback onTechnical;
  final VoidCallback onAnalogy;
  final VoidCallback onCode;
  final VoidCallback onCompare;
  final VoidCallback onRelated;
  final VoidCallback onQuiz;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          ActionChip(label: const Text('Plus simple'), onPressed: onSimpler),
          const SizedBox(width: 8),
          ActionChip(
            label: const Text('Plus technique'),
            onPressed: onTechnical,
          ),
          const SizedBox(width: 8),
          ActionChip(label: const Text('Analogie'), onPressed: onAnalogy),
          const SizedBox(width: 8),
          ActionChip(label: const Text('Code'), onPressed: onCode),
          const SizedBox(width: 8),
          ActionChip(label: const Text('Comparer'), onPressed: onCompare),
          const SizedBox(width: 8),
          ActionChip(label: const Text('Termes liés'), onPressed: onRelated),
          const SizedBox(width: 8),
          ActionChip(label: const Text('Quiz-moi'), onPressed: onQuiz),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == _Role.user;
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: isUser ? scheme.primaryContainer : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Le texte de l'utilisateur reste affiché tel qu'il l'a saisi.
            if (isUser) Text(message.text) else MarkdownText(message.text),
            if (message.relatedTerms.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in message.relatedTerms)
                    ActionChip(
                      label: Text(t.name),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TermDetailScreen(termId: t.id),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
