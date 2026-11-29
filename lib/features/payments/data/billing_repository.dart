import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/value_ids.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/utilities/money.dart';
import '../../../shared/models/enums.dart';
import '../../activity/data/timeline_repository.dart';
import '../../connections/data/connection_repository.dart';

/// Bills and payments for billed connections.
class BillingRepository {
  BillingRepository(this.db)
    : timeline = TimelineRepository(db),
      connections = ConnectionRepository(db);

  final AppDatabase db;
  final TimelineRepository timeline;
  final ConnectionRepository connections;

  Future<Bill?> billById(String id) =>
      (db.select(db.bills)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Payment?> paymentById(String id) =>
      (db.select(db.payments)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// A bill already recorded for this connection and due date, if any.
  Future<Bill?> billForDueDate(String connectionId, LocalDate dueDate) =>
      (db.select(db.bills)..where(
            (t) =>
                t.connectionId.equals(connectionId) &
                t.dueDate.equals(dueDate.toIso()),
          ))
          .getSingleOrNull();

  // ---------------------------------------------------------------- bills

  /// Records a bill. If it is for the plan's current due date (or later),
  /// the plan's next due date moves on by one cycle. Older bills are never
  /// touched.
  Future<String> addBill(BillsCompanion bill) async {
    final id = idOrNew(bill.id);
    final now = DateTime.now();
    await db.transaction(() async {
      await db
          .into(db.bills)
          .insert(
            bill.copyWith(
              id: Value(id),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await connections.advanceDueDatePast(
        bill.connectionId.value,
        bill.dueDate.value,
      );
      await timeline.log(
        connectionId: bill.connectionId.value,
        type: TimelineEventType.billAdded,
        amount: bill.amount.value,
        currency: bill.currency.present ? bill.currency.value : 'INR',
        relatedId: id,
        detail: 'Due ${bill.dueDate.value.toIso()}',
      );
    });
    return id;
  }

  Future<void> updateBill(String id, BillsCompanion patch) async {
    await db.transaction(() async {
      final before = await billById(id);
      if (before == null) return;
      await (db.update(db.bills)..where((t) => t.id.equals(id))).write(
        patch.copyWith(
          id: const Value.absent(),
          connectionId: const Value.absent(),
          createdAt: const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
      final after = (await billById(id))!;
      await timeline.log(
        connectionId: after.connectionId,
        type: TimelineEventType.billUpdated,
        relatedId: id,
        amount: after.amount,
        currency: after.currency,
        previousValue: _billText(before),
        newValue: _billText(after),
      );
    });
  }

  Future<void> setWaived(String id, bool waived) =>
      updateBill(id, BillsCompanion(isWaived: Value(waived)));

  /// Deleting a bill keeps its payments as unlinked payments, so recorded
  /// spending doesn't silently disappear.
  Future<void> deleteBill(String id) async {
    await db.transaction(() async {
      final bill = await billById(id);
      if (bill == null) return;
      await (db.update(db.payments)..where((t) => t.billId.equals(id))).write(
        const PaymentsCompanion(billId: Value(null)),
      );
      await (db.delete(db.attachments)..where(
            (t) =>
                t.targetType.equalsValue(AttachmentTarget.bill) &
                t.targetId.equals(id),
          ))
          .go();
      await (db.delete(db.bills)..where((t) => t.id.equals(id))).go();
      await timeline.log(
        connectionId: bill.connectionId,
        type: TimelineEventType.billDeleted,
        amount: bill.amount,
        currency: bill.currency,
        detail: 'Bill due ${bill.dueDate.toIso()}',
      );
    });
  }

  // ------------------------------------------------------------- payments

  /// Records a payment or refund, optionally against a bill. Several
  /// payments against one bill make it partially paid until they cover it.
  Future<String> addPayment(PaymentsCompanion payment) async {
    final id = idOrNew(payment.id);
    final now = DateTime.now();
    await db.transaction(() async {
      await db
          .into(db.payments)
          .insert(
            payment.copyWith(
              id: Value(id),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      final kind = payment.kind.present
          ? payment.kind.value
          : PaymentKind.payment;
      await timeline.log(
        connectionId: payment.connectionId.value,
        type: TimelineEventType.paymentRecorded,
        title: kind == PaymentKind.refund ? 'Refund recorded' : null,
        amount: payment.amount.value,
        currency: payment.currency.present ? payment.currency.value : 'INR',
        relatedId: id,
        detail: 'On ${payment.paymentDate.value.toIso()}',
      );
    });
    return id;
  }

  /// Pays the full outstanding amount of a bill in one go.
  Future<String> payBillInFull(
    String billId, {
    required int outstanding,
    required LocalDate on,
    String? method,
    String? reference,
    String? payerId,
  }) async {
    final bill = (await billById(billId))!;
    return addPayment(
      PaymentsCompanion.insert(
        id: newId(),
        connectionId: bill.connectionId,
        billId: Value(billId),
        amount: outstanding,
        currency: Value(bill.currency),
        paymentDate: on,
        method: Value(method),
        reference: Value(reference),
        payerId: Value(payerId),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> updatePayment(String id, PaymentsCompanion patch) async {
    await db.transaction(() async {
      final before = await paymentById(id);
      if (before == null) return;
      await (db.update(db.payments)..where((t) => t.id.equals(id))).write(
        patch.copyWith(
          id: const Value.absent(),
          connectionId: const Value.absent(),
          createdAt: const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
      final after = (await paymentById(id))!;
      await timeline.log(
        connectionId: after.connectionId,
        type: TimelineEventType.paymentUpdated,
        relatedId: id,
        amount: after.amount,
        currency: after.currency,
        previousValue: Money.formatMinor(before.amount, before.currency),
        newValue: Money.formatMinor(after.amount, after.currency),
      );
    });
  }

  Future<void> deletePayment(String id) async {
    await db.transaction(() async {
      final p = await paymentById(id);
      if (p == null) return;
      await (db.delete(db.attachments)..where(
            (t) =>
                t.targetType.equalsValue(AttachmentTarget.payment) &
                t.targetId.equals(id),
          ))
          .go();
      await (db.delete(db.payments)..where((t) => t.id.equals(id))).go();
      await timeline.log(
        connectionId: p.connectionId,
        type: TimelineEventType.paymentDeleted,
        amount: p.amount,
        currency: p.currency,
      );
    });
  }

  /// Possible duplicates: same reference, or same connection + date + amount.
  Future<List<Payment>> findDuplicatePayments({
    required String connectionId,
    required LocalDate date,
    required int amount,
    String? reference,
    String? excludeId,
  }) async {
    final rows = await (db.select(
      db.payments,
    )..where((t) => t.connectionId.equals(connectionId))).get();
    final ref = reference?.trim().toLowerCase();
    return rows.where((p) {
      if (p.id == excludeId) return false;
      final sameRef =
          ref != null &&
          ref.isNotEmpty &&
          p.reference?.trim().toLowerCase() == ref;
      return sameRef || (p.paymentDate == date && p.amount == amount);
    }).toList();
  }

  static String _billText(Bill b) =>
      '${Money.formatMinor(b.amount, b.currency)} due ${b.dueDate.toIso()}'
      '${b.isWaived ? ' (waived)' : ''}';
}
