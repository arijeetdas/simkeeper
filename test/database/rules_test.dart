import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/file_storage/file_storage.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/backup/data/backup_service.dart';
import 'package:simkeeper/features/backup/domain/backup_codec.dart';
import 'package:simkeeper/features/connections/data/connection_repository.dart';
import 'package:simkeeper/features/devices/domain/slot_availability.dart';
import 'package:simkeeper/features/owners/domain/relationship_rules.dart';
import 'package:simkeeper/features/providers/data/provider_repository.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/features/recharge/domain/expiry_calculator.dart';
import 'package:simkeeper/shared/models/enums.dart';

import '../helpers/fixtures.dart';

void main() {
  group('relationship rules', () {
    test('custom names that mean a single-entry relationship', () {
      for (final w in ['Dad', 'papa', ' Mummy ', 'MOM!', 'wife', 'Hubby']) {
        expect(RelationshipRules.reservedMeaning(w), isNotNull, reason: w);
      }
      expect(RelationshipRules.reservedMeaning('me'), Relationship.self);
      expect(RelationshipRules.reservedMeaning('Grandmother'), isNull);
      expect(RelationshipRules.reservedMeaning('Office'), isNull);
    });

    test('problems are explained', () {
      const taken = {Relationship.father: 'Ravi'};
      expect(
        RelationshipRules.problem(
          relationship: Relationship.father,
          taken: taken,
        ),
        contains('already set for Ravi'),
      );
      expect(
        RelationshipRules.problem(
          relationship: Relationship.other,
          custom: 'Dad',
          taken: taken,
        ),
        contains('already set for Ravi'),
      );
      expect(
        RelationshipRules.problem(
          relationship: Relationship.self,
          taken: const {},
        ),
        contains('Only you'),
      );
      // Restating the chosen relationship is fine.
      expect(
        RelationshipRules.problem(
          relationship: Relationship.father,
          custom: 'Papa',
          taken: const {},
        ),
        isNull,
      );
      expect(
        RelationshipRules.problem(
          relationship: Relationship.relative,
          custom: 'Grandmother',
          taken: taken,
        ),
        isNull,
      );
    });

    test(
      'the repository enforces one Self, unique parents and spouse',
      () async {
        final db = memoryDb();
        final fx = Fx(db);
        final me = await fx.owner('Me');
        final self = await fx.owners.byId(me);
        expect(self!.isPrimary, isTrue);
        expect(
          () => fx.owner('Other me', rel: Relationship.self),
          throwsA(isA<OwnerRuleException>()),
        );
        await fx.owner('Dad', rel: Relationship.father);
        expect(
          () => fx.owner('Second dad', rel: Relationship.father),
          throwsA(isA<OwnerRuleException>()),
        );
        expect(
          () => fx.owners.save(
            OwnersCompanion.insert(
              id: 'x',
              name: 'Sneaky',
              relationship: Relationship.other,
              customRelationship: const Value('Papa'),
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
            ),
          ),
          throwsA(isA<OwnerRuleException>()),
        );
        // Self can't be changed to something else, or deleted.
        expect(
          () => fx.owners.save(
            const OwnersCompanion(
              id: Value('me'),
              relationship: Value(Relationship.friend),
            ),
          ),
          throwsA(isA<OwnerRuleException>()),
        );
        expect(() => fx.owners.delete(me), throwsA(isA<OwnerRuleException>()));
        // Nobody else becomes primary.
        final mum = await fx.owner(
          'Mum',
          rel: Relationship.mother,
          primary: true,
        );
        expect((await fx.owners.byId(mum))!.isPrimary, isFalse);
        await db.close();
      },
    );
  });

  group('SIM slots', () {
    Device device(int slots, {DeviceType type = DeviceType.smartphone}) =>
        Device(
          id: 'd',
          name: 'Phone',
          manufacturer: '',
          platform: DevicePlatform.android,
          deviceType: type,
          simSlotCount: slots,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );
    PlacedSim sim(String id, SimSlot slot, [SimForm form = SimForm.nano]) =>
        PlacedSim(
          connectionId: id,
          deviceId: 'd',
          slot: slot,
          form: form,
          label: id,
        );

    test('Dual SIM standby: physical SIMs and eSIMs share the slots', () {
      final s = DeviceSlots(device(2), [sim('a', SimSlot.sim1)]);
      expect(s.freeSlots, [SimSlot.sim2]);
      expect(s.summary(), '1 of 2 slots free');
      // The free slot takes either kind.
      expect(s.slotsFor(SimForm.nano), [SimSlot.sim2]);
      expect(s.slotsFor(SimForm.esim), [SimSlot.sim2]);

      // One physical + one eSIM fills a dual-SIM phone.
      final full = DeviceSlots(device(2), [
        sim('a', SimSlot.sim1),
        sim('e', SimSlot.sim2, SimForm.esim),
      ]);
      expect(full.isFull, isTrue);
      expect(full.accepts(SimForm.nano), isFalse);
      expect(full.accepts(SimForm.esim), isFalse);
      expect(full.explain(SimForm.esim), contains('Both SIM slots'));
      expect(full.summary(), 'All slots in use');
      // The SIM being edited doesn't block its own slot.
      expect(DeviceSlots(device(2), full.taken.values, except: 'e').freeSlots, [
        SimSlot.sim2,
      ]);
      // Two eSIMs also fill it.
      expect(
        DeviceSlots(device(2), [
          sim('x', SimSlot.sim1, SimForm.esim),
          sim('y', SimSlot.sim2, SimForm.esim),
        ]).isFull,
        isTrue,
      );
      // A three-SIM device has room for a third.
      expect(DeviceSlots(device(3), full.taken.values).freeSlots, [
        SimSlot.sim3,
      ]);
      // A SIM with no slot number still uses one up.
      final unnumbered = DeviceSlots(device(1), [
        sim('u', SimSlot.esim, SimForm.esim),
      ]);
      expect(unnumbered.freeSlots, isEmpty);
      // Labels.
      expect(simSlotLabel(SimSlot.sim2, SimForm.esim), 'eSIM 2');
      expect(simSlotLabel(SimSlot.sim2, SimForm.nano), 'Physical SIM 2');
      expect(
        DeviceSlots(
          device(1, type: DeviceType.dongle),
          const [],
        ).accepts(SimForm.esim),
        isFalse,
      );
    });

    test('the repository refuses taken slots and full devices', () async {
      final db = memoryDb();
      final fx = Fx(db);
      final phone = await fx.device('Pixel', slots: 2);
      await fx.sim('+919000000101', deviceId: phone);
      await expectLater(
        () => fx.sim('+919000000102', deviceId: phone),
        throwsA(isA<SimSlotException>()),
      );
      // An eSIM takes the second slot...
      await fx.sim(
        '+919000000103',
        deviceId: phone,
        form: SimForm.esim,
        slot: SimSlot.sim2,
      );
      // ...and then the phone is full, for eSIMs too.
      await expectLater(
        () => fx.sim(
          '+919000000104',
          deviceId: phone,
          form: SimForm.esim,
          slot: SimSlot.esim,
        ),
        throwsA(isA<SimSlotException>()),
      );
      await db.close();
    });

    test('deleting a device moves SIMs into free slots only', () async {
      final db = memoryDb();
      final fx = Fx(db);
      final old = await fx.device('Old', slots: 2);
      final next = await fx.device('New', slots: 1);
      final a = await fx.sim('+919000000201', deviceId: old);
      final b = await fx.sim(
        '+919000000202',
        deviceId: old,
        slot: SimSlot.sim2,
      );
      await fx.devices.delete(old, reassignTo: next);
      final conns = {
        for (final c in await db.select(db.connections).get()) c.id: c,
      };
      final sims = {
        for (final s in await db.select(db.simDetails).get()) s.connectionId: s,
      };
      expect(conns[a]!.deviceId, next);
      expect(sims[a]!.simSlot, SimSlot.sim1);
      expect(conns[b]!.deviceId, isNull); // no room left
      expect(sims[b]!.simSlot, SimSlot.unassigned);
      await db.close();
    });
  });

  test('the operator survives an app restart (provider re-seeding)', () async {
    final dir = Directory.systemTemp.createTempSync('simkeeper_reopen');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    final id = await Fx(db).sim('+919000000501', providerId: 'in_airtel');
    await db.close();

    // Opening again re-seeds the bundled providers, as every launch does.
    db = AppDatabase(NativeDatabase(file));
    final c = await (db.select(
      db.connections,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(c.providerId, 'in_airtel');
    await db.close();
    dir.deleteSync(recursive: true);
  });

  group('important numbers', () {
    test('one per person; a new one can replace it', () async {
      final db = memoryDb();
      final fx = Fx(db);
      final me = await fx.owner('Me');
      final dad = await fx.owner('Dad', rel: Relationship.father);
      final first = await fx.sim('+919000000701', ownerId: me, important: true);
      // Someone else can have their own.
      await fx.sim('+919000000702', ownerId: dad, important: true);
      // A second one for the same person is refused...
      await expectLater(
        () => fx.sim('+919000000703', ownerId: me, important: true),
        throwsA(
          isA<ImportantNumberException>().having(
            (e) => e.existingConnectionId,
            'existing',
            first,
          ),
        ),
      );
      // ...unless it replaces the old one.
      final second = await fx.sim(
        '+919000000704',
        ownerId: me,
        important: true,
        replaceImportant: true,
      );
      Future<bool> important(String id) async => (await (db.select(
        db.connections,
      )..where((t) => t.id.equals(id))).getSingle()).isImportant;
      expect(await important(first), isFalse);
      expect(await important(second), isTrue);

      // Moving an important number to someone who has one drops the flag.
      await fx.connections.transferOwner(second, dad);
      expect(await important(second), isFalse);
      await db.close();
    });
  });

  group('auto-renew', () {
    test('expired auto-renewing plans continue up to today', () async {
      final db = memoryDb();
      final fx = Fx(db);
      final repo = RechargeRepository(db);
      const calc = ExpiryCalculator();
      final today = LocalDate(2026, 6, 1);
      final a = await fx.sim('+919000000601');
      final b = await fx.sim('+919000000602');
      // 70 days ago, 28 days, auto-renew: needs two more periods.
      await repo.add(
        fx
            .recharge(a, date: today.addDays(-70), days: 28)
            .copyWith(
              autoRenew: const Value(true),
              expiryMinutes: const Value(23 * 60 + 59),
              planName: const Value('₹349 plan'),
            ),
      );
      // Same but not auto-renewing: left alone.
      await repo.add(fx.recharge(b, date: today.addDays(-70), days: 28));

      expect(await repo.applyAutoRenewals(today, calc), 2);
      final rows =
          await (db.select(db.recharges)
                ..where((t) => t.connectionId.equals(a))
                ..orderBy([(t) => OrderingTerm.asc(t.rechargeDate)]))
              .get();
      expect(rows, hasLength(3));
      expect(rows[1].rechargeDate, rows[0].expiryDate!.addDays(1));
      expect(rows[2].rechargeDate, rows[1].expiryDate!.addDays(1));
      expect(rows.last.expiryDate!.isBefore(today), isFalse);
      expect(rows.last.source, RecordSource.autoRenew);
      expect(rows.last.autoRenew, isTrue);
      expect(rows.last.planName, '₹349 plan');
      expect(rows.last.expiryMinutes, 23 * 60 + 59);
      expect(rows.last.amount, rows.first.amount);
      // Nothing more to do until it runs out again.
      expect(await repo.applyAutoRenewals(today, calc), 0);
      expect(
        await (db.select(
          db.recharges,
        )..where((t) => t.connectionId.equals(b))).get(),
        hasLength(1),
      );
      await db.close();
    });
  });

  group('logos, plan types and backups', () {
    final codec = BackupCodec(kdfIterations: 10000);

    test('custom logos are kept in backups and restored', () async {
      final dir = Directory.systemTemp.createTempSync('simkeeper_logo');
      final src = memoryDb();
      final storage = FileStorage(dir);
      final path = await storage.writeBytes(
        [1, 2, 3],
        folder: FileStorage.logosFolder,
        extension: '.png',
      );
      await ProviderRepository(src).setCustomLogo('in_jio', path);
      final json = await BackupService(
        src,
        storage: storage,
        codec: codec,
      ).exportJson(settings: const {}, appVersion: '1', includeFiles: true);

      final dstDir = Directory.systemTemp.createTempSync('simkeeper_logo2');
      final dst = memoryDb();
      final report = await BackupService(
        dst,
        storage: FileStorage(dstDir),
        codec: codec,
      ).restore(codec.decode(json), mode: RestoreMode.replace);
      final jio = await (dst.select(
        dst.providers,
      )..where((t) => t.id.equals('in_jio'))).getSingle();
      expect(jio.customLogoPath, path);
      expect(report.filesRestored, 1);
      expect(await FileStorage(dstDir).readBytes(path), [1, 2, 3]);
      await src.close();
      await dst.close();
      dir.deleteSync(recursive: true);
      dstDir.deleteSync(recursive: true);
    });

    test('plan type round-trips; schema-1 backups default to combo', () async {
      final src = memoryDb();
      final fx = Fx(src);
      final id = await fx.sim('+919000000301', usage: SimUsage.voiceOnly);
      await RechargeRepository(src).add(
        fx
            .recharge(id, date: LocalDate(2026, 5, 1))
            .copyWith(planType: const Value(RechargePlanType.voiceOnly)),
      );
      final json = await BackupService(
        src,
        codec: codec,
      ).exportJson(settings: const {}, appVersion: '1');
      final map = jsonDecode(json) as Map<String, dynamic>;

      final dst = memoryDb();
      await BackupService(
        dst,
        codec: codec,
      ).restore(codec.decode(json), mode: RestoreMode.replace);
      expect(
        (await dst.select(dst.recharges).getSingle()).planType,
        RechargePlanType.voiceOnly,
      );

      // An older backup has no planType column.
      map['schemaVersion'] = 1;
      for (final r in (map['data'] as Map)['recharges'] as List) {
        (r as Map).remove('planType');
      }
      final old = memoryDb();
      await BackupService(
        old,
        codec: codec,
      ).restore(codec.decode(jsonEncode(map)), mode: RestoreMode.replace);
      expect(
        (await old.select(old.recharges).getSingle()).planType,
        RechargePlanType.combo,
      );
      await src.close();
      await dst.close();
      await old.close();
    });

    test('merging a backup maps its Self onto yours', () async {
      final src = memoryDb();
      final sfx = Fx(src);
      final theirMe = await sfx.owner('Me');
      await sfx.sim('+919000000401', ownerId: theirMe);
      final json = await BackupService(
        src,
        codec: codec,
      ).exportJson(settings: const {}, appVersion: '1');

      final dst = memoryDb();
      final dfx = Fx(dst);
      final mine = await dfx.owners.save(
        OwnersCompanion.insert(
          id: 'local-me',
          name: 'Asha',
          relationship: Relationship.self,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      );
      await BackupService(dst, codec: codec).restore(codec.decode(json));
      final owners = await dst.select(dst.owners).get();
      expect(
        owners.where((o) => o.relationship == Relationship.self),
        hasLength(1),
      );
      final conn = await dst.select(dst.connections).getSingle();
      expect(conn.ownerId, mine);
      await src.close();
      await dst.close();
    });
  });
}
