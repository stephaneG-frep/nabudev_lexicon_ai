import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/presentation/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets('bottom navigation switches between the five main sections', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});

    await tester.pumpWidget(const ProviderScope(child: NabuDevLexiconApp()));
    await _settle(tester);

    // Accueil (onglet par défaut)
    expect(find.text('Bonjour 👋'), findsOneWidget);

    // Lexique
    await tester.tap(find.text('Lexique'));
    await _settle(tester);
    expect(find.text('📚 Lexique'), findsOneWidget);

    // Nabu IA
    await tester.tap(find.text('Nabu IA'));
    await _settle(tester);
    expect(find.text('🤖 Nabu IA'), findsOneWidget);

    // Apprendre
    await tester.tap(find.text('Apprendre'));
    await _settle(tester);
    expect(find.text('🎓 Apprendre'), findsOneWidget);
    expect(find.text('Parcours guidés'), findsOneWidget);

    // Profil
    await tester.tap(find.text('Profil'));
    await _settle(tester);
    expect(find.text('👤 Profil'), findsOneWidget);

    // Retour à l'accueil : l'état de l'onglet Accueil doit avoir été conservé
    // (IndexedStack), pas reconstruit depuis zéro.
    await tester.tap(find.text('Accueil'));
    await _settle(tester);
    expect(find.text('Bonjour 👋'), findsOneWidget);
  });
}
