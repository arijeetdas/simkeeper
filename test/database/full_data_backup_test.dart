import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/file_storage/file_storage.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/attachments/data/attachment_repository.dart';
import 'package:simkeeper/features/backup/data/backup_service.dart';
import 'package:simkeeper/features/backup/domain/backup_codec.dart';
import 'package:simkeeper/features/connections/data/connection_repository.dart';
import 'package:simkeeper/features/devices/data/device_repository.dart';
import 'package:simkeeper/features/owners/data/owner_repository.dart';
import 'package:simkeeper/features/payments/data/billing_repository.dart';
import 'package:simkeeper/features/plans/data/plan_preset_repository.dart';
import 'package:simkeeper/features/providers/data/provider_repository.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/features/reminders/data/reminder_repository.dart';
import 'package:simkeeper/shared/models/enums.dart';

/// Fills every table the app uses, including media files: owner photos,
/// custom operator logos (on a bundled and a custom operator) and
/// attachments on a connection, a recharge, a bill and a payment.
Future<void> seedEverything(AppDatabase db, FileStorage storage) async {
  final now = DateTime(2026, 11, 1, 10, 30);
  final today = LocalDate(2026, 12, 1);
  final owners = OwnerRepository(db);
  final devices = DeviceRepository(db);
  final providers = ProviderRepository(db);
  final conns = ConnectionRepository(db);
  final recharges = RechargeRepository(db);
  final billing = BillingRepository(db);
  final reminders = ReminderRepository(db);
  final attachments = AttachmentRepository(db, storage);
  final presets = PlanPresetRepository(db);

  // ---- media
  final mePhoto = await storage.writeBytes(
    List<int>.generate(2048, (i) => i % 251),
    folder: FileStorage.photosFolder,
    extension: '.png',
  );
  final dadPhoto = await storage.writeBytes(
    List<int>.generate(1500, (i) => (i * 7) % 256),
    folder: FileStorage.photosFolder,
    extension: '.png',
  );
  final jioLogo = await storage.writeBytes(
    List<int>.generate(900, (i) => (i * 3) % 256),
    folder: FileStorage.logosFolder,
    extension: '.png',
  );
  final ispLogo = await storage.writeBytes(
    List<int>.generate(700, (i) => (i * 11) % 256),
    folder: FileStorage.logosFolder,
    extension: '.jpg',
  );

  // ---- people
  final me = await owners.save(
    OwnersCompanion.insert(
      id: 'me',
      name: 'Asha Rao',
      relationship: Relationship.self,
      photoPath: Value(mePhoto),
      contactNumber: const Value('9876543210'),
      countryIso: const Value('IN'),
      colorValue: const Value(0xFF3D5AFE),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final dad = await owners.save(
    OwnersCompanion.insert(
      id: 'dad',
      name: 'Ravi Rao',
      relationship: Relationship.father,
      customRelationship: const Value('Papa'),
      photoPath: Value(dadPhoto),
      notes: const Value('Prefers Airtel'),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final friend = await owners.save(
    OwnersCompanion.insert(
      id: 'friend',
      name: 'Kiran',
      relationship: Relationship.friend,
      createdAt: now,
      updatedAt: now,
    ),
  );

  // ---- devices
  final phone = await devices.save(
    DevicesCompanion.insert(
      id: 'phone',
      name: 'My Pixel',
      manufacturer: const Value('Google'),
      model: const Value('Pixel 9'),
      platform: DevicePlatform.android,
      deviceType: DeviceType.smartphone,
      simSlotCount: const Value(2),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final router = await devices.save(
    DevicesCompanion.insert(
      id: 'router',
      name: 'Home router',
      platform: DevicePlatform.other,
      deviceType: DeviceType.router,
      simSlotCount: const Value(0),
      createdAt: now,
      updatedAt: now,
    ),
  );

  // ---- providers: custom one with a logo, a logo on a bundled one, one hidden
  final isp = await providers.addCustom(
    name: 'City Fibre',
    countryIso: 'IN',
    kinds: {ConnectionKind.broadband},
    brandColor: 0xFF00897B,
  );
  await providers.setCustomLogo(isp, ispLogo);
  await providers.setCustomLogo('in_jio', jioLogo);
  await providers.setArchived('us_att', true);

  // ---- connections
  Future<String> sim(
    String e164,
    String owner, {
    String? payer,
    String? device,
    SimSlot slot = SimSlot.unassigned,
    SimForm form = SimForm.nano,
    SimUsage usage = SimUsage.voiceData,
    String provider = 'in_jio',
    bool important = false,
    ConnectionKind kind = ConnectionKind.mobileSim,
  }) => conns.create(
    ConnectionInput(
      connection: ConnectionsCompanion.insert(
        id: '',
        kind: kind,
        serviceModel: ServiceModel.prepaid,
        countryIso: 'IN',
        ownerId: Value(owner),
        payerId: Value(payer),
        deviceId: Value(device),
        providerId: Value(provider),
        isImportant: Value(important),
        isFavourite: Value(important),
        label: Value('Label $e164'),
        notes: const Value('Some notes'),
        category: const Value(ConnectionCategory.banking),
        colorValue: const Value(0xFF6A1B9A),
        createdAt: now,
        updatedAt: now,
      ),
      sim: SimDetailsCompanion.insert(
        connectionId: '',
        phoneNumber: e164,
        callingCode: '91',
        simSlot: Value(slot),
        simForm: Value(form),
        usage: Value(usage),
        iccidSuffix: const Value('1234'),
        registrationDate: Value(LocalDate(2020, 5, 17)),
      ),
    ),
  );

  final mainSim = await sim(
    '+919876543210',
    me,
    device: phone,
    slot: SimSlot.sim1,
    important: true,
  );
  final esim = await sim(
    '+919123456789',
    dad,
    payer: me,
    device: phone,
    slot: SimSlot.sim2,
    form: SimForm.esim,
    provider: 'in_airtel',
  );
  final voiceOnly = await sim(
    '+919988776655',
    dad,
    usage: SimUsage.voiceOnly,
    provider: 'in_vi',
  );
  final dataSim = await sim(
    '+919811122233',
    friend,
    usage: SimUsage.dataOnly,
    kind: ConnectionKind.dataConnection,
  );
  final fibre = await conns.create(
    ConnectionInput(
      connection: ConnectionsCompanion.insert(
        id: '',
        kind: ConnectionKind.broadband,
        serviceModel: ServiceModel.billing,
        countryIso: 'IN',
        label: const Value('Home fibre'),
        ownerId: Value(me),
        payerId: Value(dad),
        deviceId: Value(router),
        providerId: Value(isp),
        createdAt: now,
        updatedAt: now,
      ),
      line: LineDetailsCompanion.insert(
        connectionId: '',
        technology: const Value(LineTechnology.fiber),
        accountNumber: const Value('ACC-778899'),
        serviceAddress: const Value('12 MG Road'),
        planName: const Value('Fibre 300'),
        downloadSpeed: const Value('300 Mbps'),
        uploadSpeed: const Value('300 Mbps'),
        unlimitedData: const Value(false),
        dataAllowance: const Value('3.3 TB'),
        installationDate: Value(LocalDate(2024, 1, 10)),
      ),
      billing: BillingPlansCompanion.insert(
        connectionId: '',
        amount: 99900,
        cycle: BillingCycle.monthly,
        nextDueDate: LocalDate(2026, 12, 10),
        renewalDate: Value(LocalDate(2027, 6, 30)),
        autoPay: const Value(true),
      ),
    ),
  );
  await conns.archive(dataSim);

  // ---- recharges of every kind
  Future<String> recharge(
    String conn,
    LocalDate date,
    ValidityKind kind, {
    int? value,
    LocalDate? expiry,
    int amount = 29900,
    bool autoRenew = false,
    int? minutes,
    RechargePlanType type = RechargePlanType.combo,
    RecordSource source = RecordSource.manual,
    String? payer,
  }) => recharges.add(
    RechargesCompanion.insert(
      id: '',
      connectionId: conn,
      amount: amount,
      currency: const Value('INR'),
      rechargeDate: date,
      validityKind: kind,
      validityValue: Value(value),
      expiryDate: Value(expiry),
      planType: Value(type),
      planName: Value('Plan ${amount ~/ 100}'),
      dataAllowance: const Value('2 GB/day'),
      callingBenefits: const Value('Unlimited'),
      smsBenefits: const Value('100/day'),
      transactionRef: Value('TX$amount${date.day}'),
      autoRenew: Value(autoRenew),
      expiryMinutes: Value(minutes),
      source: Value(source),
      payerId: Value(payer),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final r1 = await recharge(
    mainSim,
    LocalDate(2026, 11, 20),
    ValidityKind.days,
    value: 28,
    expiry: LocalDate(2026, 12, 17),
    autoRenew: true,
    minutes: 23 * 60 + 59,
  );
  await recharge(
    esim,
    LocalDate(2026, 11, 5),
    ValidityKind.months,
    value: 1,
    expiry: LocalDate(2026, 12, 4),
    amount: 84800,
    payer: me,
  );
  await recharge(
    voiceOnly,
    LocalDate(2026, 10, 1),
    ValidityKind.manualDate,
    expiry: LocalDate(2027, 1, 1),
    amount: 19900,
    type: RechargePlanType.voiceOnly,
    source: RecordSource.sms,
  );
  await recharge(
    dataSim,
    LocalDate(2026, 9, 1),
    ValidityKind.unlimited,
    amount: 9900,
    type: RechargePlanType.dataOnly,
  );

  // ---- bills and payments: paid, partly paid, waived, refunded, unlinked
  final paidBill = await billing.addBill(
    BillsCompanion.insert(
      id: '',
      connectionId: fibre,
      amount: 99900,
      dueDate: LocalDate(2026, 10, 10),
      periodStart: Value(LocalDate(2026, 9, 1)),
      periodEnd: Value(LocalDate(2026, 9, 30)),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final payment = await billing.payBillInFull(
    paidBill,
    outstanding: 99900,
    on: LocalDate(2026, 10, 8),
    method: 'UPI',
  );
  final partBill = await billing.addBill(
    BillsCompanion.insert(
      id: '',
      connectionId: fibre,
      amount: 99900,
      dueDate: LocalDate(2026, 11, 10),
      createdAt: now,
      updatedAt: now,
    ),
  );
  await billing.addPayment(
    PaymentsCompanion.insert(
      id: '',
      connectionId: fibre,
      billId: Value(partBill),
      amount: 50000,
      paymentDate: LocalDate(2026, 11, 9),
      payerId: Value(dad),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final waived = await billing.addBill(
    BillsCompanion.insert(
      id: '',
      connectionId: fibre,
      amount: 10000,
      dueDate: LocalDate(2026, 8, 10),
      isWaived: const Value(true),
      createdAt: now,
      updatedAt: now,
    ),
  );
  await billing.addPayment(
    PaymentsCompanion.insert(
      id: '',
      connectionId: fibre,
      kind: const Value(PaymentKind.refund),
      amount: 5000,
      paymentDate: LocalDate(2026, 11, 15),
      createdAt: now,
      updatedAt: now,
    ),
  );
  await billing.addPayment(
    PaymentsCompanion.insert(
      id: '',
      connectionId: fibre,
      amount: 150000,
      paymentDate: LocalDate(2026, 1, 5),
      method: const Value('Card'),
      notes: const Value('Installation'),
      createdAt: now,
      updatedAt: now,
    ),
  );

  // ---- reminders: custom offsets and custom reminders
  await reminders.replaceFor(mainSim, const [
    ReminderSetting(daysBefore: 5, minutes: 8 * 60),
    ReminderSetting(daysBefore: 1, minutes: 20 * 60),
    ReminderSetting(daysBefore: 0, minutes: 9 * 60, enabled: false),
  ]);
  await reminders.saveCustom(
    CustomRemindersCompanion.insert(
      id: '',
      title: 'Port Dad to Jio',
      connectionId: Value(esim),
      date: today.addDays(10),
      createdAt: now,
    ),
  );
  await reminders.saveCustom(
    CustomRemindersCompanion.insert(
      id: '',
      title: 'Renew TV subscription',
      date: today.addDays(30),
      repeat: const Value(CustomReminderRepeat.monthly),
      createdAt: now,
    ),
  );

  // ---- attachments on a connection, a recharge, a bill and a payment
  await attachments.add(
    connectionId: mainSim,
    targetType: AttachmentTarget.connection,
    targetId: mainSim,
    bytes: List<int>.generate(4096, (i) => (i * 5) % 256),
    fileName: 'sim-card.jpg',
  );
  await attachments.add(
    connectionId: mainSim,
    targetType: AttachmentTarget.recharge,
    targetId: r1,
    bytes: utf8.encode('%PDF-1.4 receipt'),
    fileName: 'receipt.pdf',
    displayName: 'November receipt',
  );
  await attachments.add(
    connectionId: fibre,
    targetType: AttachmentTarget.bill,
    targetId: paidBill,
    bytes: utf8.encode('%PDF-1.4 invoice'),
    fileName: 'invoice.pdf',
  );
  await attachments.add(
    connectionId: fibre,
    targetType: AttachmentTarget.payment,
    targetId: payment,
    bytes: utf8.encode('upi screenshot'),
    fileName: 'upi.png',
  );
  expect(waived, isNotEmpty);

  // ---- plan presets
  await presets.save(
    PlanPresetsCompanion.insert(
      id: '',
      name: 'Jio 349',
      serviceModel: ServiceModel.prepaid,
      basePrice: 34900,
      providerId: const Value('in_jio'),
      validityValue: const Value(28),
      dataAllowance: const Value('2 GB/day'),
      createdAt: now,
      updatedAt: now,
    ),
  );
  await presets.save(
    PlanPresetsCompanion.insert(
      id: '',
      name: 'Fibre postpaid',
      serviceModel: ServiceModel.billing,
      basePrice: 84700,
      addGst: const Value(true),
      providerId: Value(isp),
      billingCycle: const Value(BillingCycle.monthly),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

/// Every backed-up table as rows (sorted by id), for comparing databases.
/// The "Restored from backup" event a restore adds is left out.
Future<Map<String, List<Map<String, dynamic>>>> snapshot(AppDatabase db) async {
  final tables = await BackupService(db).exportTables();
  return {
    for (final e in tables.entries)
      e.key:
          [
            for (final row in e.value)
              if (!(e.key == 'timelineEvents' &&
                  row['type'] == TimelineEventType.backupRestored.name))
                row,
          ]..sort(
            (a, b) => '${a['id'] ?? a['connectionId']}'.compareTo(
              '${b['id'] ?? b['connectionId']}',
            ),
          ),
  };
}

/// Relative paths of every media file the data refers to.
Future<Set<String>> mediaPaths(AppDatabase db) async => {
  for (final a in await db.select(db.attachments).get()) a.relativePath,
  for (final o in await db.select(db.owners).get()) ?o.photoPath,
  for (final p in await db.select(db.providers).get()) ?p.customLogoPath,
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final codec = BackupCodec(kdfIterations: 10000);
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('simkeeper_full'));
  tearDown(() {
    try {
      tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Best effort on Windows.
    }
  });

  FileStorage newStorage(String name) =>
      FileStorage(Directory('${tmp.path}/$name')..createSync());

  test('every table is filled by the seed', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await seedEverything(db, newStorage('src'));
    final snap = await snapshot(db);
    for (final table in kBackupTables) {
      expect(snap[table], isNotEmpty, reason: '$table should have rows');
    }
    expect((await mediaPaths(db)).length, 8); // 2 photos, 2 logos, 4 files
    await db.close();
  });

  test('all data survives closing and reopening the database file', () async {
    final file = File('${tmp.path}/simkeeper.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await seedEverything(db, newStorage('src'));
    final before = await snapshot(db);
    await db.close();

    // Reopening runs the launch-time steps (provider re-seeding).
    db = AppDatabase(NativeDatabase(file));
    final after = await snapshot(db);
    expect(after, before);
    final jio = await (db.select(
      db.providers,
    )..where((t) => t.id.equals('in_jio'))).getSingle();
    expect(
      jio.customLogoPath,
      isNotNull,
      reason: 'logo kept on a bundled operator',
    );
    final att = await (db.select(
      db.providers,
    )..where((t) => t.id.equals('us_att'))).getSingle();
    expect(att.isArchived, isTrue, reason: 'hidden operator stays hidden');
    final conns = await db.select(db.connections).get();
    expect(conns.where((c) => c.providerId == null), isEmpty);
    await db.close();
  });

  test(
    'an install from schema 1 upgrades to the latest without losing data',
    () async {
      final file = File('${tmp.path}/old.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      await seedEverything(db, newStorage('src'));
      final connections = (await db.select(db.connections).get()).length;
      final recharges = (await db.select(db.recharges).get()).length;
      final owners = (await db.select(db.owners).get()).length;
      // Turn it into a schema-1 database: remove everything added since.
      await db.customStatement(
        'ALTER TABLE providers DROP COLUMN custom_logo_path',
      );
      await db.customStatement('ALTER TABLE recharges DROP COLUMN plan_type');
      await db.customStatement('ALTER TABLE recharges DROP COLUMN auto_renew');
      await db.customStatement(
        'ALTER TABLE recharges DROP COLUMN expiry_minutes',
      );
      await db.customStatement('DROP TABLE plan_presets');
      // Schema 1 allowed a primary owner who wasn't Self.
      await db.customStatement(
        "UPDATE owners SET relationship = 'other', is_primary = 1 WHERE id = 'me'",
      );
      await db.customStatement('PRAGMA user_version = 1');
      await db.close();

      // Opening it runs the real upgrade steps 1 → 2 → 3 → 4.
      db = AppDatabase(NativeDatabase(file));
      expect((await db.select(db.connections).get()).length, connections);
      expect((await db.select(db.recharges).get()).length, recharges);
      expect((await db.select(db.owners).get()).length, owners);
      final rs = await db.select(db.recharges).get();
      expect(rs.every((r) => r.planType == RechargePlanType.combo), isTrue);
      expect(rs.every((r) => !r.autoRenew && r.expiryMinutes == null), isTrue);
      expect(await db.select(db.planPresets).get(), isEmpty);
      final me = await (db.select(
        db.owners,
      )..where((t) => t.id.equals('me'))).getSingle();
      expect(
        me.relationship,
        Relationship.self,
        reason: 'primary owner → Self',
      );
      // The upgraded database works normally.
      await PlanPresetRepository(db).save(
        PlanPresetsCompanion.insert(
          id: '',
          name: 'After upgrade',
          serviceModel: ServiceModel.prepaid,
          basePrice: 100,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      );
      expect(await db.select(db.planPresets).get(), hasLength(1));
      await db.close();
    },
  );

  group('backup and restore to a new phone', () {
    late AppDatabase src;
    late FileStorage srcFiles;

    setUp(() async {
      src = AppDatabase(NativeDatabase.memory());
      srcFiles = newStorage('src');
      await seedEverything(src, srcFiles);
    });
    tearDown(() => src.close());

    Future<void> expectSameMedia(
      FileStorage dstFiles,
      AppDatabase dst, {
      required bool present,
    }) async {
      final paths = await mediaPaths(dst);
      expect(paths, await mediaPaths(src));
      for (final path in paths) {
        final restored = await dstFiles.readBytes(path);
        if (present) {
          expect(restored, await srcFiles.readBytes(path), reason: path);
        } else {
          expect(restored, isNull, reason: '$path should not be restored');
        }
      }
    }

    test('with media: every record and file comes back identical', () async {
      final json = await BackupService(src, storage: srcFiles, codec: codec)
          .exportJson(
            settings: const {'themeMode': 'dark'},
            appVersion: '1.0.0+1',
            includeFiles: true,
          );
      final dst = AppDatabase(NativeDatabase.memory());
      final dstFiles = newStorage('dst');
      final doc = codec.decode(json);
      expect(doc.settings['themeMode'], 'dark');
      final report = await BackupService(
        dst,
        storage: dstFiles,
        codec: codec,
      ).restore(doc, mode: RestoreMode.replace);

      expect(report.warnings, isEmpty);
      expect(report.filesRestored, 8);
      expect(await snapshot(dst), await snapshot(src));
      await expectSameMedia(dstFiles, dst, present: true);
      await dst.close();
    });

    test(
      'without media: every record comes back, files are left out',
      () async {
        final json = await BackupService(
          src,
          storage: srcFiles,
          codec: codec,
        ).exportJson(settings: const {}, appVersion: '1.0.0+1');
        expect(codec.decode(json).files, isEmpty);
        final dst = AppDatabase(NativeDatabase.memory());
        final dstFiles = newStorage('dst');
        final report = await BackupService(
          dst,
          storage: dstFiles,
          codec: codec,
        ).restore(codec.decode(json), mode: RestoreMode.replace);

        expect(report.filesRestored, 0);
        expect(await snapshot(dst), await snapshot(src));
        await expectSameMedia(dstFiles, dst, present: false);
        // Missing files are reported as missing, not as errors.
        final att = AttachmentRepository(dst, dstFiles);
        for (final a in await att.all()) {
          expect(await att.fileExists(a), isFalse);
        }

        // Restoring a backup *with* media later fills in the files.
        final withMedia =
            await BackupService(
              src,
              storage: srcFiles,
              codec: codec,
            ).exportJson(
              settings: const {},
              appVersion: '1.0.0+1',
              includeFiles: true,
            );
        final second = await BackupService(
          dst,
          storage: dstFiles,
          codec: codec,
        ).restore(codec.decode(withMedia));
        expect(second.totalInserted, 0);
        expect(second.filesRestored, 8);
        await expectSameMedia(dstFiles, dst, present: true);
        await dst.close();
      },
    );

    test('password-protected with media', () async {
      final json = await BackupService(src, storage: srcFiles, codec: codec)
          .exportJson(
            settings: const {},
            appVersion: '1.0.0+1',
            includeFiles: true,
          );
      final locked = await codec.encrypt(json, 'correct horse');
      expect(codec.isEncrypted(locked), isTrue);
      await expectLater(
        codec.decrypt(locked, 'wrong password'),
        throwsA(isA<BackupPasswordException>()),
      );
      final opened = await codec.decrypt(locked, 'correct horse');
      final dst = AppDatabase(NativeDatabase.memory());
      final dstFiles = newStorage('dst');
      await BackupService(
        dst,
        storage: dstFiles,
        codec: codec,
      ).restore(codec.decode(opened), mode: RestoreMode.replace);
      expect(await snapshot(dst), await snapshot(src));
      await expectSameMedia(dstFiles, dst, present: true);
      await dst.close();
    });

    test('restoring the same backup twice adds nothing', () async {
      final json = await BackupService(src, storage: srcFiles, codec: codec)
          .exportJson(
            settings: const {},
            appVersion: '1.0.0+1',
            includeFiles: true,
          );
      final dst = AppDatabase(NativeDatabase.memory());
      final dstFiles = newStorage('dst');
      final service = BackupService(dst, storage: dstFiles, codec: codec);
      await service.restore(codec.decode(json));
      final once = await snapshot(dst);
      final again = await service.restore(codec.decode(json));
      expect(again.totalInserted, 0);
      expect(again.filesRestored, 0);
      expect(await snapshot(dst), once);
      expect(once, await snapshot(src));
      await dst.close();
    });
  });
}
