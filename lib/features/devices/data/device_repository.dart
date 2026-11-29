import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/value_ids.dart';
import '../../../shared/models/enums.dart';
import '../../activity/data/timeline_repository.dart';
import '../domain/slot_availability.dart';

class DeviceRepository {
  DeviceRepository(this.db) : timeline = TimelineRepository(db);

  final AppDatabase db;
  final TimelineRepository timeline;

  Stream<List<Device>> watchAll() =>
      (db.select(
            db.devices,
          )..orderBy([(t) => OrderingTerm.asc(t.name.collate(Collate.noCase))]))
          .watch();

  Future<Device?> byId(String id) =>
      (db.select(db.devices)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<String> save(DevicesCompanion device) async {
    final id = idOrNew(device.id);
    final now = DateTime.now();
    final existing = await byId(id);
    if (existing == null) {
      await db
          .into(db.devices)
          .insert(
            device.copyWith(
              id: Value(id),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    } else {
      await (db.update(db.devices)..where((t) => t.id.equals(id))).write(
        device.copyWith(
          id: const Value.absent(),
          createdAt: const Value.absent(),
          updatedAt: Value(now),
        ),
      );
    }
    return id;
  }

  Future<int> connectionCount(String deviceId) async => (await (db.select(
    db.connections,
  )..where((t) => t.deviceId.equals(deviceId))).get()).length;

  /// Deletes a device. Its connections are moved to [reassignTo] or left
  /// unassigned; connections, recharges and history are never deleted.
  Future<void> delete(String deviceId, {String? reassignTo}) async {
    assert(reassignTo != deviceId);
    await db.transaction(() async {
      final device = await byId(deviceId);
      if (device == null) return;
      final target = reassignTo == null ? null : await byId(reassignTo);
      final assigned = await (db.select(
        db.connections,
      )..where((t) => t.deviceId.equals(deviceId))).get();
      // SIMs moving into the target keep their slot when it's free there,
      // else take the next free slot; any that don't fit stay unassigned.
      final placed = target == null
          ? <PlacedSim>[]
          : await _placedIn(target.id);
      for (final c in assigned) {
        final sim = await (db.select(
          db.simDetails,
        )..where((t) => t.connectionId.equals(c.id))).getSingleOrNull();
        var to = target;
        var slot = sim?.simSlot;
        if (target != null && sim != null) {
          final slots = DeviceSlots(target, placed);
          final options = slots.slotsFor(sim.simForm);
          if (options.isEmpty) {
            to = null;
          } else if (!options.contains(sim.simSlot)) {
            slot = options.first;
          }
          if (to != null) {
            placed.add(
              PlacedSim(
                connectionId: c.id,
                deviceId: target.id,
                slot: slot!,
                form: sim.simForm,
                label: sim.phoneNumber,
              ),
            );
          }
        }
        if (to == null && sim != null) {
          slot = sim.simForm == SimForm.esim
              ? SimSlot.esim
              : SimSlot.unassigned;
        }
        await (db.update(db.connections)..where((t) => t.id.equals(c.id)))
            .write(ConnectionsCompanion(deviceId: Value(to?.id)));
        if (sim != null && slot != sim.simSlot) {
          await (db.update(db.simDetails)
                ..where((t) => t.connectionId.equals(c.id)))
              .write(SimDetailsCompanion(simSlot: Value(slot!)));
        }
        await timeline.log(
          connectionId: c.id,
          type: TimelineEventType.deviceChanged,
          previousValue: device.name,
          newValue: to?.name ?? 'Unassigned',
          detail: '${device.name} was removed from Devices',
        );
      }
      await (db.delete(db.devices)..where((t) => t.id.equals(deviceId))).go();
    });
  }

  Future<List<PlacedSim>> _placedIn(String deviceId) async {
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
    return [
      for (final r in rows)
        PlacedSim(
          connectionId: r.readTable(db.simDetails).connectionId,
          deviceId: deviceId,
          slot: r.readTable(db.simDetails).simSlot,
          form: r.readTable(db.simDetails).simForm,
          label: r.readTable(db.simDetails).phoneNumber,
        ),
    ];
  }
}
