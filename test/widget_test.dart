import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nabudev_lexicon_ai/presentation/app.dart';

void main() {
  testWidgets('App loads the lexicon and shows the home dashboard', (tester) async {
    // Onboarding déjà marqué comme terminé pour atteindre directement l'accueil.
    SharedPreferences.setMockInitialValues({'onboarding_done': true});

    await tester.pumpWidget(const ProviderScope(child: NabuDevLexiconApp()));
    // Le lexique se charge depuis les assets de façon asynchrone ; on pompe
    // quelques frames plutôt que pumpAndSettle, car certains providers restent
    // en chargement indéfini sans mock complet des plugins de plateforme
    // (flutter_secure_storage notamment) dans ce contexte de test.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('NabuDev Lexicon AI'), findsOneWidget);
    expect(find.text('Bonjour 👋'), findsOneWidget);
  });
}
