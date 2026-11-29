import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/value_ids.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/utilities/money.dart';
import '../../../shared/models/enums.dart';
import '../../activity/data/timeline_repository.dart';
import '../domain/expiry_calculator.dart';

class RechargeRepository {
  RechargeRepository(this.db) : timeline = TimelineRepository(db);

  final AppDatabase db;
  final TimelineRepository timeline;

  Future<Recharge?> byId(String id) => (db.select(
    db.recharges,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<Recharge>> watchAll() => (db.select(
    db.recharges,
  )..orderBy([(t) => OrderingTerm.desc(t.rechargeDate)])).watch();

  /// Existing recharges that look like the same transaction: identical
  /// transaction reference, or same connection + date + amount.
  Future<List<Recharge>> findDuplicates({
    required String connectionId,
    required LocalDate rechargeDate,
    required int amount,
    String? transactionRef,
    String? excludeId,
  }) async {
    final rows = await (db.select(
      db.recharges,
    )..where((t) => t.connectionId.equals(connectionId))).get();
    final ref = transactionRef?.trim().toLowerCase();
    return rows.where((r) {
      if (r.id == excludeId) return false;
      final sameRef =
          ref != null &&
          ref.isNotEmpty &&
          r.transactionRef?.trim().toLowerCase() == ref;
      final sameDay = r.rechargeDate == rechargeDate && r.amount == amount;
      return sameRef || sameDay;
    }).toList();
  }

  /// Adds a new recharge. Earlier recharges are never modified.
  Future<String> add(RechargesCompanion recharge) async {
    final id = idOrNew(recharge.id);
    final now = DateTime.now();
    final row = recharge.copyWith(
      id: Value(id),
      createdAt: Value(now),
      updatedAt: Value(now),
      isUnlimited: Value(recharge.validityKind.value == ValidityKind.unlimited),
    );
    await db.transaction(() async {
      await db.into(db.recharges).insert(row);
      final source = recharge.source.present
          ? recharge.source.value
          : RecordSource.manual;
      await timeline.log(
        connectionId: recharge.connectionId.value,
        type: source == RecordSource.sms
            ? TimelineEventType.imported
            : TimelineEventType.rechargeAdded,
        amount: recharge.amount.value,
        currency: recharge.currency.present ? recharge.currency.value : 'INR',
        relatedId: id,
        detail: _describe(
          recharge.rechargeDate.value,
          recharge.expiryDate.present ? recharge.expiryDate.value : null,
        ),
      );
    });
    return id;
  }

  /// Records the next period of every auto-renewing plan that has run out.
  ///
  /// For each active connection whose most recent recharge has [Recharge.
  /// autoRenew] on and ended before [today], the same plan (amount,
  /// validity, benefits, payer, expiry time) is added starting the day after
  /// it ended, repeating until a period covers [today]. Returns how many
  /// recharges were added.
  Future<int> applyAutoRenewals(LocalDate today, ExpiryCalculator calc) async {
    final active = {
      for (final c in await (db.select(
        db.connections,
      )..where((t) => t.isArchived.equals(false))).get())
        c.id,
    };
    final latest = <String, Recharge>{};
    for (final r in await db.select(db.recharges).get()) {
      if (!active.contains(r.connectionId)) continue;
      final cur = latest[r.connectionId];
      final newer =
          cur == null ||
          r.rechargeDate.isAfter(cur.rechargeDate) ||
          (r.rechargeDate == cur.rechargeDate &&
              r.createdAt.isAfter(cur.createdAt));
      if (newer) latest[r.connectionId] = r;
    }
    var added = 0;
    for (var r in latest.values) {
      if (!r.autoRenew || r.expiryDate == null) continue;
      if (r.validityKind != ValidityKind.days &&
          r.validityKind != ValidityKind.months) {
        continue;
      }
      // At most a few years of catch-up, in case the app wasn't opened.
      for (var i = 0; i < 120 && r.expiryDate!.isBefore(today); i++) {
        final start = r.expiryDate!.addDays(1);
        final end = calc.compute(
          rechargeDate: start,
          kind: r.validityKind,
          value: r.validityValue,
        );
        final id = await add(
          RechargesCompanion.insert(
            id: '',
            connectionId: r.connectionId,
            amount: r.amount,
            currency: Value(r.currency),
            rechargeDate: start,
            validityKind: r.validityKind,
            validityValue: Value(r.validityValue),
            expiryDate: Value(end),
            expiryMinutes: Value(r.expiryMinutes),
            planType: Value(r.planType),
            planName: Value(r.planName),
            planDescription: Value(r.planDescription),
            dataAllowance: Value(r.dataAllowance),
            callingBenefits: Value(r.callingBenefits),
            smsBenefits: Value(r.smsBenefits),
            payerId: Value(r.payerId),
            autoRenew: const Value(true),
            source: const Value(RecordSource.autoRenew),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
        r = (await byId(id))!;
        added++;
      }
    }
    return added;
  }

  /// Edits a recharge in place (e.g. correcting a typo) and logs the change.
  Future<void> update(String id, RechargesCompanion patch) async {
    await db.transaction(() async {
      final before = await byId(id);
      if (before == null) return;
      final kind = patch.validityKind.present
          ? patch.validityKind.value
          : before.validityKind;
      await (db.update(db.recharges)..where((t) => t.id.equals(id))).write(
        patch.copyWith(
          id: const Value.absent(),
          connectionId: const Value.absent(),
          createdAt: const Value.absent(),
          updatedAt: Value(DateTime.now()),
          isUnlimited: Value(kind == ValidityKind.unlimited),
        ),
      );
      final after = (await byId(id))!;
      await timeline.log(
        connectionId: after.connectionId,
        type: TimelineEventType.rechargeUpdated,
        relatedId: id,
        amount: after.amount,
        currency: after.currency,
        previousValue:
            '${Money.formatMinor(before.amount, before.currency)} · '
            '${_describe(before.rechargeDate, before.expiryDate)}',
        newValue:
            '${Money.formatMinor(after.amount, after.currency)} · '
            '${_describe(after.rechargeDate, after.expiryDate)}',
      );
    });
  }

  Future<void> delete(String id) async {
    await db.transaction(() async {
      final r = await byId(id);
      if (r == null) return;
      await (db.delete(db.attachments)..where(
            (t) =>
                t.targetType.equalsValue(AttachmentTarget.recharge) &
                t.targetId.equals(id),
          ))
          .go();
      await (db.delete(db.recharges)..where((t) => t.id.equals(id))).go();
      await timeline.log(
        connectionId: r.connectionId,
        type: TimelineEventType.rechargeDeleted,
        amount: r.amount,
        currency: r.currency,
        detail: _describe(r.rechargeDate, r.expiryDate),
      );
    });
  }

  static String _describe(LocalDate date, LocalDate? expiry) => expiry == null
      ? 'On ${date.toIso()} · no expiry'
      : 'On ${date.toIso()} · valid till ${expiry.toIso()}';
}
