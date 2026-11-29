import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simkeeper/shared/models/enums.dart';

import '../helpers/app_harness.dart';

void main() {
  /// Walks every onboarding page, failing on any layout overflow.
  Future<void> walk(WidgetTester tester) async {
    expect(find.text('Every SIM and connection in one place'), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final label in ['Show me', 'Next', 'Next', 'Next']) {
      await tester.tap(find.text(label));
      await settle(tester, 20);
      expect(tester.takeException(), isNull, reason: 'after "$label"');
    }
    expect(find.text('First, tell us about you'), findsOneWidget);
  }

  const sizes = <String, Size>{
    'small phone (320×568)': Size(320, 568),
    'phone (360×640)': Size(360, 640),
    'tall phone (412×915)': Size(412, 915),
    'landscape (800×360)': Size(800, 360),
  };

  for (final e in sizes.entries) {
    testWidgets('onboarding fits on a ${e.key} with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        prefs: {'settings.onboardingComplete': false},
        size: e.value * 2,
        pixelRatio: 2,
      );
      await walk(tester);
    });
  }

  testWidgets('first launch: onboarding creates you (Self) and opens Home', (
    tester,
  ) async {
    final h = await pumpApp(
      tester,
      prefs: {'settings.onboardingComplete': false},
    );
    await walk(tester);

    // Name is required.
    await tester.tap(find.text('Get started'));
    await settle(tester, 10);
    expect(find.text('Enter your name to continue'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name'),
      'Asha Rao',
    );
    await tester.tap(find.text('Get started'));
    await settle(tester, 40);

    final owners = await h.db.select(h.db.owners).get();
    expect(owners, hasLength(1));
    expect(owners.single.name, 'Asha Rao');
    expect(owners.single.relationship, Relationship.self);
    expect(owners.single.isPrimary, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('settings.onboardingComplete'), isTrue);
    expect(find.text('Every SIM and connection in one place'), findsNothing);
    expect(find.textContaining('Asha'), findsWidgets);
  });
}
