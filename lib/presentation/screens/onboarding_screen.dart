import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/user_data_providers.dart';

class _OnboardingPage {
  const _OnboardingPage(this.emoji, this.title, this.body);
  final String emoji;
  final String title;
  final String body;
}

const _pages = [
  _OnboardingPage(
    '📖',
    'NabuDev Lexicon AI',
    'Le dictionnaire pédagogique du développement informatique : comprends enfin ce que veulent dire tous ces mots techniques.',
  ),
  _OnboardingPage(
    '🎯',
    'Trois questions, une réponse claire',
    "Pour chaque terme : qu'est-ce que c'est, à quoi ça sert, et où vais-je le rencontrer ? Avec une explication débutante, une analogie et une version technique.",
  ),
  _OnboardingPage(
    '🤖',
    'Fonctionne sans IA, encore mieux avec',
    "Lexique, recherche, favoris, quiz et parcours marchent entièrement hors ligne. Ajoute une clé API dans Réglages pour débloquer Nabu IA, le décodeur et l'explicateur d'erreurs.",
  ),
  _OnboardingPage(
    '🎓',
    'Apprends à ton rythme',
    'Suis des parcours guidés, teste-toi avec des quiz, garde tes termes préférés en favoris ou en collections.',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  void _complete() => ref.read(onboardingDoneProvider.notifier).complete();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _complete,
                child: const Text('Passer'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(page.emoji, style: const TextStyle(fontSize: 64)),
                        const SizedBox(height: 24),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          page.body,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: FilledButton(
                onPressed: () {
                  if (_page + 1 >= _pages.length) {
                    _complete();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: Text(
                  _page + 1 >= _pages.length ? 'Commencer' : 'Suivant',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
