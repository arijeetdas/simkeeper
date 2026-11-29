import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/value_ids.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/local_date.dart';
import '../../../shared/models/enums.dart';
import '../../activity/data/timeline_repository.dart';
import '../../devices/domain/slot_availability.dart';
import '../../payments/domain/billing_schedule.dart';
import '../domain/connection_view.dart';

/// Thrown when a save would create a duplicate phone number.
class DuplicateNumberException implements Exception {
  DuplicateNumberException(this.existingConnectionId);
  final String existingConnectionId;

  @override
  String toString() => 'This number is already saved.';
}

/// Thrown when a SIM would go into a slot that is taken or doesn't exist.
class SimSlotException implements Exception {
  const SimSlotException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thrown when a person already has an important number (banking, ID and
/// OTP services usually allow only one) and the save didn't ask to replace
/// it.
class ImportantNumberException implements Exception {
  const ImportantNumberException(this.existingConnectionId);
  final String existingConnectionId;

  @override
  String toString() => 'This person already has an important number.';
}

/// Everything entered on the connection form.
class ConnectionInput {
  const ConnectionInput({
    required this.connection,
    this.sim,
    this.line,
    this.billing,
  });

  /// `id` may be absent for a new connection.
  final ConnectionsCompanion connection;
  final SimDetailsCompanion? sim;
  final LineDetailsCompanion? line;
  final BillingPlansCompanion? billing;
}

class ConnectionRepository {
  ConnectionRepository(this.db) : timeline = TimelineRepository(db);

  final AppDatabase db;
  final TimelineRepository timeline;

  // ------------------------------------------------------------- reading

  /// Tables whose changes affect a [ConnectionView].
  List<TableInfo> get _viewTables => [
    db.connections,
    db.simDetails,
    db.lineDetails,
    db.billingPlans,
    db.providers,
    db.owners,
    db.devices,
    db.recharges,
    db.bills,
    db.payments,
  ];

  Future<ConnectionRows> loadRows() async => ConnectionRows(
    connections: await db.select(db.connections).get(),
    sims: await db.select(db.simDetails).get(),
    lines: await db.select(db.lineDetails).get(),
    billing: await db.select(db.billingPlans).get(),
    providers: await db.select(db.providers).get(),
    owners: await db.select(db.owners).get(),
    devices: await db.select(db.devices).get(),
    recharges: await db.select(db.recharges).get(),
    bills: await db.select(db.bills).get(),
    payments: await db.select(db.payments).get(),
  );

  /// Emits all rows now and after every relevant write. Household data is
  /// small (tens to hundreds of rows), so reloading everything is simpler
  /// and safer than incremental joins.
  Stream<ConnectionRows> watchRows() async* {
    yield await loadRows();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onAllTables(_viewTables),
    )) {
      yield await loadRows();
    }
  }

  Future<String?> findByPhone(String e164) async {
    final row = await (db.select(
      db.simDetails,
    )..where((t) => t.phoneNumber.equals(e164))).getSingleOrNull();
    return row?.connectionId;
  }

  // ------------------------------------------------------------- writing

  /// Creates a connection with its detail rows and default reminders.
  Future<String> create(
    ConnectionInput input, {
    List<int> reminderOffsets = kDefaultReminderOffsets,
    int reminderMinutes = kDefaultReminderMinutes,
    bool replaceImportant = false,
  }) async {
    final id = idOrNew(input.connection.id);
    final now = DateTime.now();
    final phone = input.sim?.phoneNumber;
    if (phone != null && phone.present) {
      final existing = await findByPhone(phone.value);
      if (existing != null) throw DuplicateNumberException(existing);
    }
    await _checkSlot(
      id,
      input.connection.deviceId.present
          ? input.connection.deviceId.value
          : null,
      input.sim,
    );
    final otherImportant = await _importantConflict(
      id,
      input.connection.ownerId.present ? input.connection.ownerId.value : null,
      input.connection.isImportant.present &&
          input.connection.isImportant.value,
    );
    if (otherImportant != null && !replaceImportant) {
      throw ImportantNumberException(otherImportant);
    }
    await db.transaction(() async {
      if (otherImportant != null) await _clearImportant(otherImportant);
      await db
          .into(db.connections)
          .insert(
            input.connection.copyWith(
              id: Value(id),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      if (input.sim != null) {
        await db
            .into(db.simDetails)
            .insert(input.sim!.copyWith(connectionId: Value(id)));
      }
      if (input.line != null) {
        await db
            .into(db.lineDetails)
            .insert(input.line!.copyWith(connectionId: Value(id)));
      }
      if (input.billing != null) {
        await db
            .into(db.billingPlans)
            .insert(input.billing!.copyWith(connectionId: Value(id)));
      }
      await db.batch((b) {
        for (final days in reminderOffsets.toSet()) {
          b.insert(
            db.reminders,
            RemindersCompanion.insert(
              id: newId(),
              connectionId: id,
              daysBefore: days,
              notificationTime: Value(reminderMinutes),
            ),
          );
        }
      });
      await timeline.log(connectionId: id, type: TimelineEventType.created);
    });
    return id;
  }

  /// Saves edits and records what changed in the timeline.
  Future<void> update(
    String id,
    ConnectionInput input, {
    bool replaceImportant = false,
  }) async {
    final before = await _require(id);
    final phone = input.sim?.phoneNumber;
    if (phone != null && phone.present) {
      final existing = await findByPhone(phone.value);
      if (existing != null && existing != id) {
        throw DuplicateNumberException(existing);
      }
    }
    final newDevice = input.connection.deviceId.present
        ? input.connection.deviceId.value
        : before.deviceId;
    final oldSim = await (db.select(
      db.simDetails,
    )..where((t) => t.connectionId.equals(id))).getSingleOrNull();
    final newSlot = input.sim?.simSlot.present ?? false
        ? input.sim!.simSlot.value
        : oldSim?.simSlot;
    // Only re-check when the placement changes, so older data with a
    // conflict can still be edited.
    if (newDevice != before.deviceId || newSlot != oldSim?.simSlot) {
      await _checkSlot(id, newDevice, input.sim);
    }
    final otherImportant = await _importantConflict(
      id,
      input.connection.ownerId.present
          ? input.connection.ownerId.value
          : before.ownerId,
      input.connection.isImportant.present
          ? input.connection.isImportant.value
          : before.isImportant,
    );
    if (otherImportant != null && !replaceImportant) {
      throw ImportantNumberException(otherImportant);
    }
    await db.transaction(() async {
      if (otherImportant != null) await _clearImportant(otherImportant);
      await (db.update(db.connections)..where((t) => t.id.equals(id))).write(
        input.connection.copyWith(
          id: const Value.absent(),
          createdAt: const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
      final after = await _require(id);
      await _logChanges(before, after);

      if (input.sim != null) {
        await db
            .into(db.simDetails)
            .insertOnConflictUpdate(
              input.sim!.copyWith(connectionId: Value(id)),
            );
      }
      if (input.line != null) {
        final oldPlan = await (db.select(
          db.lineDetails,
        )..where((t) => t.connectionId.equals(id))).getSingleOrNull();
        await db
            .into(db.lineDetails)
            .insertOnConflictUpdate(
              input.line!.copyWith(connectionId: Value(id)),
            );
        final newPlan = input.line!.planName.present
            ? input.line!.planName.value
            : null;
        if (oldPlan != null && oldPlan.planName != newPlan) {
          await timeline.log(
            connectionId: id,
            type: TimelineEventType.planChanged,
            previousValue: oldPlan.planName,
            newValue: newPlan,
          );
        }
      }
      if (input.billing != null) {
        final old = await (db.select(
          db.billingPlans,
        )..where((t) => t.connectionId.equals(id))).getSingleOrNull();
        await db
            .into(db.billingPlans)
            .insertOnConflictUpdate(
              input.billing!.copyWith(connectionId: Value(id)),
            );
        final amount = input.billing!.amount;
        final cycle = input.billing!.cycle;
        if (old != null &&
            ((amount.present && amount.value != old.amount) ||
                (cycle.present && cycle.value != old.cycle))) {
          await timeline.log(
            connectionId: id,
            type: TimelineEventType.planChanged,
            detail: 'Billing plan updated',
            amount: amount.present ? amount.value : old.amount,
            currency: old.currency,
          );
        }
      }
    });
  }

  /// Throws [SimSlotException] when [sim] can't be placed in [deviceId].
  Future<void> _checkSlot(
    String id,
    String? deviceId,
    SimDetailsCompanion? sim,
  ) async {
    if (deviceId == null || sim == null) return;
    final device = await (db.select(
      db.devices,
    )..where((t) => t.id.equals(deviceId))).getSingleOrNull();
    if (device == null) return;
    final rows =
        await (db.select(db.simDetails).join([
              innerJoin(
                db.connections,
                db.connections.id.equalsExp(db.simDetails.connectionId),
              ),
            ])..where(
              db.connections.deviceId.equals(deviceId) &
                  db.connections.isArchived.equals(false),
            ))
            .get();
    final slots = DeviceSlots(device, [
      for (final r in rows)
        PlacedSim(
          connectionId: r.readTable(db.simDetails).connectionId,
          deviceId: deviceId,
          slot: r.readTable(db.simDetails).simSlot,
          form: r.readTable(db.simDetails).simForm,
          label: r.readTable(db.simDetails).phoneNumber,
        ),
    ], except: id);
    final form = sim.simForm.present ? sim.simForm.value : SimForm.nano;
    final slot = sim.simSlot.present ? sim.simSlot.value : SimSlot.unassigned;
    final esim = form == SimForm.esim || slot == SimSlot.esim;
    if (esim && !slots.supportsEsim) {
      throw SimSlotException("${device.name} doesn't support eSIMs.");
    }
    // Physical SIMs and eSIMs share the device's slots (Dual SIM standby).
    if (slots.isFull) {
      throw SimSlotException(
        slots.capacity == 0
            ? "${device.name} doesn't take SIMs."
            : 'All SIM slots in ${device.name} are in use.',
      );
    }
    if (!DeviceSlots.numbered.contains(slot)) return;
    if (!slots.slots.contains(slot)) {
      throw SimSlotException(
        '${device.name} has ${slots.capacity} SIM slot'
        '${slots.capacity == 1 ? '' : 's'}; ${slot.label} is not one of them.',
      );
    }
    final other = slots.taken[slot];
    if (other != null) {
      throw SimSlotException(
        '${slot.label} in ${device.name} is used by ${other.label}.',
      );
    }
  }

  Future<void> _logChanges(Connection before, Connection after) async {
    Future<String?> ownerName(String? id) async => id == null
        ? null
        : (await (db.select(
            db.owners,
          )..where((t) => t.id.equals(id))).getSingleOrNull())?.name;
    Future<String?> deviceName(String? id) async => id == null
        ? null
        : (await (db.select(
            db.devices,
          )..where((t) => t.id.equals(id))).getSingleOrNull())?.name;
    Future<String?> providerName(String? id) async => id == null
        ? null
        : (await (db.select(
            db.providers,
          )..where((t) => t.id.equals(id))).getSingleOrNull())?.name;

    if (before.ownerId != after.ownerId) {
      await timeline.log(
        connectionId: after.id,
        type: TimelineEventType.ownerChanged,
        previousValue: await ownerName(before.ownerId) ?? 'No owner',
        newValue: await ownerName(after.ownerId) ?? 'No owner',
      );
    }
    if (before.payerId != after.payerId) {
      await timeline.log(
        connectionId: after.id,
        type: TimelineEventType.payerChanged,
        previousValue: await ownerName(before.payerId) ?? 'Owner pays',
        newValue: await ownerName(after.payerId) ?? 'Owner pays',
      );
    }
    if (before.deviceId != after.deviceId) {
      await timeline.log(
        connectionId: after.id,
        type: TimelineEventType.deviceChanged,
        previousValue: await deviceName(before.deviceId) ?? 'Unassigned',
        newValue: await deviceName(after.deviceId) ?? 'Unassigned',
      );
    }
    if (before.providerId != after.providerId) {
      await timeline.log(
        connectionId: after.id,
        type: TimelineEventType.providerChanged,
        previousValue: await providerName(before.providerId) ?? 'None',
        newValue: await providerName(after.providerId) ?? 'None',
      );
    }
    if (before.serviceStatus != after.serviceStatus) {
      await timeline.log(
        connectionId: after.id,
        type: TimelineEventType.statusChanged,
        previousValue: before.serviceStatus.labelFor(before.kind),
        newValue: after.serviceStatus.labelFor(after.kind),
      );
    }
    if ((before.notes ?? '') != (after.notes ?? '')) {
      await timeline.log(
        connectionId: after.id,
        type: TimelineEventType.notesUpdated,
      );
    }
  }

  Future<Connection> _require(String id) async =>
      (db.select(db.connections)..where((t) => t.id.equals(id))).getSingle();

  // ------------------------------------------------- quick, logged edits

  Future<void> _patch(String id, ConnectionsCompanion patch) async {
    await db.transaction(() async {
      final before = await _require(id);
      await (db.update(db.connections)..where((t) => t.id.equals(id))).write(
        patch.copyWith(updatedAt: Value(DateTime.now())),
      );
      await _logChanges(before, await _require(id));
    });
  }

  /// Transfers ownership; history stays with the connection. If it was
  /// marked important and the new owner already has an important number,
  /// it stops being important (one per person).
  Future<void> transferOwner(String id, String? ownerId) async {
    final c = await _require(id);
    final conflict = await _importantConflict(id, ownerId, c.isImportant);
    if (conflict != null) await _clearImportant(id);
    await _patch(id, ConnectionsCompanion(ownerId: Value(ownerId)));
  }

  /// The other active connection of [ownerId] already marked important,
  /// when [important] would make a second one.
  Future<String?> _importantConflict(
    String id,
    String? ownerId,
    bool important,
  ) async {
    if (!important || ownerId == null) return null;
    final rows =
        await (db.select(db.connections)..where(
              (t) =>
                  t.ownerId.equals(ownerId) &
                  t.isImportant.equals(true) &
                  t.isArchived.equals(false) &
                  t.id.isNotValue(id),
            ))
            .get();
    return rows.firstOrNull?.id;
  }

  Future<void> _clearImportant(String id) async {
    await (db.update(db.connections)..where((t) => t.id.equals(id))).write(
      ConnectionsCompanion(
        isImportant: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await timeline.log(
      connectionId: id,
      type: TimelineEventType.updated,
      detail: 'No longer the important number',
    );
  }

  Future<void> setPayer(String id, String? payerId) =>
      _patch(id, ConnectionsCompanion(payerId: Value(payerId)));

  Future<void> assignDevice(
    String id,
    String? deviceId, {
    SimSlot? slot,
  }) async {
    final sim = await (db.select(
      db.simDetails,
    )..where((t) => t.connectionId.equals(id))).getSingleOrNull();
    if (sim != null && deviceId != null) {
      await _checkSlot(
        id,
        deviceId,
        SimDetailsCompanion(
          simSlot: Value(slot ?? sim.simSlot),
          simForm: Value(sim.simForm),
        ),
      );
    }
    await db.transaction(() async {
      await _patch(id, ConnectionsCompanion(deviceId: Value(deviceId)));
      if (slot != null) {
        await (db.update(db.simDetails)
              ..where((t) => t.connectionId.equals(id)))
            .write(SimDetailsCompanion(simSlot: Value(slot)));
      }
    });
  }

  Future<void> setServiceStatus(String id, ServiceStatus status) =>
      _patch(id, ConnectionsCompanion(serviceStatus: Value(status)));

  Future<void> setFavourite(String id, bool value) async {
    await (db.update(db.connections)..where((t) => t.id.equals(id))).write(
      ConnectionsCompanion(isFavourite: Value(value)),
    );
  }

  /// Records a number port / provider change with an optional note.
  Future<void> recordPort(
    String id,
    String? newProviderId, {
    String? note,
  }) async {
    await db.transaction(() async {
      final before = await _require(id);
      final notes = [
        if (before.portabilityNotes?.isNotEmpty ?? false)
          before.portabilityNotes!,
        '${LocalDate.today().toIso()}: ${note?.trim().isNotEmpty ?? false ? note!.trim() : 'Provider changed'}',
      ].join('\n');
      await _patch(
        id,
        ConnectionsCompanion(
          providerId: Value(newProviderId),
          portabilityNotes: Value(notes),
        ),
      );
    });
  }

  // ------------------------------------------------- archive and delete

  /// Soft delete: the default "remove" action. Everything is kept.
  Future<void> archive(String id) async {
    await db.transaction(() async {
      await (db.update(db.connections)..where((t) => t.id.equals(id))).write(
        ConnectionsCompanion(
          isArchived: const Value(true),
          archivedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await timeline.log(connectionId: id, type: TimelineEventType.archived);
    });
  }

  Future<void> unarchive(String id) async {
    await db.transaction(() async {
      await (db.update(db.connections)..where((t) => t.id.equals(id))).write(
        ConnectionsCompanion(
          isArchived: const Value(false),
          archivedAt: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await timeline.log(connectionId: id, type: TimelineEventType.unarchived);
    });
  }

  /// Permanent delete, only after explicit confirmation. Financial records
  /// use `restrict` foreign keys, so they are deleted here deliberately
  /// rather than by a silent cascade. Timeline entries are kept (with their
  /// text snapshot) and an explicit "deleted" event is added.
  ///
  /// Returns the relative paths of attachment files the caller must remove.
  Future<List<String>> deletePermanently(String id) async {
    return db.transaction(() async {
      final snapshot = await timeline.snapshotFor(id);
      final files =
          await (db.select(db.attachments)
                ..where((t) => t.connectionId.equals(id)))
              .map((a) => a.relativePath)
              .get();
      await (db.delete(
        db.attachments,
      )..where((t) => t.connectionId.equals(id))).go();
      await (db.delete(
        db.payments,
      )..where((t) => t.connectionId.equals(id))).go();
      await (db.delete(db.bills)..where((t) => t.connectionId.equals(id))).go();
      await (db.update(db.smsImports)
            ..where((t) => t.matchedConnectionId.equals(id)))
          .write(const SmsImportsCompanion(rechargeId: Value(null)));
      await (db.delete(
        db.recharges,
      )..where((t) => t.connectionId.equals(id))).go();
      await (db.delete(db.connections)..where((t) => t.id.equals(id))).go();
      await db
          .into(db.timelineEvents)
          .insert(
            TimelineEventsCompanion.insert(
              id: newId(),
              type: TimelineEventType.deleted,
              title: TimelineEventType.deleted.label,
              connectionSnapshot: Value(snapshot),
              occurredAt: DateTime.now(),
            ),
          );
      return files;
    });
  }

  // ------------------------------------------------------- billing plan

  /// Moves the billing plan's next due date past [paidDue] (used when a bill
  /// for that date is recorded).
  Future<void> advanceDueDatePast(
    String connectionId,
    LocalDate paidDue,
  ) async {
    final plan = await (db.select(
      db.billingPlans,
    )..where((t) => t.connectionId.equals(connectionId))).getSingleOrNull();
    if (plan == null) return;
    final schedule = BillingSchedule(
      cycle: plan.cycle,
      cycleDays: plan.cycleDays,
      nextDueDate: plan.nextDueDate,
    );
    var next = plan.nextDueDate;
    var guard = 0;
    while (next.isSameOrBefore(paidDue) && guard++ < 1000) {
      next = schedule.advance(plan.nextDueDate, guard);
    }
    if (next != plan.nextDueDate) {
      await (db.update(db.billingPlans)
            ..where((t) => t.connectionId.equals(connectionId)))
          .write(BillingPlansCompanion(nextDueDate: Value(next)));
    }
  }
}
