import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simkeeper/app/app.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/file_storage/file_storage.dart';
import 'package:simkeeper/core/notifications/reminder_sync.dart';
import 'package:simkeeper/core/notifications/notification_service.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/settings/data/app_settings.dart';
import 'package:simkeeper/shared/models/enums.dart';
import 'package:simkeeper/shared/providers/providers.dart';

/// Pumps frames while letting real time pass. On a device the test binding
/// does not fast-forward time, and Liquid Glass animates continuously, so
/// pumpAndSettle would never return.
Future<void> frames(WidgetTester tester, [int n = 20]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Waits (in real time) until [finder] matches, then returns it.
Future<Finder> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump();
    if (finder.evaluate().isNotEmpty) return finder;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  // Show what is on screen to make failures diagnosable from the log.
  final visible = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .whereType<String>()
      .take(60)
      .join(' | ');
  throw TestFailure('Timed out waiting for $finder\nOn screen: $visible');
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = await waitFor(tester, find.text(text));
  await tester.ensureVisible(f.first);
  await tester.tap(f.first);
  await frames(tester, 10);
}

/// Taps a bottom-tab label (inside the glass tab bar, not other text).
Future<void> tapTab(WidgetTester tester, String label) async {
  final f = await waitFor(
    tester,
    find.descendant(of: find.byType(GlassTabBar), matching: find.text(label)),
  );
  await tester.tap(f.first);
  await frames(tester, 10);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'add a person, a SIM, a recharge and import an SMS — fully offline',
    (tester) async {
      // On a device, text input normally goes to the real keyboard; route it
      // to the test's text-input channel so enterText() works.
      tester.testTextInput.register();
      await LiquidGlassWidgets.initialize();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      final docs = await getTemporaryDirectory();
      final storage = FileStorage(
        Directory('${docs.path}/it_${DateTime.now().millisecondsSinceEpoch}')
          ..createSync(),
      );
      final notifications = NotificationService();
      await notifications.init();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            fileStorageProvider.overrideWithValue(storage),
            notificationServiceProvider.overrideWithValue(notifications),
          ],
          child: LiquidGlassWidgets.wrap(
            brightnessResolver: Theme.maybeBrightnessOf,
            child: const SimKeeperApp(),
          ),
        ),
      );
      await frames(tester, 40);

      // 1. First launch: onboarding ends by creating you (Self).
      await tapText(tester, 'Show me');
      for (var i = 0; i < 3; i++) {
        await tapText(tester, 'Next');
      }
      await tester.enterText(
        await waitFor(tester, find.widgetWithText(TextFormField, 'Your name')),
        'Test User',
      );
      await tapText(tester, 'Get started');
      await frames(tester, 40);
      await waitFor(tester, find.text('Hi, Test'));

      // 2. Add a SIM from the Connections tab.
      await tapTab(tester, 'Connections');
      await tester.tap(await waitFor(tester, find.byTooltip('Add connection')));
      await frames(tester, 30);
      await tapText(tester, 'Mobile SIM');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone number'),
        '9876543210',
      );
      await tapText(tester, 'Save');
      await frames(tester, 40);
      await waitFor(tester, find.text('No recharge recorded'));

      // 3. Record a 28-day recharge.
      await tapText(tester, 'Recharge');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount'),
        '299',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Number of days'),
        '28',
      );
      await frames(tester, 10);
      await tapText(tester, 'Save');
      await frames(tester, 40);
      final expiry = LocalDate.today().addDays(27);
      await waitFor(tester, find.text('Recharge validity'));
      expect(find.textContaining('Valid till'), findsWidgets);

      // 4. Import a recharge SMS for the same number.
      final conn = (await db.select(db.connections).get()).single;
      final today = LocalDate.today();
      final sms =
          'Recharge of Rs. 349 successful for Jio Number 9876543210 on '
          '${today.day.toString().padLeft(2, '0')}-${today.month.toString().padLeft(2, '0')}-${today.year}. '
          'Validity: 28 Days. Transaction ID: IT12345678.';
      await tester.pageBack();
      await frames(tester, 30);
      await tapTab(tester, 'Home');
      await tester.tap(
        await waitFor(tester, find.byTooltip('Import recharge SMS')),
      );
      await frames(tester, 30);
      await tester.enterText(
        await waitFor(tester, find.widgetWithText(TextField, 'SMS text')),
        sms,
      );
      await tapText(tester, 'Read message');
      await frames(tester, 20);
      // The candidate list and the button are below the fold, and lists only
      // build what is near the viewport, so scroll to them.
      final page = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.textContaining('Number matches'),
        250,
        scrollable: page,
      );
      expect(find.textContaining('Number matches'), findsOneWidget);
      // The parser named the operator (not its internal id).
      await tester.scrollUntilVisible(find.text('Jio'), -250, scrollable: page);
      await tester.scrollUntilVisible(
        find.text('Review and save'),
        250,
        scrollable: page,
      );
      await tapText(tester, 'Review and save');
      await tapText(tester, 'Save');
      await frames(tester, 30);
      // Different amount from today's first recharge, so no duplicate prompt.
      await frames(tester, 30);

      final recharges = await db.select(db.recharges).get();
      expect(recharges.length, 2);
      expect(recharges.map((r) => r.amount).toSet(), {29900, 34900});
      expect(recharges.any((r) => r.source == RecordSource.sms), isTrue);
      expect(recharges.firstWhere((r) => r.amount == 29900).expiryDate, expiry);
      final imports = await db.select(db.smsImports).get();
      expect(imports.single.confirmationStatus, SmsImportStatus.confirmed);
      expect(
        imports.single.messageContent,
        isNull,
        reason: 'message text is not kept',
      );

      // 5. Reminders are planned from the database (stable, de-duplicated).
      final plan = await ReminderSync(
        db,
        notifications,
      ).buildPlan(const AppSettings());
      expect(plan.where((p) => p.connectionId == conn.id), isNotEmpty);
      expect(plan.map((p) => p.id).toSet().length, plan.length);

      await db.close();
    },
  );
}
