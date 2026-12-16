import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/data/repositories/term_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TermRepository repo;

  setUpAll(() async {
    repo = TermRepository();
    await repo.load();
  });

  group('dataset loading', () {
    test('loads a substantial number of terms across all categories', () {
      expect(repo.isLoaded, isTrue);
      expect(repo.allTerms.length, greaterThan(150));
    });

    test('every term has a non-empty short definition', () {
      for (final term in repo.allTerms) {
        expect(term.shortDefinition, isNotEmpty, reason: 'Missing shortDefinition for ${term.id}');
      }
    });

    test('byId resolves a known term', () {
      expect(repo.byId('flutter')?.name, 'Flutter');
    });

    test('byCategory filters correctly', () {
      final gitTerms = repo.byCategory('git');
      expect(gitTerms, isNotEmpty);
      expect(gitTerms.every((t) => t.category == 'git'), isTrue);
    });

    test('every relatedTerms id across the whole dataset points to an existing term', () {
      final allIds = repo.allTerms.map((t) => t.id).toSet();
      final dangling = <String>[];
      for (final term in repo.allTerms) {
        for (final relatedId in term.relatedTerms) {
          if (!allIds.contains(relatedId)) {
            dangling.add('${term.id} -> $relatedId');
          }
        }
      }
      expect(dangling, isEmpty, reason: 'Dangling relatedTerms references: $dangling');
    });

    test('relatedOf only returns terms that actually exist', () {
      final flutter = repo.byId('flutter')!;
      final related = repo.relatedOf(flutter);
      for (final r in related) {
        expect(flutter.relatedTerms, contains(r.id));
      }
    });
  });

  group('search', () {
    test('finds an acronym by exact match', () {
      final results = repo.search('cicd');
      expect(results, isNotEmpty);
      expect(results.first.id, 'ci-cd');
    });

    test('finds a term by its exact name', () {
      final results = repo.search('SQL');
      expect(results.map((t) => t.id), contains('sql'));
    });

    test('tolerates a reasonable typo', () {
      final results = repo.search('toolchian');
      expect(results.map((t) => t.id), contains('toolchain'));
    });

    test('combining multiple keywords narrows relevant results to the top', () {
      final results = repo.search('outil compilation flutter android');
      expect(results, isNotEmpty);
      final topIds = results.take(5).map((t) => t.id);
      expect(topIds.any((id) => id == 'toolchain' || id == 'gradle' || id == 'sdk' || id == 'android-os'), isTrue);
    });

    test('typing the exact name of any term puts it first', () {
      final misplaced = <String>[];
      for (final term in repo.allTerms) {
        final first = repo.search(term.name).first;
        if (first.name != term.name) misplaced.add('${term.id} -> ${first.id}');
      }
      expect(misplaced, isEmpty);
    });

    test('tells C, C++ and C# apart', () {
      expect(repo.search('C').first.id, 'c');
      expect(repo.search('C++').first.id, 'cpp');
      expect(repo.search('C#').first.id, 'csharp');
    });

    test('returns nothing for an empty query', () {
      expect(repo.search(''), isEmpty);
    });
  });
}
