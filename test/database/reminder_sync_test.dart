import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/notifications/notification_service.dart';
import 'package:simkeeper/core/notifications/reminder_sync.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/features/reminders/data/reminder_repository.dart';
import 'package:simkeeper/features/reminders/domain/reminder_planner.dart';
import 'package:simkeeper/features/settings/data/app_settings.dart';
import 'package:simkeeper/shared/models/enums.dart';

import '../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late Fx fx;
  late ReminderSync sync;
  final now = DateTime(2026, 6, 1, 8);

  setUp(() {
    db = memoryDb();
    fx = Fx(db);
    sync = ReminderSync(db, NotificationService());
  });
  tearDown(() => db.close());

  test('SIM expiry and broadband due dates become reminders', () async {
    final dad = await fx.owner('Father', rel: Relationship.father);
    final sim = await fx.sim('+919876543210', ownerId: dad);
    await RechargeRepository(db)
        .add(fx.recharge(sim, date: LocalDate(2026, 5, 20)));
    await fx.broadband(nextDue: LocalDate(2026, 6, 20));

    final plan = await sync.buildPlan(const AppSettings(), now: now);
    final simReminders = plan.where((p) => p.connectionId == sim).toList();
    // Expiry 16 Jun → 9, 13, 15, 16 Jun.
    expect(simReminders.map((p) => p.date), [
      LocalDate(2026, 6, 9),
      LocalDate(2026, 6, 13),
      LocalDate(2026, 6, 15),
      LocalDate(2026, 6, 16),
    ]);
    expect(simReminders.first.body, contains('+91 ••••••3210 · Father'));
    final billReminders = plan.where((p) => p.title.contains('payment due'));
    expect(billReminders.length, 4);
  });

  test('unmasked numbers when masking is off', () async {
    final sim = await fx.sim('+919876543210');
    await RechargeRepository(db)
        .add(fx.recharge(sim, date: LocalDate(2026, 5, 20)));
    final plan = await sync.buildPlan(
      const AppSettings(maskNumbersInNotifications: false),
      now: now,
    );
    expect(plan.first.body, contains('+91 98765 43210'));
  });

  test(
    'archived, deactivated and disabled connections get no reminders',
    () async {
      final a = await fx.sim('+919000000001');
      final b = await fx.sim('+919000000002');
      final c = await fx.sim('+919000000003');
      final rr = RechargeRepository(db);
      for (final id in [a, b, c]) {
        await rr.add(fx.recharge(id, date: LocalDate(2026, 5, 20)));
      }
      await fx.connections.archive(a);
      await fx.connections.setServiceStatus(b, ServiceStatus.deactivated);
      await ReminderRepository(db).setConnectionOptions(c, enabled: false);
      expect(await sync.buildPlan(const AppSettings(), now: now), isEmpty);
    },
  );

  test('custom reminders are included; edits change the plan', () async {
    final sim = await fx.sim('+919000000004');
    final rr = RechargeRepository(db);
    final rid = await rr.add(fx.recharge(sim, date: LocalDate(2026, 5, 20)));
    await ReminderRepository(db).saveCustom(
      CustomRemindersCompanion.insert(
        id: '',
        title: 'Renew JioAirFiber',
        date: LocalDate(2026, 7, 1),
        createdAt: DateTime(2026),
      ),
    );
    final before = await sync.buildPlan(const AppSettings(), now: now);
    expect(before.any((p) => p.kind == ReminderKind.custom), isTrue);

    await rr.update(
      rid,
      RechargesCompanion(expiryDate: Value(LocalDate(2026, 6, 30))),
    );
    final after = await sync.buildPlan(const AppSettings(), now: now);
    final simDates = after
        .where((p) => p.connectionId == sim)
        .map((p) => p.date);
    expect(simDates.last, LocalDate(2026, 6, 30));
    expect(
      before.map((p) => p.id).toSet().containsAll(after.map((p) => p.id)),
      isFalse,
    );
  });
}
