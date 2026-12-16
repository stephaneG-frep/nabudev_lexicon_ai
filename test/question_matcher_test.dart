import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/core/utils/question_matcher.dart';
import 'package:nabudev_lexicon_ai/data/repositories/term_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TermRepository repo;
  setUpAll(() async {
    repo = TermRepository();
    await repo.load();
  });

  List<String> ids(String question) =>
      matchQuestion(question, repo.allTerms).terms.map((t) => t.id).toList();

  for (final template in [
    '%',
    "c'est quoi % ?",
    'c’est quoi un % ?',
    'c est quoi %',
    "qu'est-ce que % ?",
    "Qu'est-ce qu'une % ?",
    'à quoi sert % ?',
  ]) {
    test('« $template » finds every term of the lexicon', () {
      final failures = <String>[];
      for (final term in repo.allTerms) {
        final match = matchQuestion(template.replaceAll('%', term.name), repo.allTerms);
        final sameName = match.terms.every((t) => t.name == term.name);
        if (!match.coversQuestion || !sameName || !match.terms.contains(term)) {
          failures.add('${term.id} -> ${match.terms.map((t) => t.id)}');
        }
      }
      expect(failures, isEmpty);
    });
  }

  test('questions without any known term match nothing', () {
    for (final question in [
      'Quelle est la capitale de la France ?',
      'Bonjour, comment vas-tu ?',
      "c'est quoi un monad ?",
      'merci',
      '???',
      '',
    ]) {
      expect(ids(question), isEmpty, reason: question);
    }
  });

  test('a broader question mentions the term but is not covered by it', () {
    for (final (question, id) in [
      ('Comment centrer une div en CSS ?', 'css'),
      ('Explique-moi les closures en JavaScript', 'javascript'),
      ('Pourquoi mon build Gradle échoue ?', 'gradle'),
    ]) {
      final match = matchQuestion(question, repo.allTerms);
      expect(match.terms.map((t) => t.id), contains(id), reason: question);
      expect(match.coversQuestion, isFalse, reason: question);
    }
  });

  test('a comparison returns both terms in order', () {
    final match = matchQuestion('différence entre SDK et framework ?', repo.allTerms);
    expect(match.terms.map((t) => t.id), ['sdk', 'framework']);
    expect(match.coversQuestion, isTrue);
  });

  test('handles plurals, typos, longer names and partial names', () {
    expect(ids("c'est quoi des conteneurs ?"), ['conteneur']);
    expect(ids("c'est quoi une toolchian ?"), ['toolchain']);
    expect(ids("c'est quoi une clé API ?"), ['cle-api']);
    expect(ids("c'est quoi HTTPS ?"), ['https-tls']);
    expect(ids("c'est quoi le langage C ?"), ['c']);
    expect(ids("c'est quoi une base de données ?"), contains('base-relationnelle'));
  });
}
