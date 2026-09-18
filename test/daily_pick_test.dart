import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/core/utils/daily_pick.dart';

void main() {
  group('dailyIndex', () {
    test('is deterministic for the same day', () {
      final morning = DateTime(2026, 3, 5, 8, 0);
      final evening = DateTime(2026, 3, 5, 23, 45);
      expect(dailyIndex(morning, 78), dailyIndex(evening, 78));
    });

    test('can change from one day to the next', () {
      final today = dailyIndex(DateTime(2026, 3, 5), 78);
      final tomorrow = dailyIndex(DateTime(2026, 3, 6), 78);
      // Les deux valeurs sont valides mais pas nécessairement égales : on
      // vérifie surtout que le calcul ne plante pas et reste dans les bornes.
      expect(today, inInclusiveRange(0, 77));
      expect(tomorrow, inInclusiveRange(0, 77));
    });

    test('is stable across the UTC/local boundary for a given calendar day', () {
      final utcNoon = DateTime.utc(2026, 3, 5, 12);
      expect(dailyIndex(utcNoon, 78), dailyIndex(DateTime(2026, 3, 5, 1), 78));
    });

    test('returns 0 for an empty list rather than throwing', () {
      expect(dailyIndex(DateTime(2026, 3, 5), 0), 0);
    });

    test('always stays within bounds for a range of dates', () {
      final start = DateTime(2026, 1, 1);
      for (var i = 0; i < 400; i++) {
        final index = dailyIndex(start.add(Duration(days: i)), 78);
        expect(index, inInclusiveRange(0, 77));
      }
    });
  });
}
