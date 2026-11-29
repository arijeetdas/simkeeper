import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simkeeper/app/app.dart';
import 'package:simkeeper/app/router.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/file_storage/file_storage.dart';
import 'package:simkeeper/core/notifications/notification_service.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/connections/data/connection_repository.dart';
import 'package:simkeeper/features/devices/data/device_repository.dart';
import 'package:simkeeper/features/owners/data/owner_repository.dart';
import 'package:simkeeper/features/payments/data/billing_repository.dart';
import 'package:simkeeper/features/recharge/data/recharge_repository.dart';
import 'package:simkeeper/shared/models/enums.dart';
import 'package:simkeeper/shared/providers/providers.dart';

/// Visual tour of the redesigned screens on a real device with Liquid Glass
/// on. Seeds a realistic household, visits each screen and saves a
/// screenshot (see test_driver/integration_test.dart).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> frames(WidgetTester tester, [int n = 25]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  testWidgets('screen tour', (tester) async {
    tester.testTextInput.register();
    await LiquidGlassWidgets.initialize();
    SharedPreferences.setMockInitialValues({
      'settings.onboardingComplete': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final tmp = await getTemporaryDirectory();
    final storage = FileStorage(
      Directory('${tmp.path}/tour_${DateTime.now().millisecondsSinceEpoch}')
        ..createSync(),
    );
    await _seed(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          fileStorageProvider.overrideWithValue(storage),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: LiquidGlassWidgets.wrap(
          brightnessResolver: Theme.maybeBrightnessOf,
          child: const SimKeeperApp(),
        ),
      ),
    );
    await frames(tester, 60);
    await binding.convertFlutterSurfaceToImage();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SimKeeperApp)),
    );
    final router = container.read(routerProvider);

    Future<void> shot(String name, {int settle = 30}) async {
      await frames(tester, settle);
      await binding.takeScreenshot(name);
    }

    Future<void> scrollDown(double by) async {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -by));
      await frames(tester, 20);
    }

    // Home
    await shot('01-home');
    await scrollDown(700);
    await shot('02-home-more');
    await scrollDown(900);
    await shot('03-home-end');

    // Connections + the single filter sheet
    router.go('/connections');
    await shot('04-connections');
    await tester.tap(find.byTooltip('Filter and sort'));
    await shot('05-connections-filter', settle: 40);
    Navigator.of(tester.element(find.text('Filter and sort').last)).pop();
    await frames(tester, 20);

    // Connection detail
    final jio = (await db.select(db.simDetails).get()).firstWhere(
      (s) => s.phoneNumber == '+919876543210',
    );
    router.push('/connection/${jio.connectionId}');
    await shot('06-connection-detail');
    router.pop();
    await frames(tester, 20);

    // People and Devices
    router.go('/people');
    await shot('07-people');
    router.go('/devices');
    await shot('08-devices');

    // Expenses
    router.push('/analytics');
    await shot('09-expenses', settle: 40);
    await scrollDown(800);
    await shot('10-expenses-more');
    await scrollDown(1100);
    await shot('11-expenses-transactions');
    router.pop();
    await frames(tester, 20);

    // SMS import with a parsed message
    router.push(
      '/sms-import',
      extra:
          'Recharge of Rs. 349 successful for Jio Number 9876543210. Plan: 2GB/day, '
          'Unlimited Voice, 100 SMS/day. Validity: 28 Days. Transaction ID: BR000ABC1234.',
    );
    await shot('12-sms-import', settle: 40);
    router.pop();
    await frames(tester, 20);

    // About and licences
    router.go('/settings');
    await shot('13-settings');
    router.push('/settings/about');
    await shot('14-about');
    router.pop();
    await frames(tester, 10);
    router.push('/settings/licenses');
    await shot('15-licenses', settle: 50);

    await db.close();
  });
}

Future<void> _seed(AppDatabase db) async {
  final today = LocalDate.today();
  final owners = OwnerRepository(db);
  final devices = DeviceRepository(db);
  final conns = ConnectionRepository(db);
  final recharges = RechargeRepository(db);
  final billing = BillingRepository(db);
  final now = DateTime.now();

  Future<String> owner(
    String name,
    Relationship rel,
    int color, {
    bool primary = false,
  }) => owners.save(
    OwnersCompanion.insert(
      id: '',
      name: name,
      relationship: rel,
      colorValue: Value(color),
      isPrimary: Value(primary),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final me = await owner(
    'Arjun Das',
    Relationship.self,
    0xFF3D5AFE,
    primary: true,
  );
  final dad = await owner('Father', Relationship.father, 0xFF00897B);
  final mum = await owner('Mother', Relationship.mother, 0xFFC2185B);

  Future<String> device(
    String name,
    String maker,
    String model,
    DevicePlatform p,
    DeviceType t,
    int slots,
  ) => devices.save(
    DevicesCompanion.insert(
      id: '',
      name: name,
      manufacturer: Value(maker),
      model: Value(model),
      platform: p,
      deviceType: t,
      simSlotCount: Value(slots),
      createdAt: now,
      updatedAt: now,
    ),
  );
  // Dual SIM: a physical SIM and an eSIM.
  final pixel = await device(
    'My Pixel',
    'Google',
    'Pixel 9',
    DevicePlatform.android,
    DeviceType.smartphone,
    2,
  );
  final iphone = await device(
    "Dad's iPhone",
    'Apple',
    'iPhone 15',
    DevicePlatform.apple,
    DeviceType.smartphone,
    1,
  );
  final router = await device(
    'Home router',
    'TP-Link',
    'Archer AX55',
    DevicePlatform.other,
    DeviceType.router,
    0,
  );

  Future<String> sim(
    String e164,
    String cc,
    String provider,
    String country,
    String? ownerId,
    String? deviceId,
    SimSlot slot, {
    SimForm form = SimForm.nano,
    bool fav = false,
  }) => conns.create(
    ConnectionInput(
      connection: ConnectionsCompanion.insert(
        id: '',
        kind: ConnectionKind.mobileSim,
        serviceModel: ServiceModel.prepaid,
        countryIso: country,
        ownerId: Value(ownerId),
        deviceId: Value(deviceId),
        providerId: Value(provider),
        isFavourite: Value(fav),
        createdAt: now,
        updatedAt: now,
      ),
      sim: SimDetailsCompanion.insert(
        connectionId: '',
        phoneNumber: e164,
        callingCode: cc,
        simSlot: Value(slot),
        simForm: Value(form),
      ),
    ),
  );
  final jio = await sim(
    '+919876543210',
    '91',
    'in_jio',
    'IN',
    me,
    pixel,
    SimSlot.sim1,
    fav: true,
  );
  final airtel = await sim(
    '+919123456789',
    '91',
    'in_airtel',
    'IN',
    dad,
    iphone,
    SimSlot.sim1,
    form: SimForm.esim,
  );
  final vi = await sim(
    '+919988776655',
    '91',
    'in_vi',
    'IN',
    mum,
    null,
    SimSlot.unassigned,
  );
  final tmo = await sim(
    '+12025550123',
    '1',
    'us_tmobile',
    'US',
    me,
    pixel,
    SimSlot.sim2,
    form: SimForm.esim,
  );

  Future<void> recharge(
    String id,
    int daysAgo,
    int days,
    int amount,
    String plan, {
    String currency = 'INR',
  }) async {
    final date = today.addDays(-daysAgo);
    await recharges.add(
      RechargesCompanion.insert(
        id: '',
        connectionId: id,
        amount: amount,
        currency: Value(currency),
        rechargeDate: date,
        validityKind: ValidityKind.days,
        validityValue: Value(days),
        expiryDate: Value(date.addDays(days - 1)),
        planName: Value(plan),
        dataAllowance: const Value('2 GB/day'),
        callingBenefits: const Value('Unlimited calls'),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  for (var m = 5; m >= 1; m--) {
    await recharge(jio, 10 + 28 * m, 28, 34900, '₹349 plan');
    await recharge(airtel, 25 + 28 * m, 28, 29900, '₹299 plan');
  }
  await recharge(jio, 10, 84, 85900, '₹859 quarterly');
  await recharge(airtel, 25, 28, 29900, '₹299 plan');
  await recharge(vi, 70, 28, 19900, '₹199 plan');
  await recharge(tmo, 12, 30, 5000, 'Prepaid 30-day', currency: 'USD');

  final bb = await conns.create(
    ConnectionInput(
      connection: ConnectionsCompanion.insert(
        id: '',
        kind: ConnectionKind.broadband,
        serviceModel: ServiceModel.billing,
        countryIso: 'IN',
        label: const Value('Home fibre'),
        ownerId: Value(me),
        deviceId: Value(router),
        providerId: const Value('in_airtel'),
        createdAt: now,
        updatedAt: now,
      ),
      line: LineDetailsCompanion.insert(
        connectionId: '',
        accountNumber: const Value('20044518823'),
        planName: const Value('Xstream Fiber 300 Mbps'),
        downloadSpeed: const Value('300 Mbps'),
        uploadSpeed: const Value('300 Mbps'),
      ),
      billing: BillingPlansCompanion.insert(
        connectionId: '',
        amount: 99900,
        cycle: BillingCycle.monthly,
        nextDueDate: today.addDays(-150),
      ),
    ),
  );
  for (var m = 5; m >= 0; m--) {
    final due = today.addDays(-30 * m + 5);
    final billId = await billing.addBill(
      BillsCompanion.insert(
        id: '',
        connectionId: bb,
        amount: 99900,
        dueDate: due,
        createdAt: now,
        updatedAt: now,
      ),
    );
    if (m > 0) {
      await billing.payBillInFull(
        billId,
        outstanding: 99900,
        on: due.addDays(-2),
        method: 'UPI',
      );
    }
  }
}
