import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/file_storage/file_storage.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/attachments/data/attachment_repository.dart';
import 'package:simkeeper/features/backup/data/backup_service.dart';
import 'package:simkeeper/features/backup/domain/backup_codec.dart';
import 'package:simkeeper/features/payments/data/billing_repository.dart';
import 'package:simkeeper/features/providers/data/provider_repository.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/features/settings/data/app_settings.dart';
import 'package:simkeeper/shared/models/enums.dart';

import '../helpers/fixtures.dart';

/// Populates a database with one of everything.
Future<Map<String, String>> seed(Fx fx) async {
  final db = fx.db;
  final me = await fx.owner('Me', primary: true);
  final dad = await fx.owner('Father', rel: Relationship.father);
  final phone = await fx.device('Pixel', platform: DevicePlatform.android);
  final router = await fx.device(
    'Home Router',
    type: DeviceType.router,
    platform: DevicePlatform.other,
  );
  final custom = await ProviderRepository(db).addCustom(
    name: 'City Fibre',
    countryIso: 'IN',
    kinds: {ConnectionKind.broadband},
  );
  await ProviderRepository(db).setArchived('in_mtnl', true);
  final sim = await fx.sim(
    '+919876543210',
    ownerId: dad,
    deviceId: phone,
    payerId: me,
  );
  final bb = await fx.broadband(ownerId: me, providerId: custom);
  await (db.update(db.connections)..where((t) => t.id.equals(bb))).write(
    ConnectionsCompanion(deviceId: Value(router)),
  );
  await RechargeRepository(db)
      .add(fx.recharge(sim, date: LocalDate(2026, 5, 1), ref: 'T1'));
  final billing = BillingRepository(db);
  await billing.addBill(
    BillsCompanion.insert(
      id: 'bill1',
      connectionId: bb,
      amount: 99900,
      dueDate: LocalDate(2026, 6, 10),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ),
  );
  await billing.payBillInFull(
    'bill1',
    outstanding: 50000,
    on: LocalDate(2026, 6, 1),
  );
  await db
      .into(db.customReminders)
      .insert(
        CustomRemindersCompanion.insert(
          id: 'cr1',
          title: 'Renew AirFiber',
          date: LocalDate(2026, 12, 1),
          createdAt: DateTime(2026),
        ),
      );
  return {'sim': sim, 'bb': bb, 'me': me, 'dad': dad};
}

Future<Map<String, int>> counts(AppDatabase db) async => {
  'owners': (await db.select(db.owners).get()).length,
  'devices': (await db.select(db.devices).get()).length,
  'connections': (await db.select(db.connections).get()).length,
  'simDetails': (await db.select(db.simDetails).get()).length,
  'lineDetails': (await db.select(db.lineDetails).get()).length,
  'billingPlans': (await db.select(db.billingPlans).get()).length,
  'recharges': (await db.select(db.recharges).get()).length,
  'bills': (await db.select(db.bills).get()).length,
  'payments': (await db.select(db.payments).get()).length,
  'reminders': (await db.select(db.reminders).get()).length,
  'customReminders': (await db.select(db.customReminders).get()).length,
  'customProviders': (await (db.select(
    db.providers,
  )..where((t) => t.isCustom.equals(true))).get()).length,
};

void main() {
  group('backup files', () {
    test('are named .simk', () {
      final when = DateTime(2026, 12, 1, 14, 30);
      expect(backupFileName(when), 'simkeeper-backup-20261201-1430.simk');
      expect(
        backupFileName(when, protected: true),
        'simkeeper-backup-20261201-1430-protected.simk',
      );
    });

    test('only .simk files are accepted for restore', () {
      expect(isBackupFileName('simkeeper-backup-20261201-1430.simk'), isTrue);
      expect(isBackupFileName('My Backup.SIMK'), isTrue);
      expect(isBackupFileName('simkeeper-backup-20261129-1000.json'), isFalse);
      expect(isBackupFileName('notes.txt'), isFalse);
      expect(isBackupFileName('backup.simk.json'), isFalse);
    });
  });

  final codec = BackupCodec(kdfIterations: 10000); // fast for tests
  const settings = AppSettings(defaultCountryIso: 'GB', expiringSoonDays: 5);

  test(
    'full export → restore into an empty device preserves everything',
    () async {
      final src = memoryDb();
      final fx = Fx(src);
      final ids = await seed(fx);
      final json = await BackupService(
        src,
        codec: codec,
      ).exportJson(settings: settings.toJson(), appVersion: '1.0.0');

      final doc = codec.decode(json);
      expect(doc.schemaVersion, BackupCodec.currentSchemaVersion);
      expect(AppSettings.fromJson(doc.settings).defaultCountryIso, 'GB');

      final dst = memoryDb();
      final report = await BackupService(
        dst,
        codec: codec,
      ).restore(doc, mode: RestoreMode.replace);
      expect(report.warnings, isEmpty);
      expect(await counts(dst), await counts(src));

      final views = await Fx(dst).views(LocalDate(2026, 6, 5));
      final sim = views.firstWhere((v) => v.id == ids['sim']);
      expect(sim.ownerName, 'Father');
      expect(sim.effectivePayer!.name, 'Me');
      expect(sim.deviceName, 'Pixel');
      expect(sim.coverage.expiry, LocalDate(2026, 5, 28));
      final bb = views.firstWhere((v) => v.id == ids['bb']);
      expect(bb.providerName, 'City Fibre');
      expect(bb.deviceName, 'Home Router');
      expect(bb.bills.single.status, BillStatus.partiallyPaid);
      final mtnl = await (dst.select(
        dst.providers,
      )..where((t) => t.id.equals('in_mtnl'))).getSingle();
      expect(mtnl.isArchived, isTrue);
      final primaries = (await dst.select(dst.owners).get()).where(
        (o) => o.isPrimary,
      );
      expect(primaries.length, 1);
      await src.close();
      await dst.close();
    },
  );

  test('merging the same backup twice adds nothing', () async {
    final db = memoryDb();
    await seed(Fx(db));
    final service = BackupService(db, codec: codec);
    final doc = codec.decode(
      await service.exportJson(settings: const {}, appVersion: '1'),
    );
    final before = await counts(db);
    final report = await service.restore(doc);
    expect(report.totalInserted, 0);
    expect(report.totalSkipped, greaterThan(0));
    expect(await counts(db), before);
    await db.close();
  });

  test('merge maps a duplicate phone number onto the existing SIM', () async {
    final src = memoryDb();
    final srcFx = Fx(src);
    final srcSim = await srcFx.sim('+919876543210');
    final rr = RechargeRepository(src);
    await rr.add(srcFx.recharge(srcSim, date: LocalDate(2026, 4, 1)));
    await rr.add(srcFx.recharge(srcSim, date: LocalDate(2026, 5, 1)));
    final doc = codec.decode(
      await BackupService(
        src,
        codec: codec,
      ).exportJson(settings: const {}, appVersion: '1'),
    );

    final dst = memoryDb();
    final dstFx = Fx(dst);
    final localSim = await dstFx.sim('+919876543210');
    await RechargeRepository(dst)
        .add(dstFx.recharge(localSim, date: LocalDate(2026, 5, 1)));

    final report = await BackupService(dst, codec: codec).restore(doc);
    expect(report.warnings.join(), contains('merged'));
    final views = await dstFx.views(LocalDate(2026, 5, 10));
    expect(views.length, 1);
    expect(views.single.id, localSim);
    // April recharge added; the May one was a duplicate.
    expect(views.single.recharges.map((r) => r.rechargeDate), [
      LocalDate(2026, 5, 1),
      LocalDate(2026, 4, 1),
    ]);
    await src.close();
    await dst.close();
  });

  test('replace wipes local data first', () async {
    final src = memoryDb();
    await Fx(src).sim('+919000000001');
    final doc = codec.decode(
      await BackupService(
        src,
        codec: codec,
      ).exportJson(settings: const {}, appVersion: '1'),
    );
    final dst = memoryDb();
    await Fx(dst).sim('+919000000002');
    await BackupService(
      dst,
      codec: codec,
    ).restore(doc, mode: RestoreMode.replace);
    final sims = await dst.select(dst.simDetails).get();
    expect(sims.single.phoneNumber, '+919000000001');
    await src.close();
    await dst.close();
  });

  group('encryption', () {
    test('round trip with the right password', () async {
      final plain = codec.encode(
        tables: const {},
        settings: const {},
        appVersion: '1',
      );
      final enc = await codec.encrypt(plain, 'correct horse');
      expect(codec.isEncrypted(enc), isTrue);
      expect(enc, isNot(contains('simkeeper.backup"')));
      expect(await codec.decrypt(enc, 'correct horse'), plain);
    });

    test('wrong password and tampering are detected', () async {
      final plain = codec.encode(
        tables: const {},
        settings: const {},
        appVersion: '1',
      );
      final enc = await codec.encrypt(plain, 'correct horse');
      expect(
        () => codec.decrypt(enc, 'wrong pass'),
        throwsA(isA<BackupPasswordException>()),
      );
      final json = jsonDecode(enc) as Map<String, dynamic>;
      final payload = base64Decode(json['payload'] as String);
      payload[0] ^= 0xff;
      json['payload'] = base64Encode(payload);
      expect(
        () => codec.decrypt(jsonEncode(json), 'correct horse'),
        throwsA(isA<BackupPasswordException>()),
      );
    });

    test('short passwords are refused', () {
      expect(() => codec.encrypt('{}', '123'), throwsArgumentError);
    });
  });

  group('validation', () {
    test('rejects non-backups, newer schemas and malformed rows', () {
      expect(
        () => codec.decode('not json'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => codec.decode('{"format":"other"}'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => codec.decode(
          '{"format":"simkeeper.backup","schemaVersion":99,"data":{}}',
        ),
        throwsA(predicate((e) => e.toString().contains('newer version'))),
      );
      expect(
        () => codec.decode(
          '{"format":"simkeeper.backup","schemaVersion":1,"data":{"owners":"x"}}',
        ),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => codec.decode(
          '{"format":"simkeeper.backup","schemaVersion":1,"data":{},'
          '"files":{"../../etc/passwd":"AA=="}}',
        ),
        throwsA(predicate((e) => e.toString().contains('unsafe'))),
      );
    });

    test('a row that fails to parse aborts the whole restore', () async {
      final db = memoryDb();
      await Fx(db).sim('+919000000009');
      final doc = codec.decode(
        jsonEncode({
          'format': 'simkeeper.backup',
          'schemaVersion': 1,
          'data': {
            'owners': [
              {'id': 'x', 'name': 'Bad'}, // missing required fields
            ],
          },
        }),
      );
      expect(
        () => BackupService(
          db,
          codec: codec,
        ).restore(doc, mode: RestoreMode.replace),
        throwsA(isA<BackupFormatException>()),
      );
      // Nothing was wiped because parsing happens before the transaction.
      expect((await db.select(db.simDetails).get()).length, 1);
      await db.close();
    });

    test('dangling references are repaired with a warning', () async {
      final src = memoryDb();
      final fx = Fx(src);
      final owner = await fx.owner('Ghost');
      await fx.sim('+919000000008', ownerId: owner);
      final json = await BackupService(
        src,
        codec: codec,
      ).exportJson(settings: const {}, appVersion: '1');
      final map = jsonDecode(json) as Map<String, dynamic>;
      (map['data'] as Map<String, dynamic>)['owners'] = <Object>[];
      final dst = memoryDb();
      final report = await BackupService(
        dst,
        codec: codec,
      ).restore(codec.decode(jsonEncode(map)), mode: RestoreMode.replace);
      expect(report.warnings.single, contains('missing owner'));
      final c = await dst.select(dst.connections).getSingle();
      expect(c.ownerId, isNull);
      await src.close();
      await dst.close();
    });
  });

  test('attachments are restored with their files when included', () async {
    final tmp = await Directory.systemTemp.createTemp('simkeeper_test');
    final srcStore = FileStorage(Directory('${tmp.path}/src')..createSync());
    final dstStore = FileStorage(Directory('${tmp.path}/dst')..createSync());
    final src = memoryDb();
    final fx = Fx(src);
    final sim = await fx.sim('+919000000007');
    final invoice = File('${tmp.path}/invoice.pdf')
      ..writeAsBytesSync([1, 2, 3, 4]);
    final attachments = AttachmentRepository(src, srcStore);
    final attId = await attachments.add(
      connectionId: sim,
      targetType: AttachmentTarget.connection,
      targetId: sim,
      sourcePath: invoice.path,
    );
    await attachments.rename(attId, 'May invoice');

    final withFiles = await BackupService(
      src,
      storage: srcStore,
      codec: codec,
    ).exportJson(settings: const {}, appVersion: '1', includeFiles: true);
    final withoutFiles = await BackupService(
      src,
      storage: srcStore,
      codec: codec,
    ).exportJson(settings: const {}, appVersion: '1');
    expect(codec.decode(withoutFiles).files, isEmpty);

    final dst = memoryDb();
    final report = await BackupService(
      dst,
      storage: dstStore,
      codec: codec,
    ).restore(codec.decode(withFiles), mode: RestoreMode.replace);
    expect(report.filesRestored, 1);
    final a = await dst.select(dst.attachments).getSingle();
    expect(a.displayName, 'May invoice');
    expect(a.mimeType, 'application/pdf');
    expect(await dstStore.resolve(a.relativePath).readAsBytes(), [1, 2, 3, 4]);

    // Deleting removes the file too; a missing file is handled quietly.
    final dstRepo = AttachmentRepository(dst, dstStore);
    await dstStore.delete(a.relativePath);
    expect(await dstRepo.fileExists(a), isFalse);
    await dstRepo.delete(a.id);
    expect(await dst.select(dst.attachments).get(), isEmpty);
    await src.close();
    await dst.close();
    await tmp.delete(recursive: true);
  });
}
