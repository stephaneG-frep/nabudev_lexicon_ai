import 'package:flutter/material.dart';

class _HowToSection {
  const _HowToSection(this.emoji, this.title, this.body);
  final String emoji;
  final String title;
  final String body;
}

const _sections = [
  _HowToSection(
    '🔎',
    'Recherche',
    "Depuis l'onglet Lexique, tape un nom, un acronyme, une catégorie ou une technologie : la recherche tolère les fautes de frappe.",
  ),
  _HowToSection(
    '📚',
    'Lexique',
    "Parcours les catégories par domaine (Web, Git, IA...), chacune colorée différemment. Chaque terme a sa fiche complète : définition simple, explication technique, analogie, exemples et termes liés cliquables.",
  ),
  _HowToSection(
    '🤖',
    'Nabu IA',
    "Pose une question en langage naturel. Nabu regarde toujours en priorité dans le lexique local ; si aucune IA n'est configurée, il reste malgré tout utile grâce au lexique.",
  ),
  _HowToSection(
    '🔍',
    'Décodeur',
    "Colle une phrase technique pleine de jargon : Nabu repère les termes connus et propose une reformulation simple (nécessite une IA configurée).",
  ),
  _HowToSection(
    '🐛',
    'Explication d\'erreurs',
    "Colle un message d'erreur (Flutter, Git, Gradle...) : les termes techniques sont identifiés et une analyse est proposée, en distinguant toujours le certain de l'hypothèse.",
  ),
  _HowToSection(
    '⚖️',
    'Comparateur',
    "Choisis deux termes (ou une comparaison suggérée comme SDK vs API) pour voir leurs définitions, ressemblances et différences côte à côte.",
  ),
  _HowToSection(
    '🕸️',
    'Carte des concepts',
    "Explore visuellement les termes liés à un concept, de proche en proche, en touchant chaque nœud pour recentrer la carte.",
  ),
  _HowToSection(
    '🎓',
    'Parcours',
    "Suis des parcours guidés (Comprendre Flutter, Git, les API, DevOps, l'IA) et coche les termes maîtrisés au fur et à mesure.",
  ),
  _HowToSection(
    '📝',
    'Quiz',
    "Teste tes connaissances sur une catégorie, un parcours ou tout le lexique : QCM générés à partir des vraies données, avec explication après chaque réponse.",
  ),
  _HowToSection(
    '⭐',
    'Favoris',
    "Ajoute un terme en favori depuis sa fiche (icône cœur) pour le retrouver facilement dans Profil → Favoris.",
  ),
  _HowToSection(
    '📁',
    'Collections',
    "Range des termes dans des collections prédéfinies (À apprendre, À revoir...) ou crée les tiennes depuis Profil → Collections.",
  ),
];

class HowToUseScreen extends StatelessWidget {
  const HowToUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Comment utiliser l'application ?")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'NabuDev Lexicon AI est un dictionnaire pédagogique du développement '
            'informatique. Voici comment tirer parti de chaque fonctionnalité.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          for (final section in _sections)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${section.emoji} ${section.title}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(section.body),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
