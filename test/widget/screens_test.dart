import 'package:drift/drift.dart' show Value;
import 'package:simkeeper/features/plans/data/plan_preset_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/utilities/formatters.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/shared/models/enums.dart';

import '../helpers/app_harness.dart';
import '../helpers/fixtures.dart';

/// Seeds data on the real clock so statuses are deterministic relative to
/// today: one active SIM, one expired SIM, one broadband line.
Future<AppDatabase> seeded() async {
  final db = testDb();
  final fx = Fx(db);
  final today = LocalDate.today();
  final dad = await fx.owner('Father', rel: Relationship.father);
  final me = await fx.owner('Me', primary: true);
  final phone = await fx.device('Pixel 9');
  final active = await fx.sim('+919876543210', ownerId: dad, deviceId: phone);
  final expired = await fx.sim(
    '+919123456789',
    ownerId: me,
    providerId: 'in_airtel',
  );
  final rr = RechargeRepository(db);
  await rr.add(fx.recharge(active, date: today.addDays(-2), days: 84));
  await rr.add(fx.recharge(expired, date: today.addDays(-60), days: 28));
  await fx.broadband(ownerId: me, nextDue: today.addDays(20));
  return db;
}

void main() {
  testWidgets('first launch shows the welcome guide on the dashboard', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Welcome to SIMKeeper'), findsOneWidget);
    // Home has no add buttons; the guide points to the tabs instead.
    expect(find.text('Add family and friends'), findsOneWidget);
    expect(find.byTooltip('Add connection'), findsNothing);
    // Five primary destinations.
    // Five tabs: the selected one shows its name, the others their icon
    // (with the name as a tooltip).
    expect(find.text('Home'), findsWidgets);
    for (final label in ['Connections', 'People', 'Devices', 'Settings']) {
      expect(find.byTooltip(label), findsOneWidget);
    }
  });

  testWidgets('dashboard summarises connections from the database', (
    tester,
  ) async {
    await pumpApp(tester, db: await seeded());
    expect(find.byTooltip('Connections'), findsOneWidget);
    expect(find.text('Spent this month'), findsOneWidget);
    // One SIM is expired, so Home flags it with a one-tap Recharge action.
    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Recharge'), findsOneWidget);
    expect(find.text('At a glance'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Coming up'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Coming up'), findsOneWidget);
  });

  testWidgets('connections list filters by category and status tab', (
    tester,
  ) async {
    final h = await pumpApp(tester, db: await seeded());
    await tester.tap(find.byTooltip('Connections'));
    await settle(tester);
    expect(find.text('+91 98765 43210'), findsOneWidget);
    expect(find.text('+91 91234 56789'), findsOneWidget);
    expect(find.text('A/c ACC12345678'), findsOneWidget);

    // All filters live in one two-pane sheet: categories left, options
    // right; nothing changes until Apply.
    await tester.tap(find.byTooltip('Filter and sort'));
    await settle(tester);
    await tester.tap(find.text('SIMs').last);
    await settle(tester, 5);
    await tester.tap(find.text('Status').last);
    await settle(tester, 5);
    await tester.tap(find.text('Expired recharge').last);
    await settle(tester, 5);
    expect(find.text('A/c ACC12345678'), findsOneWidget); // not applied yet
    await tester.tap(find.textContaining('Show 1 connection'));
    await settle(tester);
    expect(find.text('A/c ACC12345678'), findsNothing);
    expect(find.text('+91 91234 56789'), findsOneWidget);
    expect(find.text('+91 98765 43210'), findsNothing);
    expect(h.db, isNotNull);
  });

  testWidgets('adding a SIM validates the number and saves it', (tester) async {
    final h = await pumpApp(tester, db: await seeded());
    await tester.tap(find.byTooltip('Connections'));
    await settle(tester);
    await tester.tap(find.byTooltip('Add connection'));
    await settle(tester);
    await tester.tap(find.text('Mobile SIM'));
    await settle(tester);
    expect(find.text('Add Mobile SIM'), findsOneWidget);
    // You are the default owner; no type switcher inside the form.
    expect(find.text('Me (you)'), findsOneWidget);
    expect(find.text('Broadband'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '12345',
    );
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Save as an unverified number'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '98989 89898',
    );
    await tester.tap(find.text('Save'));
    await settle(tester, 40);

    final sims = await tester.runAsync(
      () => h.db.select(h.db.simDetails).get(),
    );
    expect(sims!.map((s) => s.phoneNumber), contains('+919898989898'));
    // Lands on the new connection's detail screen.
    expect(find.text('Recharge validity'), findsOneWidget);
    expect(find.text('No recharge recorded'), findsOneWidget);
  });

  testWidgets('duplicate numbers are refused in the form', (tester) async {
    await pumpApp(tester, db: await seeded());
    await tester.tap(find.byTooltip('Connections'));
    await settle(tester);
    await tester.tap(find.byTooltip('Add connection'));
    await settle(tester);
    await tester.tap(find.text('Mobile SIM'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '9876543210',
    );
    await tester.tap(find.text('Save'));
    await settle(tester, 40);
    expect(find.text('This number is already saved'), findsOneWidget);
  });

  testWidgets(
    'recording a recharge shows the computed expiry and schedules reminders',
    (tester) async {
      final db = testDb();
      final fx = Fx(db);
      final id = await fx.sim('+919000000077');
      final h = await pumpApp(tester, db: db);
      await tester.tap(find.byTooltip('Connections'));
      await settle(tester);
      await tester.tap(find.text('+91 90000 00077'));
      await settle(tester);
      await tester.tap(find.text('Recharge').first);
      await settle(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount'),
        '299',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Number of days'),
        '28',
      );
      await settle(tester, 5);
      final expiry = LocalDate.today().addDays(27);
      expect(find.textContaining('Valid till'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await settle(tester, 60);

      final recharges = await tester.runAsync(
        () => db.select(db.recharges).get(),
      );
      expect(recharges!.single.amount, 29900);
      expect(recharges.single.expiryDate, expiry);
      expect(h.notifications.confirmations, isNotEmpty);
      // The debounced sync produced a plan for this connection.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await settle(tester, 20);
      expect(h.notifications.lastPlan.any((p) => p.connectionId == id), isTrue);
    },
  );

  testWidgets('adding a person from the People tab', (tester) async {
    final h = await pumpApp(tester);
    await tester.tap(find.byTooltip('People'));
    await settle(tester);
    await tester.tap(find.text('Add your details'));
    await settle(tester);
    expect(find.text('Your details'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name'),
      'Arjun',
    );
    await tester.tap(find.text('Save'));
    await settle(tester, 40);
    final owners = await tester.runAsync(() => h.db.select(h.db.owners).get());
    expect(owners!.single.name, 'Arjun');
    expect(owners.single.relationship, Relationship.self);
    expect(owners.single.isPrimary, isTrue);
  });

  testWidgets('device form shows distinct Android and Apple artwork', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Devices'));
    await settle(tester);
    await tester.tap(find.text('Add device').first);
    await settle(tester);
    expect(find.bySemanticsLabel('Android phone'), findsWidgets);
    await tester.tap(find.text('iPhone'));
    await settle(tester);
    expect(find.bySemanticsLabel('Apple iPhone'), findsWidgets);
  });

  testWidgets('adding a connection asks for your details first', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Connections'));
    await settle(tester);
    await tester.tap(find.byTooltip('Add connection'));
    await settle(tester);
    expect(find.text('Add your details first'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await settle(tester);
    expect(find.text('Add a connection'), findsNothing);
  });

  testWidgets('Father can only be chosen once; Self is never offered', (
    tester,
  ) async {
    await pumpApp(tester, db: await seeded());
    await tester.tap(find.byTooltip('People'));
    await settle(tester);
    await tester.tap(find.byTooltip('Add person'));
    await settle(tester);
    expect(find.text('Add person'), findsOneWidget);
    final father = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Father'),
    );
    expect(father.onSelected, isNull);
    expect(find.text('Father is already set for Father.'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Self'), findsNothing);

    // A custom name that means "father" is refused too.
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'X');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Other'));
    await settle(tester, 5);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Describe it (optional)'),
      'Papa',
    );
    await settle(tester, 5);
    expect(find.textContaining('"Papa" means Father'), findsOneWidget);
  });

  testWidgets('the Expenses period sticks after leaving the page', (
    tester,
  ) async {
    await pumpApp(tester, db: await seeded());
    final router = GoRouter.of(tester.element(find.byTooltip('Connections')));
    router.push('/analytics');
    await settle(tester);
    expect(find.textContaining('Last 12 months'), findsWidgets);
    await tester.tap(find.byTooltip('Choose period'));
    await settle(tester);
    await tester.tap(find.text('This month').last);
    await settle(tester);
    expect(find.textContaining('This month'), findsWidgets);

    router.pop();
    await settle(tester);
    router.push('/analytics');
    await settle(tester);
    expect(find.textContaining('This month'), findsWidgets);
    expect(find.textContaining('Last 12 months'), findsNothing);
  });

  testWidgets('editing a recharge keeps its saved date in the calendar', (
    tester,
  ) async {
    final db = testDb();
    final fx = Fx(db);
    final id = await fx.sim('+919000000088');
    final saved = LocalDate.today().addDays(-40);
    final rid = await RechargeRepository(db)
        .add(fx.recharge(id, date: saved, days: 28));
    await pumpApp(tester, db: db);
    GoRouter.of(tester.element(find.byTooltip('Connections')))
        .push('/recharge/$rid/edit');
    await settle(tester);
    expect(find.text('Edit recharge'), findsOneWidget);
    expect(find.text(Fmt.date(saved)), findsOneWidget);
    await tester.tap(find.text(Fmt.date(saved)));
    await settle(tester);
    // The calendar opens on the saved month and day.
    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(LocalDate.fromDateTime(picker.initialDate!), saved);
  });

  testWidgets('a recharge can be entered by its expiry date', (tester) async {
    final db = testDb();
    final fx = Fx(db);
    final id = await fx.sim('+919000000099');
    final h = await pumpApp(
      tester,
      db: db,
      prefs: {'settings.rememberRechargeEntry': true},
    );
    final router = GoRouter.of(tester.element(find.byTooltip('Connections')));
    router.push('/connection/$id/recharge/new');
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '199');
    // Switch to entering the expiry date: it starts as today + 27.
    await tester.tap(find.text('Expiry date').first);
    await settle(tester, 5);
    final expiry = LocalDate.today().addDays(27);
    expect(find.text(Fmt.date(expiry)), findsOneWidget);
    expect(
      find.text('Recharged on ${Fmt.date(LocalDate.today())}'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await settle(tester, 40);
    final r = (await tester.runAsync(() => db.select(db.recharges).get()))!;
    expect(r.single.rechargeDate, LocalDate.today());
    expect(r.single.expiryDate, expiry);
    expect(r.single.expiryOverridden, isFalse);
    expect(r.single.autoRenew, isFalse);
    // Remembered for next time.
    router.push('/connection/$id/recharge/new');
    await settle(tester);
    expect(find.text('Expiry date (last valid day)'), findsOneWidget);
    expect(h.db, isNotNull);
  });

  testWidgets('a saved plan fills the recharge form except the dates', (
    tester,
  ) async {
    final db = testDb();
    final fx = Fx(db);
    final id = await fx.sim('+919000000098');
    await PlanPresetRepository(db).save(
      PlanPresetsCompanion.insert(
        id: '',
        name: 'Jio 349 plan',
        serviceModel: ServiceModel.prepaid,
        basePrice: 34900,
        providerId: const Value('in_jio'),
        validityValue: const Value(28),
        dataAllowance: const Value('2 GB/day'),
        callingBenefits: const Value('Unlimited calls'),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
    await pumpApp(tester, db: db);
    GoRouter.of(tester.element(find.byTooltip('Connections')))
        .push('/connection/$id/recharge/new');
    await settle(tester);
    await tester.tap(find.text('Use a saved plan'));
    await settle(tester);
    await tester.tap(find.text('Jio 349 plan'));
    await settle(tester);
    String field(String label) => tester
        .widget<TextFormField>(find.widgetWithText(TextFormField, label))
        .controller!
        .text;
    expect(field('Amount'), '349');
    expect(field('Number of days'), '28');
    expect(field('Plan name (optional)'), 'Jio 349 plan');
    expect(field('Data'), '2 GB/day');
    expect(field('Calls'), 'Unlimited calls');
    // Dates are left alone: today is still the recharge date.
    expect(find.text(Fmt.date(LocalDate.today())), findsOneWidget);
  });

  testWidgets('plan presets add GST by default only for postpaid', (
    tester,
  ) async {
    await pumpApp(tester);
    final router = GoRouter.of(tester.element(find.byTooltip('Connections')));
    router.push('/plans/new?model=billing');
    await settle(tester);
    Switch gst() => tester.widget<Switch>(
      find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Add 18% GST on top'),
        matching: find.byType(Switch),
      ),
    );
    expect(gst().value, isTrue);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Base price'),
      '599',
    );
    await settle(tester, 5);
    // ₹599 + 18% = ₹706.82
    expect(find.textContaining('706.82'), findsOneWidget);
    await tester.tap(find.text('Prepaid'));
    await settle(tester, 5);
    expect(gst().value, isFalse);
  });

  testWidgets('settings toggles persist', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    expect(find.text('Count the recharge day as day 1'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await settle(tester);
    final theme = Theme.of(
      tester.element(find.bySemanticsLabel('Settings').first),
    );
    expect(theme.brightness, Brightness.dark);
  });
}
