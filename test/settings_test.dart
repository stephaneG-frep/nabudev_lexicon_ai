import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabudev_lexicon_ai/presentation/screens/settings_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('theme labels stay on one line on a narrow screen with large text', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: SettingsTab())));
    await tester.pump(const Duration(milliseconds: 200));

    for (final label in ['Système', 'Clair', 'Sombre']) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: label.length),
      );
      expect(boxes.map((b) => b.top).toSet(), hasLength(1), reason: label);
    }
    expect(tester.takeException(), isNull);
  });
}
