import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/core/utils/quiz_generator.dart';
import 'package:nabudev_lexicon_ai/data/models/dev_term.dart';
import 'package:nabudev_lexicon_ai/data/models/difficulty_level.dart';

DevTerm _term(String id, String category) {
  return DevTerm(
    id: id,
    name: id,
    category: category,
    subcategory: 'test',
    level: DifficultyLevel.beginner,
    shortDefinition: 'Définition de $id',
    simpleExplanation: 'Explication simple de $id',
    technicalExplanation: 'Explication technique de $id',
  );
}

void main() {
  final terms = [
    _term('alpha', 'catA'),
    _term('beta', 'catA'),
    _term('gamma', 'catA'),
    _term('delta', 'catA'),
    _term('epsilon', 'catB'),
    _term('zeta', 'catB'),
  ];

  group('QuizGenerator', () {
    test('generates no questions when the pool is too small', () {
      final generator = QuizGenerator();
      expect(generator.generate(terms.take(2).toList()), isEmpty);
    });

    test('generates up to the requested number of questions', () {
      final generator = QuizGenerator();
      final questions = generator.generate(terms, count: 4);
      expect(questions.length, lessThanOrEqualTo(4));
      expect(questions, isNotEmpty);
    });

    test('every question has a valid correctIndex pointing at a real option', () {
      final generator = QuizGenerator();
      final questions = generator.generate(terms, count: 6);
      for (final q in questions) {
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        expect(q.options.toSet().length, q.options.length, reason: 'Options should not repeat within a question');
      }
    });

    test('questions stay reproducible with a seeded random source', () {
      final generatorA = QuizGenerator(random: Random(42));
      final generatorB = QuizGenerator(random: Random(42));
      final a = generatorA.generate(terms, count: 4);
      final b = generatorB.generate(terms, count: 4);
      expect(a.map((q) => q.prompt), b.map((q) => q.prompt));
    });
  });
}
