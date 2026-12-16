import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/core/utils/search_utils.dart';

void main() {
  group('SearchUtils.normalize', () {
    test('lowercases and strips accents', () {
      expect(SearchUtils.normalize('Récursivité'), 'recursivite');
      expect(SearchUtils.normalize('CI/CD'), 'ci/cd');
    });

    test('collapses extra whitespace', () {
      expect(SearchUtils.normalize('  API   REST  '), 'api rest');
    });
  });

  group('SearchUtils.tokenize', () {
    test('strips punctuation and splits into normalized tokens', () {
      expect(SearchUtils.tokenize('outil compilation flutter/android !'), [
        'outil',
        'compilation',
        'flutter',
        'android',
      ]);
    });

    test('keeps accented words whole, as well as C++ and C#', () {
      expect(SearchUtils.tokenize('Dépôt, C++ & C# !'), ['depot', 'c++', 'c#']);
    });

    test('returns empty list for blank input', () {
      expect(SearchUtils.tokenize('   '), isEmpty);
    });
  });

  group('SearchUtils.isFuzzyMatch', () {
    test('matches an acronym typed with a typo', () {
      expect(SearchUtils.isFuzzyMatch('cicd', 'cicd'), isTrue);
    });

    test('matches a word within a reasonable edit distance', () {
      expect(SearchUtils.isFuzzyMatch('flutger', 'flutter'), isTrue);
    });

    test('rejects unrelated words', () {
      expect(SearchUtils.isFuzzyMatch('docker', 'kubernetes'), isFalse);
    });
  });

  group('SearchUtils.levenshtein', () {
    test('is zero for identical strings', () {
      expect(SearchUtils.levenshtein('widget', 'widget'), 0);
    });

    test('counts a single substitution', () {
      expect(SearchUtils.levenshtein('token', 'toked'), 1);
    });
  });
}
