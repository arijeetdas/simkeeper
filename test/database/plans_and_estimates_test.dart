import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/file_storage/file_storage.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/core/widgets/visuals.dart';
import 'package:simkeeper/features/backup/data/backup_service.dart';
import 'package:simkeeper/features/backup/domain/backup_codec.dart';
import 'package:simkeeper/features/plans/data/plan_preset_repository.dart';
import 'package:simkeeper/features/plans/domain/plan_pricing.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/shared/models/enums.dart';
import 'package:simkeeper/shared/providers/providers.dart';

import '../helpers/fixtures.dart';

void main() {
  group('plan pricing', () {
    test('GST is added on top only when asked', () {
      expect(PlanPricing.total(34900, addGst: false), 34900);
      // ₹847 + 18% = ₹847 + ₹152.46
      expect(PlanPricing.gst(84700, 18), 15246);
      expect(PlanPricing.total(84700, addGst: true), 99946);
    });
  });

  group('estimated monthly cost', () {
    test(
      'a monthly plan costs exactly its price; day packs are rounded',
      () async {
        final db = memoryDb();
        final fx = Fx(db);
        final rr = RechargeRepository(db);
        final today = LocalDate(2026, 12, 1);
        final monthly = await fx.sim('+919000000901');
        final days28 = await fx.sim('+919000000902');
        final start = LocalDate(2026, 11, 20);
        await rr.add(
          fx
              .recharge(monthly, date: start, amount: 84800)
              .copyWith(
                validityKind: const Value(ValidityKind.months),
                validityValue: const Value(1),
                expiryDate: Value(start.addMonths(1).addDays(-1)),
              ),
        );
        await rr.add(fx.recharge(days28, date: start, days: 28, amount: 29900));
        final views = {for (final v in await fx.views(today)) v.id: v};

        expect(views[monthly]!.estimatedMonthly, 84800);
        expect(views[monthly]!.estimateBasis, contains('for 1 month'));
        // ₹299 × 30.44 / 28 = ₹325.03 → ₹325
        expect(views[days28]!.estimatedMonthly, 32500);
        expect(views[days28]!.estimateBasis, contains('every 28 days'));
        expect(views[days28]!.estimateBasis, contains('13 times a year'));
        await db.close();
      },
    );
  });

  group('plan presets', () {
    test('saved, listed and carried through a backup', () async {
      final db = memoryDb();
      final repo = PlanPresetRepository(db);
      final id = await repo.save(
        PlanPresetsCompanion.insert(
          id: '',
          name: 'Jio ₹349',
          serviceModel: ServiceModel.prepaid,
          basePrice: 34900,
          providerId: const Value('in_jio'),
          validityValue: const Value(28),
          dataAllowance: const Value('2 GB/day'),
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      );
      await repo
          .save(
            PlanPresetsCompanion.insert(
              id: '',
              name: 'Airtel postpaid 599',
              serviceModel: ServiceModel.billing,
              basePrice: 59900,
              addGst: const Value(true),
              providerId: const Value('custom_gone'),
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
            ),
          )
          .catchError((_) => '');
      expect((await repo.watchAll().first).map((p) => p.name), [
        'Jio ₹349',
      ]); // the second refers to a provider that doesn't exist (FK)

      final codec = BackupCodec(kdfIterations: 10000);
      final json = await BackupService(
        db,
        codec: codec,
      ).exportJson(settings: const {}, appVersion: '1');
      final dst = memoryDb();
      await BackupService(
        dst,
        codec: codec,
      ).restore(codec.decode(json), mode: RestoreMode.replace);
      final restored = await PlanPresetRepository(dst).byId(id);
      expect(restored!.name, 'Jio ₹349');
      expect(restored.dataAllowance, '2 GB/day');
      expect(restored.providerId, 'in_jio');
      await db.close();
      await dst.close();
    });
  });

  testWidgets('a person\'s avatar shows their saved photo by itself', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('simkeeper_avatar');
    addTearDown(() => dir.deleteSync(recursive: true));
    final storage = FileStorage(dir);
    // A 1×1 PNG.
    const png = [
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x48,
      0x44,
      0x52,
      0x00,
      0x00,
      0x00,
      0x01,
      0x00,
      0x00,
      0x00,
      0x01,
      0x08,
      0x06,
      0x00,
      0x00,
      0x00,
      0x1F,
      0x15,
      0xC4,
      0x89,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x44,
      0x41,
      0x54,
      0x78,
      0x9C,
      0x63,
      0x00,
      0x01,
      0x00,
      0x00,
      0x05,
      0x00,
      0x01,
      0x0D,
      0x0A,
      0x2D,
      0xB4,
      0x00,
      0x00,
      0x00,
      0x00,
      0x49,
      0x45,
      0x4E,
      0x44,
      0xAE,
      0x42,
      0x60,
      0x82,
    ];
    final path = await tester.runAsync(
      () => storage.writeBytes(png, folder: FileStorage.photosFolder),
    );
    final owner = Owner(
      id: 'o',
      name: 'Asha Rao',
      relationship: Relationship.self,
      photoPath: path,
      isPrimary: true,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fileStorageProvider.overrideWithValue(storage)],
        child: MaterialApp(home: OwnerAvatar(owner: owner)),
      ),
    );
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundImage, isA<FileImage>());
    expect(find.text('AR'), findsNothing);
  });
}
