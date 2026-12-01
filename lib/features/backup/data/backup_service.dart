import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/file_storage/file_storage.dart';
import '../../../core/utilities/ids.dart';
import '../../../shared/models/enums.dart';
import '../../owners/domain/relationship_rules.dart';
import '../domain/backup_codec.dart';

enum RestoreMode {
  /// Keep local data; add records from the backup that aren't here yet.
  merge,

  /// Delete everything on this device, then restore the backup exactly.
  replace,
}

class RestoreReport {
  final Map<String, int> inserted = {};
  final Map<String, int> skipped = {};
  final List<String> warnings = [];
  int filesRestored = 0;

  int get totalInserted => inserted.values.fold(0, (a, b) => a + b);
  int get totalSkipped => skipped.values.fold(0, (a, b) => a + b);

  void _ins(String t) => inserted[t] = (inserted[t] ?? 0) + 1;
  void _skip(String t) => skipped[t] = (skipped[t] ?? 0) + 1;
}

/// Reads the whole database into a backup and restores one back.
class BackupService {
  BackupService(this.db, {this.storage, BackupCodec? codec})
    : codec = codec ?? BackupCodec();

  final AppDatabase db;
  final FileStorage? storage;
  final BackupCodec codec;

  // --------------------------------------------------------------- export

  Future<Map<String, List<Map<String, dynamic>>>> exportTables() async {
    List<Map<String, dynamic>> j(List<DataClass> rows) => [
      for (final r in rows) r.toJson(),
    ];
    final providers = await db.select(db.providers).get();
    return {
      'owners': j(await db.select(db.owners).get()),
      'devices': j(await db.select(db.devices).get()),
      // Bundled providers are re-seeded on install; only custom ones,
      // archive flags and user-chosen logos need saving.
      'providers': j(
        providers
            .where(
              (p) => p.isCustom || p.isArchived || p.customLogoPath != null,
            )
            .toList(),
      ),
      'connections': j(await db.select(db.connections).get()),
      'simDetails': j(await db.select(db.simDetails).get()),
      'lineDetails': j(await db.select(db.lineDetails).get()),
      'billingPlans': j(await db.select(db.billingPlans).get()),
      'recharges': j(await db.select(db.recharges).get()),
      'bills': j(await db.select(db.bills).get()),
      'payments': j(await db.select(db.payments).get()),
      'reminders': j(await db.select(db.reminders).get()),
      'customReminders': j(await db.select(db.customReminders).get()),
      'timelineEvents': j(await db.select(db.timelineEvents).get()),
      'attachments': j(await db.select(db.attachments).get()),
      'planPresets': j(await db.select(db.planPresets).get()),
    };
  }

  /// Builds the backup JSON. Files are included only when [includeFiles].
  Future<String> exportJson({
    required Map<String, Object?> settings,
    required String appVersion,
    bool includeFiles = false,
  }) async {
    final tables = await exportTables();
    final files = <String, List<int>>{};
    if (includeFiles && storage != null) {
      final paths = <String>{
        for (final a in await db.select(db.attachments).get()) a.relativePath,
        for (final o in await db.select(db.owners).get())
          if (o.photoPath != null) o.photoPath!,
        for (final pr in await db.select(db.providers).get())
          if (pr.customLogoPath != null) pr.customLogoPath!,
      };
      for (final path in paths) {
        final bytes = await storage!.readBytes(path);
        if (bytes != null) files[path] = bytes;
      }
    }
    return codec.encode(
      tables: tables,
      settings: settings,
      appVersion: appVersion,
      files: files,
    );
  }

  // -------------------------------------------------------------- restore

  /// Restores [doc] in one transaction: either everything is restored or
  /// nothing changes. Throws [BackupFormatException] for unreadable rows.
  Future<RestoreReport> restore(
    BackupDocument doc, {
    RestoreMode mode = RestoreMode.merge,
  }) async {
    final p = _parse(doc);
    final report = RestoreReport();

    await db.transaction(() async {
      if (mode == RestoreMode.replace) await _wipe();

      // Existing IDs on this device.
      Future<Set<String>> ids<T extends Table, D>(
        TableInfo<T, D> table,
        String Function(D) id,
      ) async => (await db.select(table).get()).map(id).toSet();

      final ownerIds = await ids(db.owners, (o) => o.id);
      final deviceIds = await ids(db.devices, (d) => d.id);
      final providerRows = {
        for (final pr in await db.select(db.providers).get()) pr.id: pr,
      };
      final connectionIds = await ids(db.connections, (c) => c.id);
      final phoneToConnection = {
        for (final s in await db.select(db.simDetails).get())
          s.phoneNumber: s.connectionId,
      };
      // Owners. Self, Father, Mother and Spouse are single-entry: a backup
      // person with one of those relationships that already exists here is
      // merged into the local person.
      final localOwners = await db.select(db.owners).get();
      final singleLocal = {
        for (final o in localOwners)
          if (RelationshipRules.single.contains(o.relationship))
            o.relationship: o.id,
      };
      final ownerMap = <String, String>{}; // backup id → local id
      for (final o in p.owners) {
        if (ownerIds.contains(o.id)) {
          ownerMap[o.id] = o.id;
          report._skip('owners');
          continue;
        }
        // Older backups may mark the primary owner without "Self".
        final rel = o.isPrimary && !singleLocal.containsKey(Relationship.self)
            ? Relationship.self
            : o.relationship;
        final existing = RelationshipRules.single.contains(rel)
            ? singleLocal[rel]
            : null;
        if (existing != null) {
          ownerMap[o.id] = existing;
          report._skip('owners');
          continue;
        }
        if (RelationshipRules.single.contains(rel)) singleLocal[rel] = o.id;
        await db
            .into(db.owners)
            .insert(
              o.copyWith(
                relationship: rel,
                isPrimary: rel == Relationship.self,
              ),
            );
        ownerIds.add(o.id);
        ownerMap[o.id] = o.id;
        report._ins('owners');
      }

      // Devices
      for (final d in p.devices) {
        if (deviceIds.add(d.id)) {
          await db.into(db.devices).insert(d);
          report._ins('devices');
        } else {
          report._skip('devices');
        }
      }

      // Providers: custom rows are inserted; bundled rows only carry flags.
      for (final pr in p.providers) {
        final local = providerRows[pr.id];
        if (pr.isCustom && local == null) {
          await db.into(db.providers).insert(pr);
          providerRows[pr.id] = pr;
          report._ins('providers');
        } else if (local != null &&
            !local.isCustom &&
            (pr.isArchived ||
                (pr.customLogoPath != null && local.customLogoPath == null))) {
          await (db.update(
            db.providers,
          )..where((t) => t.id.equals(pr.id))).write(
            ProvidersCompanion(
              isArchived: pr.isArchived
                  ? const Value(true)
                  : const Value.absent(),
              customLogoPath: local.customLogoPath == null
                  ? Value(pr.customLogoPath)
                  : const Value.absent(),
            ),
          );
          report._skip('providers');
        } else {
          report._skip('providers');
        }
      }

      // One important number per person: owners that already have one.
      final importantOwners = {
        for (final c in await db.select(db.connections).get())
          if (c.isImportant && !c.isArchived && c.ownerId != null) c.ownerId!,
      };

      // Connections, mapping duplicates onto existing local records.
      final connMap = <String, String>{}; // backup id → local id
      final insertedConnections = <String>{};
      final simsByConn = {for (final s in p.sims) s.connectionId: s};
      for (final c in p.connections) {
        final sim = simsByConn[c.id];
        final samePhone = sim == null
            ? null
            : phoneToConnection[sim.phoneNumber];
        if (samePhone != null && samePhone != c.id) {
          connMap[c.id] = samePhone;
          report._skip('connections');
          report.warnings.add(
            'A number in the backup already exists here; its records were merged into the existing entry.',
          );
          continue;
        }
        if (connectionIds.contains(c.id)) {
          connMap[c.id] = c.id;
          report._skip('connections');
          continue;
        }
        String? check(String? id, Set<String> known, String what) {
          if (id == null || known.contains(id)) return id;
          report.warnings.add(
            'A connection referred to a missing $what; it was left blank.',
          );
          return null;
        }

        final fixed = c.copyWith(
          ownerId: Value(
            check(ownerMap[c.ownerId] ?? c.ownerId, ownerIds, 'owner'),
          ),
          payerId: Value(
            check(ownerMap[c.payerId] ?? c.payerId, ownerIds, 'payer'),
          ),
          deviceId: Value(check(c.deviceId, deviceIds, 'device')),
          providerId: Value(
            check(c.providerId, providerRows.keys.toSet(), 'provider'),
          ),
        );
        final ownerId = fixed.ownerId;
        final secondImportant =
            fixed.isImportant &&
            !fixed.isArchived &&
            ownerId != null &&
            !importantOwners.add(ownerId);
        if (secondImportant) {
          report.warnings.add(
            'A person already had an important number, so a restored one '
            'was kept but not marked important.',
          );
        }
        await db
            .into(db.connections)
            .insert(
              secondImportant ? fixed.copyWith(isImportant: false) : fixed,
            );
        connectionIds.add(c.id);
        connMap[c.id] = c.id;
        insertedConnections.add(c.id);
        if (sim != null) phoneToConnection[sim.phoneNumber] = c.id;
        report._ins('connections');
      }

      // 1:1 details only for connections created by this restore.
      for (final s in p.sims) {
        if (!insertedConnections.contains(s.connectionId)) continue;
        await db.into(db.simDetails).insert(s);
        report._ins('simDetails');
      }
      for (final l in p.lines) {
        if (!insertedConnections.contains(l.connectionId)) continue;
        await db.into(db.lineDetails).insert(l);
        report._ins('lineDetails');
      }
      for (final b in p.billingPlans) {
        if (!insertedConnections.contains(b.connectionId)) continue;
        await db.into(db.billingPlans).insert(b);
        report._ins('billingPlans');
      }

      String? payer(String? id) {
        final local = ownerMap[id] ?? id;
        return local != null && ownerIds.contains(local) ? local : null;
      }

      // Recharges: skip same id, or same connection + date + amount.
      final rechargeIds = await ids(db.recharges, (r) => r.id);
      final rechargeKeys = {
        for (final r in await db.select(db.recharges).get())
          '${r.connectionId}|${r.rechargeDate}|${r.amount}',
      };
      final rechargeMap = <String, String>{};
      for (final r in p.recharges) {
        final conn = connMap[r.connectionId];
        if (conn == null) {
          report._skip('recharges');
          report.warnings.add('A recharge without its connection was skipped.');
          continue;
        }
        final key = '$conn|${r.rechargeDate}|${r.amount}';
        if (rechargeIds.contains(r.id) || rechargeKeys.contains(key)) {
          report._skip('recharges');
          continue;
        }
        await db
            .into(db.recharges)
            .insert(
              r.copyWith(connectionId: conn, payerId: Value(payer(r.payerId))),
            );
        rechargeIds.add(r.id);
        rechargeKeys.add(key);
        rechargeMap[r.id] = r.id;
        report._ins('recharges');
      }

      // Bills: skip same id, or same connection + due date + amount.
      final localBills = await db.select(db.bills).get();
      final billIds = localBills.map((b) => b.id).toSet();
      final billByKey = {
        for (final b in localBills)
          '${b.connectionId}|${b.dueDate}|${b.amount}': b.id,
      };
      final billMap = <String, String>{};
      for (final b in p.bills) {
        final conn = connMap[b.connectionId];
        if (conn == null) {
          report._skip('bills');
          continue;
        }
        final key = '$conn|${b.dueDate}|${b.amount}';
        if (billIds.contains(b.id)) {
          billMap[b.id] = b.id;
          report._skip('bills');
          continue;
        }
        if (billByKey.containsKey(key)) {
          billMap[b.id] = billByKey[key]!;
          report._skip('bills');
          continue;
        }
        await db.into(db.bills).insert(b.copyWith(connectionId: conn));
        billIds.add(b.id);
        billByKey[key] = b.id;
        billMap[b.id] = b.id;
        report._ins('bills');
      }

      // Payments: skip same id, or same connection + date + amount + ref.
      final localPayments = await db.select(db.payments).get();
      final paymentIds = localPayments.map((x) => x.id).toSet();
      final paymentKeys = {
        for (final x in localPayments)
          '${x.connectionId}|${x.paymentDate}|${x.amount}|${x.kind.name}|${x.reference ?? ''}',
      };
      final paymentMap = <String, String>{};
      for (final x in p.payments) {
        final conn = connMap[x.connectionId];
        if (conn == null) {
          report._skip('payments');
          continue;
        }
        final key =
            '$conn|${x.paymentDate}|${x.amount}|${x.kind.name}|${x.reference ?? ''}';
        if (paymentIds.contains(x.id) || paymentKeys.contains(key)) {
          report._skip('payments');
          continue;
        }
        final bill = x.billId == null ? null : billMap[x.billId];
        await db
            .into(db.payments)
            .insert(
              x.copyWith(
                connectionId: conn,
                billId: Value(bill),
                payerId: Value(payer(x.payerId)),
              ),
            );
        paymentIds.add(x.id);
        paymentKeys.add(key);
        paymentMap[x.id] = x.id;
        report._ins('payments');
      }

      // Reminder offsets belong to newly created connections only.
      for (final r in p.reminders) {
        if (!insertedConnections.contains(r.connectionId)) continue;
        await db.into(db.reminders).insert(r, mode: InsertMode.insertOrIgnore);
        report._ins('reminders');
      }

      final customIds = await ids(db.customReminders, (c) => c.id);
      for (final r in p.customReminders) {
        final conn = r.connectionId == null ? null : connMap[r.connectionId];
        if (customIds.contains(r.id) ||
            (r.connectionId != null && conn == null)) {
          report._skip('customReminders');
          continue;
        }
        await db
            .into(db.customReminders)
            .insert(r.copyWith(connectionId: Value(conn)));
        report._ins('customReminders');
      }

      final eventIds = await ids(db.timelineEvents, (e) => e.id);
      for (final e in p.events) {
        if (eventIds.contains(e.id)) {
          report._skip('timelineEvents');
          continue;
        }
        final conn = e.connectionId == null ? null : connMap[e.connectionId];
        await db
            .into(db.timelineEvents)
            .insert(e.copyWith(connectionId: Value(conn)));
        report._ins('timelineEvents');
      }

      final attachmentIds = await ids(db.attachments, (a) => a.id);
      for (final a in p.attachments) {
        final conn = connMap[a.connectionId];
        if (conn == null || attachmentIds.contains(a.id)) {
          report._skip('attachments');
          continue;
        }
        final target = switch (a.targetType) {
          AttachmentTarget.connection => conn,
          AttachmentTarget.recharge => rechargeMap[a.targetId],
          AttachmentTarget.bill => billMap[a.targetId],
          AttachmentTarget.payment => paymentMap[a.targetId],
        };
        if (target == null) {
          report._skip('attachments');
          continue;
        }
        await db
            .into(db.attachments)
            .insert(a.copyWith(connectionId: conn, targetId: target));
        report._ins('attachments');
      }

      // Plan presets: added unless one with the same id is already here;
      // an operator missing on this phone becomes "any operator".
      final presetIds = await ids(db.planPresets, (x) => x.id);
      for (final pp in p.planPresets) {
        if (!presetIds.add(pp.id)) {
          report._skip('planPresets');
          continue;
        }
        final provider = pp.providerId;
        await db
            .into(db.planPresets)
            .insert(
              provider != null && !providerRows.containsKey(provider)
                  ? pp.copyWith(providerId: const Value(null))
                  : pp,
            );
        report._ins('planPresets');
      }

      await db
          .into(db.timelineEvents)
          .insert(
            TimelineEventsCompanion.insert(
              id: newId(),
              type: TimelineEventType.backupRestored,
              title: TimelineEventType.backupRestored.label,
              detail: Value(
                '${report.totalInserted} records restored '
                '(${mode == RestoreMode.replace ? 'replaced device data' : 'merged'})',
              ),
              occurredAt: DateTime.now(),
            ),
          );
    });

    // Files are written after the transaction commits. Missing files are
    // simply shown as "file missing" in the app.
    if (storage != null) {
      for (final entry in doc.files.entries) {
        if (await storage!.exists(entry.key)) continue;
        await storage!.writeBytes(
          entry.value,
          folder: '',
          relativePath: entry.key,
        );
        report.filesRestored++;
      }
    }
    return report;
  }

  /// Deletes every record and stored file (Settings → Erase all data).
  /// Bundled providers stay, with archive flags reset.
  Future<void> eraseAll() async {
    final paths = <String>[
      for (final a in await db.select(db.attachments).get()) a.relativePath,
      for (final o in await db.select(db.owners).get()) ?o.photoPath,
      for (final pr in await db.select(db.providers).get()) ?pr.customLogoPath,
    ];
    await db.transaction(_wipe);
    if (storage != null) {
      for (final p in paths) {
        await storage!.delete(p);
      }
    }
  }

  Future<void> _wipe() async {
    await db.delete(db.planPresets).go();
    await db.delete(db.attachments).go();
    await db.delete(db.timelineEvents).go();
    await db.delete(db.customReminders).go();
    await db.delete(db.reminders).go();
    await db.delete(db.smsImports).go();
    await db.delete(db.payments).go();
    await db.delete(db.bills).go();
    await db.delete(db.recharges).go();
    await db.delete(db.billingPlans).go();
    await db.delete(db.lineDetails).go();
    await db.delete(db.simDetails).go();
    await db.delete(db.connections).go();
    await (db.delete(db.providers)..where((t) => t.isCustom.equals(true))).go();
    await db
        .update(db.providers)
        .write(
          const ProvidersCompanion(
            isArchived: Value(false),
            customLogoPath: Value(null),
          ),
        );
    await db.delete(db.devices).go();
    await db.delete(db.owners).go();
  }

  static final _columnDefaults = <String, Map<String, dynamic>>{
    'recharges': {'planType': RechargePlanType.combo.name, 'autoRenew': false},
  };

  _Parsed _parse(BackupDocument doc) {
    List<T> rows<T>(String table, T Function(Map<String, dynamic>) f) {
      final out = <T>[];
      final list = doc.tables[table] ?? const [];
      // Columns added after schema 1 get their defaults in older backups.
      final defaults = _columnDefaults[table] ?? const {};
      for (var i = 0; i < list.length; i++) {
        try {
          out.add(f({...defaults, ...list[i]}));
        } catch (e) {
          throw BackupFormatException(
            'Record ${i + 1} in "$table" could not be read. The backup may be damaged.',
          );
        }
      }
      return out;
    }

    return _Parsed(
      owners: rows('owners', Owner.fromJson),
      devices: rows('devices', Device.fromJson),
      providers: rows('providers', TelecomProvider.fromJson),
      connections: rows('connections', Connection.fromJson),
      sims: rows('simDetails', SimDetail.fromJson),
      lines: rows('lineDetails', LineDetail.fromJson),
      billingPlans: rows('billingPlans', BillingPlan.fromJson),
      recharges: rows('recharges', Recharge.fromJson),
      bills: rows('bills', Bill.fromJson),
      payments: rows('payments', Payment.fromJson),
      reminders: rows('reminders', Reminder.fromJson),
      customReminders: rows('customReminders', CustomReminder.fromJson),
      events: rows('timelineEvents', TimelineEvent.fromJson),
      attachments: rows('attachments', Attachment.fromJson),
      planPresets: rows('planPresets', PlanPreset.fromJson),
    );
  }
}

class _Parsed {
  _Parsed({
    required this.owners,
    required this.devices,
    required this.providers,
    required this.connections,
    required this.sims,
    required this.lines,
    required this.billingPlans,
    required this.recharges,
    required this.bills,
    required this.payments,
    required this.reminders,
    required this.customReminders,
    required this.events,
    required this.attachments,
    required this.planPresets,
  });

  final List<Owner> owners;
  final List<Device> devices;
  final List<TelecomProvider> providers;
  final List<Connection> connections;
  final List<SimDetail> sims;
  final List<LineDetail> lines;
  final List<BillingPlan> billingPlans;
  final List<Recharge> recharges;
  final List<Bill> bills;
  final List<Payment> payments;
  final List<Reminder> reminders;
  final List<CustomReminder> customReminders;
  final List<TimelineEvent> events;
  final List<Attachment> attachments;
  final List<PlanPreset> planPresets;
}
