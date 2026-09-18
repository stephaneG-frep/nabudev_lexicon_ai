import 'dart:math';

import '../../data/models/dev_term.dart';
import '../../data/models/quiz_models.dart';

/// Génère des questions de quiz à partir du lexique local, sans dépendre
/// d'une IA externe. Chaque question reste ancrée sur de vraies données du
/// dataset (définitions, catégories) : aucune question n'est inventée.
class QuizGenerator {
  QuizGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Construit jusqu'à [count] questions à partir de [terms]. Le pool doit
  /// contenir au moins 4 termes pour permettre de générer des distracteurs
  /// plausibles ; sinon la liste retournée peut être plus courte que prévu.
  List<QuizQuestion> generate(List<DevTerm> terms, {int count = 8}) {
    if (terms.length < 4) return const [];
    final shuffledSubjects = List<DevTerm>.from(terms)..shuffle(_random);
    final questions = <QuizQuestion>[];
    for (final term in shuffledSubjects.take(count)) {
      final question = _questionFor(term, terms);
      if (question != null) questions.add(question);
    }
    return questions;
  }

  QuizQuestion? _questionFor(DevTerm term, List<DevTerm> pool) {
    final others = pool.where((t) => t.id != term.id).toList();
    if (others.length < 3) return null;

    final type = QuizQuestionType
        .values[_random.nextInt(QuizQuestionType.values.length)];
    switch (type) {
      case QuizQuestionType.mcq:
      case QuizQuestionType.matchDefinition:
        return _findDefinition(term, others);
      case QuizQuestionType.matchTerm:
        return _findTerm(term, others);
      case QuizQuestionType.trueFalse:
        return _trueFalse(term, others);
      case QuizQuestionType.oddOneOut:
        return _oddOneOut(term, pool) ?? _findDefinition(term, others);
    }
  }

  QuizQuestion _findDefinition(DevTerm term, List<DevTerm> others) {
    final distractors = (List<DevTerm>.from(
      others,
    )..shuffle(_random)).take(3).map((t) => t.shortDefinition).toList();
    final options = [term.shortDefinition, ...distractors]..shuffle(_random);
    return QuizQuestion(
      type: QuizQuestionType.matchDefinition,
      prompt: "Quelle est la bonne définition de « ${term.name} » ?",
      options: options,
      correctIndex: options.indexOf(term.shortDefinition),
      explanation: term.simpleExplanation,
      relatedTermId: term.id,
    );
  }

  QuizQuestion _findTerm(DevTerm term, List<DevTerm> others) {
    final distractors = (List<DevTerm>.from(
      others,
    )..shuffle(_random)).take(3).map((t) => t.name).toList();
    final options = [term.name, ...distractors]..shuffle(_random);
    return QuizQuestion(
      type: QuizQuestionType.matchTerm,
      prompt:
          "Quel terme correspond à cette définition ?\n« ${term.shortDefinition} »",
      options: options,
      correctIndex: options.indexOf(term.name),
      explanation: term.simpleExplanation,
      relatedTermId: term.id,
    );
  }

  QuizQuestion _trueFalse(DevTerm term, List<DevTerm> others) {
    final isTrue = _random.nextBool();
    final definition = isTrue
        ? term.shortDefinition
        : (others..shuffle(_random)).first.shortDefinition;
    return QuizQuestion(
      type: QuizQuestionType.trueFalse,
      prompt: "Vrai ou faux ?\n« ${term.name} » : $definition",
      options: const ['Vrai', 'Faux'],
      correctIndex: isTrue ? 0 : 1,
      explanation: term.simpleExplanation,
      relatedTermId: term.id,
    );
  }

  QuizQuestion? _oddOneOut(DevTerm term, List<DevTerm> pool) {
    final sameCategory = pool
        .where((t) => t.category == term.category && t.id != term.id)
        .toList();
    final otherCategory = pool
        .where((t) => t.category != term.category)
        .toList();
    if (sameCategory.length < 2 || otherCategory.isEmpty) return null;

    sameCategory.shuffle(_random);
    final companions = sameCategory.take(2).toList();
    final intruder = (otherCategory..shuffle(_random)).first;

    final options = [term.name, ...companions.map((t) => t.name), intruder.name]
      ..shuffle(_random);
    return QuizQuestion(
      type: QuizQuestionType.oddOneOut,
      prompt: 'Trouve l\'intrus parmi ces termes :',
      options: options,
      correctIndex: options.indexOf(intruder.name),
      explanation:
          "${intruder.name} appartient à une autre catégorie (${intruder.category}) que les trois autres termes.",
      relatedTermId: intruder.id,
    );
  }
}
