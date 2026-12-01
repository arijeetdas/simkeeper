import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/payments/domain/billing_schedule.dart';
import 'package:simkeeper/shared/models/enums.dart';

void main() {
  group('BillingSchedule', () {
    test('monthly due dates keep the anchor day and clamp at month end', () {
      final s = BillingSchedule(
        cycle: BillingCycle.monthly,
        nextDueDate: LocalDate(2026, 1, 31),
      );
      expect(s.upcoming(4), [
        LocalDate(2026, 1, 31),
        LocalDate(2026, 2, 28),
        LocalDate(2026, 3, 31),
        LocalDate(2026, 4, 30),
      ]);
      expect(s.advance(LocalDate(2026, 1, 31)), LocalDate(2026, 2, 28));
    });

    test('quarterly, yearly and custom-day cycles', () {
      expect(
        BillingSchedule(
          cycle: BillingCycle.quarterly,
          nextDueDate: LocalDate(2026, 11, 5),
        ).advance(LocalDate(2026, 11, 5)),
        LocalDate(2027, 2, 5),
      );
      expect(
        BillingSchedule(
          cycle: BillingCycle.yearly,
          nextDueDate: LocalDate(2028, 2, 29),
        ).advance(LocalDate(2028, 2, 29)),
        LocalDate(2029, 2, 28),
      );
      final custom = BillingSchedule(
        cycle: BillingCycle.customDays,
        cycleDays: 28,
        nextDueDate: LocalDate(2026, 12, 20),
      );
      expect(custom.upcoming(2).last, LocalDate(2027, 1, 17));
    });

    test('bill date uses the lead days', () {
      expect(
        BillingSchedule(
          cycle: BillingCycle.monthly,
          nextDueDate: LocalDate(2026, 3, 5),
          billLeadDays: 10,
        ).nextBillDate,
        LocalDate(2026, 2, 23),
      );
    });

    test('monthly equivalent of different cycles', () {
      final monthly = BillingSchedule(
        cycle: BillingCycle.monthly,
        nextDueDate: LocalDate(2026, 1, 1),
      );
      final yearly = BillingSchedule(
        cycle: BillingCycle.yearly,
        nextDueDate: LocalDate(2026, 1, 1),
      );
      expect(monthlyEquivalent(99900, monthly.averageCycleDays), 99900);
      expect(monthlyEquivalent(1198800, yearly.averageCycleDays), 99900);
      // 28-day prepaid pack ≈ 1.087 months, rounded to whole rupees
      expect(monthlyEquivalent(29900, 28), 32500);
    });
  });

  group('statuses', () {
    final today = LocalDate(2026, 6, 15);

    test('bill state: pending, partial, paid, overdue, waived, refunds', () {
      BillState st(
        List<(PaymentKind, int)> pays, {
        LocalDate? due,
        bool waived = false,
      }) => billState(
        amount: 100000,
        dueDate: due ?? LocalDate(2026, 6, 20),
        isWaived: waived,
        payments: pays,
        today: today,
      );
      expect(st(const []).status, BillStatus.pending);
      expect(st(const []).outstanding, 100000);
      final partial = st(const [(PaymentKind.payment, 40000)]);
      expect(partial.status, BillStatus.partiallyPaid);
      expect(partial.outstanding, 60000);
      expect(
        st(const [(PaymentKind.payment, 40000), (PaymentKind.payment, 60000)])
            .status,
        BillStatus.paid,
      );
      expect(
        st(const [
          (PaymentKind.payment, 40000),
        ], due: LocalDate(2026, 6, 10)).status,
        BillStatus.overdue,
      );
      final refunded = st(const [
        (PaymentKind.payment, 100000),
        (PaymentKind.refund, 20000),
      ]);
      expect(refunded.status, BillStatus.partiallyPaid);
      expect(refunded.paid, 80000);
      final waived = st(const [], waived: true, due: LocalDate(2026, 1, 1));
      expect(waived.status, BillStatus.waived);
      expect(waived.outstanding, 0);
      expect(st(const [(PaymentKind.payment, 120000)]).outstanding, 0);
    });

    test('billing status: active, due soon, overdue, unknown', () {
      expect(
        billingStatus(
          nextDueDate: LocalDate(2026, 7, 1),
          oldestOutstandingDue: null,
          today: today,
        ),
        ConnectionStatus.active,
      );
      expect(
        billingStatus(
          nextDueDate: LocalDate(2026, 6, 20),
          oldestOutstandingDue: null,
          today: today,
        ),
        ConnectionStatus.dueSoon,
      );
      expect(
        billingStatus(
          nextDueDate: LocalDate(2026, 7, 10),
          oldestOutstandingDue: LocalDate(2026, 6, 10),
          today: today,
        ),
        ConnectionStatus.overdue,
      );
      expect(
        billingStatus(
          nextDueDate: null,
          oldestOutstandingDue: null,
          today: today,
        ),
        ConnectionStatus.unknown,
      );
    });

    test('manual status wins; expired recharge is not deactivation', () {
      expect(
        resolveStatus(
          service: ServiceStatus.suspended,
          derived: ConnectionStatus.active,
        ),
        ConnectionStatus.suspended,
      );
      expect(
        resolveStatus(
          service: ServiceStatus.active,
          derived: ConnectionStatus.expired,
        ),
        ConnectionStatus.expired,
      );
      expect(prepaidStatus(ValidityStatus.expired), ConnectionStatus.expired);
      expect(prepaidStatus(ValidityStatus.unlimited), ConnectionStatus.active);
      expect(prepaidStatus(ValidityStatus.none), ConnectionStatus.unknown);
    });
  });
}
