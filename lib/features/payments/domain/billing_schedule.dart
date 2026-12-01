import '../../../core/utilities/local_date.dart';
import '../../../shared/models/enums.dart';

/// Billing-cycle arithmetic for broadband and postpaid connections.
///
/// Broadband doesn't have "validity" — it has a due date that repeats every
/// cycle. The stored `nextDueDate` is the anchor; paying a bill moves it on
/// by one cycle.
class BillingSchedule {
  const BillingSchedule({
    required this.cycle,
    required this.nextDueDate,
    this.cycleDays,
    this.billLeadDays = 7,
  });

  final BillingCycle cycle;
  final int? cycleDays;
  final LocalDate nextDueDate;
  final int billLeadDays;

  int get _customDays {
    final d = cycleDays ?? 30;
    return d < 1 ? 1 : d;
  }

  /// The due date one cycle after [from]. Month-based cycles keep the
  /// original day of month where possible (31 Jan → 28 Feb → 31 Mar is not
  /// guaranteed; we clamp each step from the anchor instead).
  LocalDate advance(LocalDate from, [int cycles = 1]) {
    if (cycle == BillingCycle.customDays) {
      return from.addDays(_customDays * cycles);
    }
    return from.addMonths(cycle.months * cycles);
  }

  /// Due dates from [nextDueDate] onward, computed from the anchor each time
  /// so month-end clamping doesn't drift (31 Jan, 28 Feb, 31 Mar, 30 Apr…).
  List<LocalDate> upcoming(int count) => [
    for (var i = 0; i < count; i++)
      cycle == BillingCycle.customDays
          ? nextDueDate.addDays(_customDays * i)
          : nextDueDate.addMonths(cycle.months * i),
  ];

  /// Estimated bill-generation date for the next due date.
  LocalDate get nextBillDate => nextDueDate.addDays(-billLeadDays);

  /// Average days per cycle, for normalising costs to a month.
  double get averageCycleDays => cycle == BillingCycle.customDays
      ? _customDays.toDouble()
      : cycle.months * 30.436875;
}

/// Converts a recurring amount to an estimated monthly cost over an average
/// month (30.44 days), rounded to whole currency units: an estimate, not a
/// price. A 28-day pack therefore costs about 8.7% more per month than its
/// price, because it is bought 13 times a year.
int monthlyEquivalent(int amountMinor, double cycleDays) {
  if (cycleDays <= 0) return 0;
  return roundToMajor(amountMinor * 30.436875 / cycleDays);
}

/// [minor] rounded to whole currency units (still in minor units).
int roundToMajor(num minor) => (minor / 100).round() * 100;

/// Bill state derived from its amount, due date and the payments recorded
/// against it.
///
/// Rules (also documented in docs/DATABASE.md):
/// * A waived bill owes nothing and counts as no expenditure.
/// * Paid = payments − refunds ≥ bill amount; partially paid if > 0.
/// * Unpaid or partially paid bills past their due date are overdue, but
///   [BillStatus.partiallyPaid] is kept until the due date passes so the
///   user can see progress.
class BillState {
  const BillState({
    required this.status,
    required this.paid,
    required this.outstanding,
  });

  final BillStatus status;

  /// Net amount paid against the bill (payments minus refunds), minor units.
  final int paid;

  /// What is still owed; 0 for paid or waived bills.
  final int outstanding;
}

/// A payment's signed effect on the bill / on expenditure.
int signedAmount(PaymentKind kind, int amount) =>
    kind == PaymentKind.refund ? -amount : amount;

BillState billState({
  required int amount,
  required LocalDate dueDate,
  required bool isWaived,
  required Iterable<(PaymentKind, int)> payments,
  required LocalDate today,
}) {
  final paid = payments.fold<int>(
    0,
    (sum, p) => sum + signedAmount(p.$1, p.$2),
  );
  if (isWaived) {
    return BillState(status: BillStatus.waived, paid: paid, outstanding: 0);
  }
  final outstanding = amount - paid;
  if (outstanding <= 0) {
    return BillState(status: BillStatus.paid, paid: paid, outstanding: 0);
  }
  if (dueDate.isBefore(today)) {
    return BillState(
      status: BillStatus.overdue,
      paid: paid,
      outstanding: outstanding,
    );
  }
  return BillState(
    status: paid > 0 ? BillStatus.partiallyPaid : BillStatus.pending,
    paid: paid,
    outstanding: outstanding,
  );
}

/// Billing state of a connection from its next scheduled due date and the
/// due dates of bills that still have money outstanding.
ConnectionStatus billingStatus({
  required LocalDate? nextDueDate,
  required LocalDate? oldestOutstandingDue,
  required LocalDate today,
  int dueSoonDays = 7,
}) {
  if (oldestOutstandingDue != null && oldestOutstandingDue.isBefore(today)) {
    return ConnectionStatus.overdue;
  }
  final candidates = [?nextDueDate, ?oldestOutstandingDue];
  if (candidates.isEmpty) return ConnectionStatus.unknown;
  final soonest = candidates.reduce(LocalDate.min);
  final left = today.daysUntil(soonest);
  if (left < 0) return ConnectionStatus.overdue;
  if (left <= dueSoonDays) return ConnectionStatus.dueSoon;
  return ConnectionStatus.active;
}

/// Status of a prepaid connection from its validity coverage.
ConnectionStatus prepaidStatus(ValidityStatus validity) => switch (validity) {
  ValidityStatus.active || ValidityStatus.unlimited => ConnectionStatus.active,
  ValidityStatus.expiringSoon => ConnectionStatus.expiringSoon,
  ValidityStatus.expired => ConnectionStatus.expired,
  ValidityStatus.upcoming || ValidityStatus.none => ConnectionStatus.unknown,
};

/// A service status other than active always wins: a suspension is a fact
/// the dates can't know about. An expired recharge, on the other hand, never
/// turns into "deactivated" by itself.
ConnectionStatus resolveStatus({
  required ServiceStatus service,
  required ConnectionStatus derived,
}) => switch (service) {
  ServiceStatus.active => derived,
  ServiceStatus.suspended => ConnectionStatus.suspended,
  ServiceStatus.deactivated => ConnectionStatus.deactivated,
  ServiceStatus.pendingActivation => ConnectionStatus.pendingActivation,
  ServiceStatus.unknown => ConnectionStatus.unknown,
};
