import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/features/owners/domain/relationship_rules.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/analytics/domain/expense_ledger.dart';
import 'package:simkeeper/features/connections/data/connection_repository.dart';
import 'package:simkeeper/features/payments/data/billing_repository.dart';
import 'package:simkeeper/features/providers/data/provider_catalogue.dart';
import 'package:simkeeper/features/providers/data/provider_repository.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/features/reminders/data/reminder_repository.dart';
import 'package:simkeeper/features/sms_import/data/sms_import_repository.dart';
import 'package:simkeeper/features/sms_import/domain/sms_parser.dart';
import 'package:simkeeper/shared/models/enums.dart';

import '../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late Fx fx;

  setUp(() {
    db = memoryDb();
    fx = Fx(db);
  });
  tearDown(() => db.close());

  group('providers', () {
    test('bundled catalogue is seeded on open and is idempotent', () async {
      final all = await db.select(db.providers).get();
      expect(all.length, ProviderCatalogue.all.length);
      await db.seedProviders();
      expect((await db.select(db.providers).get()).length, all.length);
      final jio = all.firstWhere((p) => p.id == 'in_jio');
      expect(
        ProviderRepository.kindsOf(jio),
        contains(ConnectionKind.broadband),
      );
    });

    test(
      'custom providers: add, archive when used, delete when unused',
      () async {
        final repo = ProviderRepository(db);
        final id = await repo.addCustom(
          name: 'Local ISP',
          countryIso: 'in',
          kinds: {ConnectionKind.broadband},
        );
        final row = (await repo.all()).firstWhere((p) => p.id == id);
        expect(row.isCustom, isTrue);
        expect(row.countryIso, 'IN');
        final conn = await fx.broadband(providerId: id);
        expect(
          await repo.deleteCustom(id),
          isFalse,
          reason: 'in use → archived',
        );
        expect(
          (await repo.all()).firstWhere((p) => p.id == id).isArchived,
          isTrue,
        );
        await fx.connections.deletePermanently(conn);
        expect(await repo.deleteCustom(id), isTrue);
      },
    );

    test('archived bundled provider stays archived after re-seed', () async {
      await ProviderRepository(db).setArchived('in_mtnl', true);
      await db.seedProviders();
      final mtnl = await (db.select(
        db.providers,
      )..where((t) => t.id.equals('in_mtnl'))).getSingle();
      expect(mtnl.isArchived, isTrue);
    });
  });

  group('connections, owners and devices', () {
    test(
      'create SIM with owner and device; default reminders; timeline',
      () async {
        final me = await fx.owner('Me', primary: true);
        final phone = await fx.device('Pixel 9');
        final id = await fx.sim('+919876543210', ownerId: me, deviceId: phone);
        final reminders = await ReminderRepository(db).all();
        expect(reminders.map((r) => r.daysBefore).toSet(), {7, 3, 1, 0});
        final events = await fx.timeline(id);
        expect(events.single.type, TimelineEventType.created);
        expect(events.single.connectionSnapshot, 'Jio · +91 ••••••3210');
        final view = (await fx.views(LocalDate(2026, 6, 1))).single;
        expect(view.ownerName, 'Me');
        expect(view.deviceName, 'Pixel 9');
        expect(
          view.status,
          ConnectionStatus.unknown,
          reason: 'no recharge yet',
        );
      },
    );

    test('all SIM forms and usages can be stored', () async {
      var n = 0;
      for (final form in SimForm.values) {
        for (final usage in SimUsage.values) {
          await fx.sim(
            '+9198765432${(n++).toString().padLeft(2, '0')}',
            form: form,
            usage: usage,
          );
        }
      }
      final sims = await db.select(db.simDetails).get();
      expect(sims.length, SimForm.values.length * SimUsage.values.length);
    });

    test('duplicate numbers are rejected', () async {
      await fx.sim('+919876543210');
      expect(
        () => fx.sim('+919876543210'),
        throwsA(isA<DuplicateNumberException>()),
      );
    });

    test(
      'owner, payer and device changes are independent and logged',
      () async {
        final dad = await fx.owner('Father', rel: Relationship.father);
        final me = await fx.owner('Me');
        final mum = await fx.owner('Mother', rel: Relationship.mother);
        final myPhone = await fx.device('Nothing Phone');
        final dadPhone = await fx.device('Samsung');
        final id = await fx.sim(
          '+919123456789',
          ownerId: dad,
          deviceId: myPhone,
          payerId: mum,
        );

        var view = (await fx.views(LocalDate(2026, 6, 1))).single;
        expect(view.ownerName, 'Father');
        expect(view.deviceName, 'Nothing Phone');
        expect(view.effectivePayer!.name, 'Mother');

        await fx.connections.transferOwner(id, me);
        await fx.connections.assignDevice(id, dadPhone, slot: SimSlot.sim2);
        await fx.connections.setPayer(id, null);
        await fx.connections.setServiceStatus(id, ServiceStatus.suspended);

        view = (await fx.views(LocalDate(2026, 6, 1))).single;
        expect(view.ownerName, 'Me');
        expect(view.deviceName, 'Samsung');
        expect(view.sim!.simSlot, SimSlot.sim2);
        expect(
          view.effectivePayer!.name,
          'Me',
          reason: 'owner pays when no payer',
        );
        expect(view.status, ConnectionStatus.suspended);

        final events = await fx.timeline(id);
        final byType = {for (final e in events) e.type: e};
        expect(byType[TimelineEventType.ownerChanged]!.previousValue, 'Father');
        expect(byType[TimelineEventType.ownerChanged]!.newValue, 'Me');
        expect(byType[TimelineEventType.deviceChanged]!.newValue, 'Samsung');
        expect(byType[TimelineEventType.payerChanged]!.previousValue, 'Mother');
        expect(byType[TimelineEventType.statusChanged]!.newValue, 'Suspended');
      },
    );

    test('deleting an owner reassigns or unassigns, never deletes', () async {
      final dad = await fx.owner('Father');
      final me = await fx.owner('Uncle');
      final a = await fx.sim('+919000000001', ownerId: dad);
      final b = await fx.sim('+919000000002', ownerId: dad, payerId: dad);
      await RechargeRepository(db)
          .add(fx.recharge(a, date: LocalDate(2026, 5, 1), payerId: dad));

      await fx.owners.delete(dad, reassignTo: me);
      var views = await fx.views(LocalDate(2026, 6, 1));
      expect(views.length, 2);
      expect(views.every((v) => v.owner?.id == me), isTrue);
      expect(views.firstWhere((v) => v.id == b).payer?.id, me);
      // Recharge kept; its payer reference cleared by the FK.
      final r = await db.select(db.recharges).getSingle();
      expect(r.payerId, isNull);

      await fx.owners.delete(me);
      views = await fx.views(LocalDate(2026, 6, 1));
      expect(views.length, 2);
      expect(views.every((v) => v.owner == null), isTrue);
      final events = await fx.timeline(a);
      expect(
        events.where((e) => e.type == TimelineEventType.ownerChanged).length,
        2,
      );
      // You (Self) can never be removed.
      final self = await fx.owner('Me');
      expect(() => fx.owners.delete(self), throwsA(isA<OwnerRuleException>()));
    });

    test('deleting a device keeps its SIMs (unassigned) and history', () async {
      final phone = await fx.device('Old Phone');
      final id = await fx.sim('+919000000003', deviceId: phone);
      await RechargeRepository(db)
          .add(fx.recharge(id, date: LocalDate(2026, 5, 1)));
      await fx.devices.delete(phone);
      final view = (await fx.views(LocalDate(2026, 5, 10))).single;
      expect(view.device, isNull);
      expect(view.sim!.simSlot, SimSlot.unassigned);
      expect(view.recharges.length, 1);
      expect(
        (await fx.timeline(id)).last.type,
        TimelineEventType.deviceChanged,
      );
    });

    test(
      'archive hides nothing financial; permanent delete is explicit',
      () async {
        final id = await fx.sim('+919000000004');
        await RechargeRepository(db)
            .add(fx.recharge(id, date: LocalDate(2026, 5, 1)));

        // Financial records block an accidental raw delete.
        expect(
          () => (db.delete(db.connections)..where((t) => t.id.equals(id))).go(),
          throwsA(isA<Exception>()),
        );

        await fx.connections.archive(id);
        var view = (await fx.views(LocalDate(2026, 5, 10))).single;
        expect(view.isArchived, isTrue);
        expect(view.recharges.length, 1);
        expect(view.deadlines, isEmpty, reason: 'archived → no reminders');
        await fx.connections.unarchive(id);
        view = (await fx.views(LocalDate(2026, 5, 10))).single;
        expect(view.isArchived, isFalse);

        await fx.connections.deletePermanently(id);
        expect(await db.select(db.connections).get(), isEmpty);
        expect(await db.select(db.recharges).get(), isEmpty);
        final events = await db.select(db.timelineEvents).get();
        expect(events.any((e) => e.type == TimelineEventType.deleted), isTrue);
        expect(
          events.every((e) => e.connectionId == null),
          isTrue,
          reason: 'history kept as snapshots',
        );
      },
    );

    test('number port updates provider and portability notes', () async {
      final id = await fx.sim('+919000000005');
      await fx.connections.recordPort(id, 'in_airtel', note: 'Ported from Jio');
      final c = await (db.select(
        db.connections,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(c.providerId, 'in_airtel');
      expect(c.portabilityNotes, contains('Ported from Jio'));
      final e = (await fx.timeline(id)).last;
      expect(e.type, TimelineEventType.providerChanged);
      expect(e.previousValue, 'Jio');
      expect(e.newValue, 'Airtel');
    });
  });

  group('recharges', () {
    test(
      'multiple recharges are kept; coverage chains advance recharges',
      () async {
        final id = await fx.sim('+919000000010');
        final repo = RechargeRepository(db);
        await repo.add(fx.recharge(id, date: LocalDate(2026, 5, 1)));
        await repo.add(
          fx.recharge(id, date: LocalDate(2026, 5, 29), amount: 34900),
        );
        final view = (await fx.views(LocalDate(2026, 6, 1))).single;
        expect(view.recharges.length, 2);
        expect(view.latestRecharge!.amount, 34900);
        expect(view.coverage.expiry, LocalDate(2026, 6, 25));
        expect(view.status, ConnectionStatus.active);
      },
    );

    test('expired recharge is not deactivation', () async {
      final id = await fx.sim('+919000000011');
      await RechargeRepository(db)
          .add(fx.recharge(id, date: LocalDate(2026, 1, 1)));
      final view = (await fx.views(LocalDate(2026, 6, 1))).single;
      expect(view.status, ConnectionStatus.expired);
      expect(view.serviceStatus, ServiceStatus.active);
    });

    test('duplicate detection by date+amount or transaction ref', () async {
      final id = await fx.sim('+919000000012');
      final repo = RechargeRepository(db);
      await repo.add(
        fx.recharge(id, date: LocalDate(2026, 5, 1), ref: 'TXN123'),
      );
      expect(
        await repo.findDuplicates(
          connectionId: id,
          rechargeDate: LocalDate(2026, 5, 1),
          amount: 29900,
        ),
        hasLength(1),
      );
      expect(
        await repo.findDuplicates(
          connectionId: id,
          rechargeDate: LocalDate(2026, 5, 9),
          amount: 100,
          transactionRef: 'txn123',
        ),
        hasLength(1),
      );
      expect(
        await repo.findDuplicates(
          connectionId: id,
          rechargeDate: LocalDate(2026, 5, 2),
          amount: 29900,
        ),
        isEmpty,
      );
    });

    test('editing a recharge logs before/after', () async {
      final id = await fx.sim('+919000000013');
      final repo = RechargeRepository(db);
      final rid = await repo.add(fx.recharge(id, date: LocalDate(2026, 5, 1)));
      await repo.update(
        rid,
        RechargesCompanion(
          expiryDate: Value(LocalDate(2026, 6, 5)),
          expiryOverridden: const Value(true),
        ),
      );
      final e = (await fx.timeline(id)).last;
      expect(e.type, TimelineEventType.rechargeUpdated);
      expect(e.previousValue, contains('2026-05-28'));
      expect(e.newValue, contains('2026-06-05'));
    });
  });

  group('bills and payments', () {
    test(
      'recording a bill advances the due date; old bills untouched',
      () async {
        final id = await fx.broadband(nextDue: LocalDate(2026, 6, 10));
        final repo = BillingRepository(db);
        final b1 = await repo.addBill(
          BillsCompanion.insert(
            id: 'b1',
            connectionId: id,
            amount: 99900,
            dueDate: LocalDate(2026, 6, 10),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
        var plan = await db.select(db.billingPlans).getSingle();
        expect(plan.nextDueDate, LocalDate(2026, 7, 10));
        await repo.addBill(
          BillsCompanion.insert(
            id: 'b2',
            connectionId: id,
            amount: 99900,
            dueDate: LocalDate(2026, 7, 10),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
        plan = await db.select(db.billingPlans).getSingle();
        expect(plan.nextDueDate, LocalDate(2026, 8, 10));
        expect((await repo.billById(b1))!.amount, 99900);
      },
    );

    test('partial payments, refunds, waivers and overdue', () async {
      final id = await fx.broadband(nextDue: LocalDate(2026, 6, 10));
      final repo = BillingRepository(db);
      await repo.addBill(
        BillsCompanion.insert(
          id: 'b1',
          connectionId: id,
          amount: 100000,
          dueDate: LocalDate(2026, 6, 10),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      PaymentsCompanion pay(
        int amount, {
        PaymentKind kind = PaymentKind.payment,
      }) => PaymentsCompanion.insert(
        id: '',
        connectionId: id,
        billId: const Value('b1'),
        amount: amount,
        paymentDate: LocalDate(2026, 6, 5),
        kind: Value(kind),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ).copyWith(id: const Value.absent());

      await repo.addPayment(pay(40000));
      var view = (await fx.views(LocalDate(2026, 6, 6))).single;
      expect(view.bills.single.status, BillStatus.partiallyPaid);
      expect(view.bills.single.state.outstanding, 60000);
      expect(view.status, ConnectionStatus.dueSoon);

      view = (await fx.views(LocalDate(2026, 6, 11))).single;
      expect(view.bills.single.status, BillStatus.overdue);
      expect(view.status, ConnectionStatus.overdue);

      await repo.addPayment(pay(60000));
      view = (await fx.views(LocalDate(2026, 6, 11))).single;
      expect(view.bills.single.status, BillStatus.paid);
      expect(view.status, ConnectionStatus.active);

      await repo.addPayment(pay(10000, kind: PaymentKind.refund));
      view = (await fx.views(LocalDate(2026, 6, 11))).single;
      expect(view.bills.single.state.paid, 90000);

      await repo.setWaived('b1', true);
      view = (await fx.views(LocalDate(2026, 6, 11))).single;
      expect(view.bills.single.status, BillStatus.waived);
    });

    test('deleting a bill keeps its payments (as unlinked)', () async {
      final id = await fx.broadband();
      final repo = BillingRepository(db);
      await repo.addBill(
        BillsCompanion.insert(
          id: 'b1',
          connectionId: id,
          amount: 5000,
          dueDate: LocalDate(2026, 6, 10),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      await repo.payBillInFull(
        'b1',
        outstanding: 5000,
        on: LocalDate(2026, 6, 1),
      );
      await repo.deleteBill('b1');
      final p = await db.select(db.payments).getSingle();
      expect(p.billId, isNull);
      expect(p.amount, 5000);
    });
  });

  group('expenses', () {
    test(
      'per-currency totals, refunds, exclusion and payer attribution',
      () async {
        final me = await fx.owner('Me');
        final dad = await fx.owner('Father');
        final a = await fx.sim('+919000000020', ownerId: dad, payerId: me);
        final us = await fx.sim(
          '+12025550123',
          providerId: 'us_tmobile',
          country: 'US',
          ownerId: me,
        );
        final excluded = await fx.sim(
          '+919000000021',
          ownerId: me,
          exclude: true,
        );
        final bb = await fx.broadband(ownerId: dad);
        final rr = RechargeRepository(db);
        await rr.add(
          fx.recharge(a, date: LocalDate(2026, 5, 3), amount: 29900),
        );
        await rr.add(
          fx.recharge(
            us,
            date: LocalDate(2026, 5, 4),
            amount: 5000,
            currency: 'USD',
          ),
        );
        await rr.add(
          fx.recharge(excluded, date: LocalDate(2026, 5, 5), amount: 99999),
        );
        final br = BillingRepository(db);
        await br.addPayment(
          PaymentsCompanion.insert(
            id: 'p1',
            connectionId: bb,
            amount: 99900,
            paymentDate: LocalDate(2026, 5, 9),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
        await br.addPayment(
          PaymentsCompanion.insert(
            id: 'p2',
            connectionId: bb,
            amount: 9900,
            kind: const Value(PaymentKind.refund),
            paymentDate: LocalDate(2026, 5, 20),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        final views = await fx.views(LocalDate(2026, 5, 31));
        final ledger = ExpenseLedger.fromViews(views);
        final may = DateRange.thisMonth(LocalDate(2026, 5, 15));
        final total = ledger.total(may);
        expect(
          total.of('INR'),
          29900 + 99900 - 9900,
          reason: 'excluded SIM left out',
        );
        expect(total.of('USD'), 5000, reason: 'currencies never mixed');
        expect(ledger.rechargeTotal(may).of('INR'), 29900);
        expect(ledger.broadbandTotal(may).of('INR'), 90000);

        final byPayer = ledger.groupBy(ExpenseGroup.payer, may);
        expect(
          byPayer[me]!.of('INR'),
          29900,
          reason: 'Me pays for Father\'s SIM',
        );
        expect(byPayer[dad]!.of('INR'), 90000);
        final byOwner = ledger.groupBy(ExpenseGroup.owner, may);
        expect(byOwner[dad]!.of('INR'), 29900 + 90000);

        final withExcluded = ExpenseLedger.fromViews(
          views,
          includeExcluded: true,
        );
        expect(withExcluded.total(may).of('INR'), 29900 + 90000 + 99999);

        final months = ledger.byMonth(
          DateRange(LocalDate(2026, 3, 1), LocalDate(2026, 5, 31)),
        );
        expect(months.keys, [
          LocalDate(2026, 3, 1),
          LocalDate(2026, 4, 1),
          LocalDate(2026, 5, 1),
        ]);
        expect(months[LocalDate(2026, 4, 1)]!.isEmpty, isTrue);

        final est = estimatedMonthly(views);
        expect(
          est.of('INR'),
          greaterThan(99900),
          reason: 'broadband + prepaid estimate',
        );
      },
    );
  });

  group('reminders and SMS log', () {
    test('replacing offsets merges duplicates', () async {
      final id = await fx.sim('+919000000030');
      final repo = ReminderRepository(db);
      await repo.replaceFor(id, const [
        ReminderSetting(daysBefore: 5, minutes: 600),
        ReminderSetting(daysBefore: 5, minutes: 700),
        ReminderSetting(daysBefore: 0, minutes: 600),
      ]);
      final rows = await repo.all();
      expect(rows.map((r) => r.daysBefore).toList()..sort(), [0, 5]);
    });

    test(
      'SMS import is recognised the second time; text is not kept',
      () async {
        final repo = SmsImportRepository(db);
        const msg = 'Recharge of Rs 299 successful. Validity 28 days.';
        final parsed = SmsParser().parse(
          msg,
          receivedOn: LocalDate(2026, 6, 1),
        );
        expect(await repo.previousImport(msg), isNull);
        await repo.record(
          message: msg,
          parsed: parsed,
          status: SmsImportStatus.confirmed,
        );
        final again = await repo.previousImport(
          '  Recharge of Rs 299   successful. Validity 28 days. ',
        );
        expect(again, isNotNull);
        expect(again!.messageContent, isNull);
        expect(again.parsedAmount, 29900);
      },
    );
  });
}
