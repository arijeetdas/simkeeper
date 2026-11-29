import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/connections/data/connection_repository.dart';
import 'package:simkeeper/features/connections/domain/connection_view.dart';
import 'package:simkeeper/features/devices/data/device_repository.dart';
import 'package:simkeeper/features/owners/data/owner_repository.dart';
import 'package:simkeeper/shared/models/enums.dart';

AppDatabase memoryDb() => AppDatabase(NativeDatabase.memory());

class Fx {
  Fx(this.db)
    : owners = OwnerRepository(db),
      devices = DeviceRepository(db),
      connections = ConnectionRepository(db);

  final AppDatabase db;
  final OwnerRepository owners;
  final DeviceRepository devices;
  final ConnectionRepository connections;

  Future<String> owner(
    String name, {
    Relationship? rel,
    bool primary = false,
  }) => owners.save(
    OwnersCompanion.insert(
      id: name.toLowerCase(),
      name: name,
      // "Me" is the app's user; anyone else defaults to a relative.
      relationship:
          rel ?? (name == 'Me' ? Relationship.self : Relationship.relative),
      isPrimary: Value(primary),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ),
  );

  Future<String> device(
    String name, {
    DevicePlatform platform = DevicePlatform.android,
    DeviceType type = DeviceType.smartphone,
    int slots = 2,
  }) => devices.save(
    DevicesCompanion.insert(
      id: name.toLowerCase().replaceAll(' ', '_'),
      name: name,
      simSlotCount: Value(slots),
      platform: platform,
      deviceType: type,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ),
  );

  Future<String> sim(
    String e164, {
    String? ownerId,
    String? payerId,
    String? deviceId,
    String providerId = 'in_jio',
    String country = 'IN',
    SimForm form = SimForm.nano,
    SimUsage usage = SimUsage.voiceData,
    SimSlot slot = SimSlot.sim1,
    bool exclude = false,
    bool important = false,
    bool replaceImportant = false,
  }) => connections.create(
    ConnectionInput(
      connection: ConnectionsCompanion.insert(
        id: '',
        kind: ConnectionKind.mobileSim,
        serviceModel: ServiceModel.prepaid,
        countryIso: country,
        ownerId: Value(ownerId),
        payerId: Value(payerId),
        deviceId: Value(deviceId),
        providerId: Value(providerId),
        excludeFromExpenses: Value(exclude),
        isImportant: Value(important),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
      sim: SimDetailsCompanion.insert(
        connectionId: '',
        phoneNumber: e164,
        callingCode: e164.startsWith('+91') ? '91' : '1',
        simForm: Value(form),
        usage: Value(usage),
        simSlot: Value(slot),
      ),
    ),
    replaceImportant: replaceImportant,
  );

  Future<String> broadband({
    String? ownerId,
    String providerId = 'in_airtel',
    int amount = 99900,
    String currency = 'INR',
    BillingCycle cycle = BillingCycle.monthly,
    LocalDate? nextDue,
  }) => connections.create(
    ConnectionInput(
      connection: ConnectionsCompanion.insert(
        id: '',
        kind: ConnectionKind.broadband,
        serviceModel: ServiceModel.billing,
        countryIso: 'IN',
        ownerId: Value(ownerId),
        providerId: Value(providerId),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
      line: LineDetailsCompanion.insert(
        connectionId: '',
        accountNumber: const Value('ACC12345678'),
        planName: const Value('Xstream 300'),
        downloadSpeed: const Value('300 Mbps'),
      ),
      billing: BillingPlansCompanion.insert(
        connectionId: '',
        amount: amount,
        currency: Value(currency),
        cycle: cycle,
        nextDueDate: nextDue ?? LocalDate(2026, 6, 10),
      ),
    ),
  );

  RechargesCompanion recharge(
    String connectionId, {
    required LocalDate date,
    int days = 28,
    int amount = 29900,
    String currency = 'INR',
    String? ref,
    String? payerId,
  }) => RechargesCompanion.insert(
    id: '',
    connectionId: connectionId,
    amount: amount,
    currency: Value(currency),
    rechargeDate: date,
    validityKind: ValidityKind.days,
    validityValue: Value(days),
    expiryDate: Value(date.addDays(days - 1)),
    transactionRef: Value(ref),
    payerId: Value(payerId),
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  ).copyWith(id: const Value.absent());

  Future<List<ConnectionView>> views(LocalDate today) async =>
      const ConnectionViewBuilder().build(await connections.loadRows(), today);

  Future<List<TimelineEvent>> timeline(String connectionId) =>
      (db.select(db.timelineEvents)
            ..where((t) => t.connectionId.equals(connectionId))
            ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
          .get();
}
