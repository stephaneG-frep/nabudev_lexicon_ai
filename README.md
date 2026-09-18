# NabuDev Lexicon AI

Dictionnaire pédagogique du développement informatique pour Flutter/Android.
Explique clairement chaque terme technique rencontré par un développeur —
*qu'est-ce que c'est ? à quoi ça sert ? où vais-je le rencontrer ?* — avec
recherche locale, quiz, parcours guidés, et un assistant IA optionnel
(Anthropic, OpenAI, Google Gemini, Mistral, xAI Grok ou Perplexity).

L'application fonctionne **entièrement hors ligne et sans clé API** : le
lexique, la recherche, les fiches, les favoris, les collections, l'historique,
les parcours et les quiz ne dépendent d'aucun service externe. L'IA n'est
qu'un enrichissement optionnel (Nabu IA, décodeur de jargon, explication
d'erreurs, approfondissement du comparateur).

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Architecture](#architecture)
- [Installation](#installation)
- [Lancer l'application](#lancer-lapplication)
- [Tests](#tests)
- [Build Android](#build-android)
- [Configurer l'IA](#configurer-lia)
- [Stockage des données](#stockage-des-données)
- [Structure du dataset](#structure-du-dataset)
- [Ajouter un nouveau terme](#ajouter-un-nouveau-terme)

## Fonctionnalités

| Onglet | Contenu |
|---|---|
| 🏠 Accueil | Mot du jour, raccourcis vers tous les outils |
| 📚 Lexique | Recherche tolérante aux fautes de frappe, catégories colorées par domaine |
| 🤖 Nabu IA | Chat qui interroge d'abord le lexique local, puis l'IA si configurée |
| 🎓 Apprendre | Parcours guidés (Flutter, Git, API, DevOps, IA) et quiz générés à partir du dataset |
| 👤 Profil | Favoris, historique, collections, réglages |

Outils accessibles depuis l'accueil : 🔍 décodeur de jargon, 🐛 explication
d'erreurs, ⚖️ comparateur (« SDK vs API », « Framework vs Library »...), 🕸️
carte des concepts (navigation de terme en terme via les termes liés).

Chaque fiche de terme présente : définition en une phrase, explication
débutante, analogie, explication technique, à quoi ça sert, où on le
rencontre, exemples, exemples de code, erreurs de confusion courantes, et les
termes associés (cliquables).

## Architecture

```text
lib/
 ├── core/
 │    ├── constants/     # catégories, palette, parcours pédagogiques
 │    ├── providers/     # providers Riverpod (repositories, données utilisateur)
 │    ├── theme/         # thème Material 3 clair/sombre
 │    └── utils/         # recherche, détection de termes, génération de quiz, mot du jour
 ├── data/
 │    ├── ai/            # abstraction AIProvider + implémentations (Anthropic, OpenAI...)
 │    ├── datasources/    # accès bas niveau (assets JSON, SharedPreferences, stockage sécurisé)
 │    ├── models/         # DevTerm, QuizQuestion, QuizResult...
 │    └── repositories/   # TermRepository (lexique), UserDataRepository (données mutables)
 └── presentation/
      ├── screens/        # un écran par fonctionnalité
      └── widgets/        # composants réutilisables (cartes, sélecteurs)
```

Gestion d'état : [Riverpod](https://riverpod.dev). Les écrans ne contiennent
pas de logique métier significative : elle vit dans `data/repositories/` et
`core/utils/`, ce qui les rend testables indépendamment de l'UI (voir
[Tests](#tests)).

L'abstraction IA suit le contrat demandé :

```text
AIProvider
 ├── generate(prompt)
 ├── explain(termName, localContext, level, angle?)
 ├── compare(termA, termB, localContext?)
 └── analyze(text, task)
```

`NullAIProvider` est utilisé tant qu'aucune clé n'est configurée ;
`AnthropicAIProvider` et `OpenAICompatibleAIProvider` (OpenAI, Mistral, Grok,
Perplexity partagent le même format d'API) l'implémentent concrètement.
Ajouter un fournisseur ne demande qu'une nouvelle classe implémentant
`generate()` — `explain`/`compare`/`analyze` sont déjà fournis par la classe
de base.

## Installation

Prérequis : [Flutter](https://flutter.dev) (canal stable) et un SDK Android
installé (`flutter doctor -v` doit être vert sur la ligne Android).

```bash
flutter pub get
```

## Lancer l'application

```bash
flutter devices        # repérer un appareil/émulateur Android ou Chrome
flutter run -d <id-appareil>
```

## Tests

```bash
flutter analyze
flutter test
```

La suite couvre : chargement du dataset, recherche (correspondance exacte,
tolérance aux fautes de frappe, acronymes), génération de quiz, mot du jour
(déterminisme par jour), favoris/historique/collections/progression/quiz
(persistance), cohérence des paires du comparateur, et navigation entre les
cinq sections principales.

## Build Android

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm64
```

L'APK signé en release se trouve dans
`build/app/outputs/flutter-apk/app-release.apk`. Vérifiez avant tout build
final que `pubspec.yaml` (`name:`) et `android/app/build.gradle.kts`
(`applicationId`) correspondent bien à ce projet, notamment si plusieurs
projets Flutter sont présents sur la machine.

## Configurer l'IA

Depuis **Profil → Réglages**, choisissez un fournisseur (Anthropic Claude,
OpenAI, Google Gemini, Mistral AI, xAI Grok ou Perplexity) et collez sa clé
API. La clé est stockée uniquement dans le stockage sécurisé du téléphone
(`flutter_secure_storage`, keystore/keychain) — jamais dans le code source ni
sur un serveur. Sans clé configurée, l'application reste entièrement
utilisable ; seuls Nabu IA (pour les questions hors-lexique), le décodeur et
l'explicateur d'erreurs se limitent alors au lexique local.

## Stockage des données

- **Dataset du lexique** : fichiers JSON statiques dans `assets/data/terms/`,
  un fichier par catégorie, chargés en mémoire au démarrage
  (`TermLocalDataSource`).
- **Données utilisateur mutables** (favoris, historique, collections,
  progression, résultats de quiz, préférences) : `SharedPreferences`
  (`UserPrefsDataSource`).
- **Clés API** : `flutter_secure_storage` (`SecureKeyDataSource`), jamais dans
  les préférences classiques.

## Structure du dataset

Chaque fichier `assets/data/terms/<categorie>.json` contient un tableau
d'objets `DevTerm` :

```json
{
  "id": "toolchain",
  "name": "Toolchain",
  "acronym": "Chaîne d'outils",
  "category": "fundamentals",
  "subcategory": "Outils de développement",
  "level": "intermediate",
  "shortDefinition": "...",
  "simpleExplanation": "...",
  "technicalExplanation": "...",
  "analogy": "...",
  "whatFor": "...",
  "whereEncountered": "...",
  "examples": ["..."],
  "technologies": ["..."],
  "relatedTerms": ["sdk", "gradle"],
  "tags": ["outils", "intermédiaire"],
  "codeExamples": [{ "language": "bash", "caption": "...", "code": "..." }],
  "commonConfusions": ["..."]
}
```

`category` doit correspondre à un id de `lib/core/constants/categories.dart`
et `level` à `beginner` / `intermediate` / `advanced`.

## Ajouter un nouveau terme

1. Choisir le fichier de catégorie correspondant dans `assets/data/terms/`
   (créer une entrée vide `[]` si la catégorie n'existe pas encore, et
   l'ajouter à `TermLocalDataSource.categoryFiles`).
2. Ajouter l'objet JSON en respectant le schéma ci-dessus. L'`id` doit être
   unique dans tout le dataset (utilisé aussi bien pour les liens entre
   termes que pour les parcours pédagogiques).
3. Si le terme doit apparaître dans un parcours guidé, ajouter son `id` à
   `lib/core/constants/learning_paths.dart`.
4. Si le terme est une comparaison classique (« A vs B »), l'ajouter à
   `kSuggestedComparisons` dans `lib/presentation/screens/comparator_screen.dart`.
5. Lancer `flutter test` : `test/term_repository_test.dart` et
   `test/comparator_test.dart` vérifient qu'aucune référence (`relatedTerms`,
   paires du comparateur) ne pointe vers un id inexistant.
