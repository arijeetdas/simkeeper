import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/recharge/domain/expiry_calculator.dart';
import 'package:simkeeper/shared/models/enums.dart';

void main() {
  const calc = ExpiryCalculator();
  const calcNextDay = ExpiryCalculator(countRechargeDay: false);

  group('ExpiryCalculator', () {
    test('28-day plan counts the recharge day as day 1', () {
      expect(
        calc.compute(
          rechargeDate: LocalDate(2026, 1, 1),
          kind: ValidityKind.days,
          value: 28,
        ),
        LocalDate(2026, 1, 28),
      );
    });

    test('1-day plan expires the same day', () {
      expect(
        calc.compute(
          rechargeDate: LocalDate(2026, 5, 5),
          kind: ValidityKind.days,
          value: 1,
        ),
        LocalDate(2026, 5, 5),
      );
    });

    test('next-day counting adds one more day', () {
      expect(
        calcNextDay.compute(
          rechargeDate: LocalDate(2026, 1, 1),
          kind: ValidityKind.days,
          value: 28,
        ),
        LocalDate(2026, 1, 29),
      );
    });

    test('84-day plan across a month and year boundary', () {
      expect(
        calc.compute(
          rechargeDate: LocalDate(2026, 11, 15),
          kind: ValidityKind.days,
          value: 84,
        ),
        LocalDate(2027, 2, 6),
      );
    });

    test('365-day plan across a leap day', () {
      expect(
        calc.compute(
          rechargeDate: LocalDate(2027, 6, 1),
          kind: ValidityKind.days,
          value: 365,
        ),
        // 2028 is a leap year, so 365 days from 1 Jun 2027 ends 30 May 2028.
        LocalDate(2028, 5, 30),
      );
    });

    test('monthly validity clamps at month end', () {
      expect(
        calc.compute(
          rechargeDate: LocalDate(2026, 1, 31),
          kind: ValidityKind.months,
          value: 1,
        ),
        LocalDate(2026, 2, 27),
      );
      expect(
        calcNextDay.compute(
          rechargeDate: LocalDate(2028, 1, 31),
          kind: ValidityKind.months,
          value: 1,
        ),
        LocalDate(2028, 2, 29),
      );
    });

    test('manual date override is returned as-is', () {
      expect(
        calc.compute(
          rechargeDate: LocalDate(2026, 1, 1),
          kind: ValidityKind.manualDate,
          manualDate: LocalDate(2026, 3, 3),
        ),
        LocalDate(2026, 3, 3),
      );
    });

    test('manual date before recharge is rejected', () {
      expect(
        () => calc.compute(
          rechargeDate: LocalDate(2026, 1, 10),
          kind: ValidityKind.manualDate,
          manualDate: LocalDate(2026, 1, 9),
        ),
        throwsArgumentError,
      );
    });

    test('unlimited and no-expiry plans have no expiry', () {
      for (final kind in [ValidityKind.unlimited, ValidityKind.noExpiry]) {
        expect(
          calc.compute(rechargeDate: LocalDate(2026, 1, 1), kind: kind),
          isNull,
        );
      }
    });

    test('invalid validity values are rejected', () {
      expect(
        () => calc.compute(
          rechargeDate: LocalDate(2026, 1, 1),
          kind: ValidityKind.days,
          value: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => calc.compute(
          rechargeDate: LocalDate(2026, 1, 1),
          kind: ValidityKind.days,
        ),
        throwsArgumentError,
      );
    });

    test('daysBetween is the inverse of compute', () {
      final start = LocalDate(2026, 2, 10);
      for (final days in [1, 28, 56, 84, 365]) {
        final end = calc.compute(
          rechargeDate: start,
          kind: ValidityKind.days,
          value: days,
        )!;
        expect(calc.daysBetween(start, end), days);
      }
    });
  });

  group('ValidityRules.statusOf', () {
    const rules = ValidityRules(expiringSoonDays: 7);
    final today = LocalDate(2026, 6, 15);

    ValidityWindow w(LocalDate start, LocalDate? end) =>
        ValidityWindow(start: start, end: end);

    test('active, expiring soon, expired, upcoming, unlimited', () {
      expect(
        rules.statusOf(w(LocalDate(2026, 6, 1), LocalDate(2026, 7, 1)), today),
        ValidityStatus.active,
      );
      expect(
        rules.statusOf(w(LocalDate(2026, 6, 1), LocalDate(2026, 6, 22)), today),
        ValidityStatus.expiringSoon,
      );
      expect(
        rules.statusOf(w(LocalDate(2026, 6, 1), LocalDate(2026, 6, 15)), today),
        ValidityStatus.expiringSoon,
        reason: 'expiry day itself is still valid',
      );
      expect(
        rules.statusOf(w(LocalDate(2026, 5, 1), LocalDate(2026, 6, 14)), today),
        ValidityStatus.expired,
      );
      expect(
        rules.statusOf(
          w(LocalDate(2026, 6, 16), LocalDate(2026, 7, 16)),
          today,
        ),
        ValidityStatus.upcoming,
      );
      expect(
        rules.statusOf(w(LocalDate(2026, 1, 1), null), today),
        ValidityStatus.unlimited,
      );
    });
  });

  group('ValidityRules.coverage', () {
    const rules = ValidityRules(expiringSoonDays: 7);
    final today = LocalDate(2026, 6, 15);

    ValidityWindow w(LocalDate start, LocalDate? end) =>
        ValidityWindow(start: start, end: end);

    test('no recharges', () {
      expect(rules.coverage(const [], today).status, ValidityStatus.none);
    });

    test('single active recharge', () {
      final c = rules.coverage([
        w(LocalDate(2026, 6, 1), LocalDate(2026, 6, 28)),
      ], today);
      expect(c.status, ValidityStatus.active);
      expect(c.expiry, LocalDate(2026, 6, 28));
      expect(c.daysLeft, 13);
    });

    test('expired recharge reports negative days', () {
      final c = rules.coverage([
        w(LocalDate(2026, 5, 1), LocalDate(2026, 5, 28)),
      ], today);
      expect(c.status, ValidityStatus.expired);
      expect(c.daysLeft, -18);
    });

    test('queued advance recharge extends coverage', () {
      final c = rules.coverage([
        w(LocalDate(2026, 5, 22), LocalDate(2026, 6, 18)),
        w(LocalDate(2026, 6, 19), LocalDate(2026, 7, 16)),
      ], today);
      expect(c.status, ValidityStatus.active);
      expect(c.expiry, LocalDate(2026, 7, 16));
    });

    test('queued recharge after a gap does not extend coverage', () {
      final c = rules.coverage([
        w(LocalDate(2026, 5, 22), LocalDate(2026, 6, 18)),
        w(LocalDate(2026, 6, 25), LocalDate(2026, 7, 22)),
      ], today);
      expect(c.status, ValidityStatus.expiringSoon);
      expect(c.expiry, LocalDate(2026, 6, 18));
      expect(c.nextStart, LocalDate(2026, 6, 25));
    });

    test('the most recent recharge defines validity', () {
      // A newer, shorter plan replaces the older one: the screen must show
      // the same expiry as the recharge the user just saved.
      final c = rules.coverage([
        w(LocalDate(2026, 6, 1), LocalDate(2026, 8, 23)),
        w(LocalDate(2026, 6, 10), LocalDate(2026, 6, 16)),
      ], today);
      expect(c.expiry, LocalDate(2026, 6, 16));
      expect(c.status, ValidityStatus.expiringSoon);
    });

    test('same-day recharges: the one recorded last wins', () {
      final c = rules.coverage([
        ValidityWindow(
          start: LocalDate(2026, 6, 10),
          end: LocalDate(2026, 7, 7),
          recordedAt: DateTime(2026, 6, 10, 9),
        ),
        ValidityWindow(
          start: LocalDate(2026, 6, 10),
          end: LocalDate(2026, 9, 1),
          recordedAt: DateTime(2026, 6, 10, 18),
        ),
      ], today);
      expect(c.expiry, LocalDate(2026, 9, 1));
    });

    test('unlimited validity wins', () {
      final c = rules.coverage([
        w(LocalDate(2026, 1, 1), LocalDate(2026, 1, 28)),
        w(LocalDate(2026, 2, 1), null),
      ], today);
      expect(c.status, ValidityStatus.unlimited);
    });

    test('only future recharges = upcoming', () {
      final c = rules.coverage([
        w(LocalDate(2026, 7, 1), LocalDate(2026, 7, 28)),
      ], today);
      expect(c.status, ValidityStatus.upcoming);
      expect(c.nextStart, LocalDate(2026, 7, 1));
    });
  });

  test('describeDaysLeft', () {
    expect(describeDaysLeft(0), 'Expires today');
    expect(describeDaysLeft(1), '1 day left');
    expect(describeDaysLeft(5), '5 days left');
    expect(describeDaysLeft(-1), 'Expired yesterday');
    expect(describeDaysLeft(-4), 'Expired 4 days ago');
  });

  group('working back from an expiry date', () {
    for (final countDay in [true, false]) {
      test('round-trips for days and months (count day 1: $countDay)', () {
        final calc = ExpiryCalculator(countRechargeDay: countDay);
        for (var offset = 0; offset < 400; offset += 7) {
          final start = LocalDate(2026, 1, 1).addDays(offset);
          for (final (kind, n) in [
            (ValidityKind.days, 28),
            (ValidityKind.days, 84),
            (ValidityKind.months, 1),
            (ValidityKind.months, 12),
          ]) {
            final expiry = calc.compute(
              rechargeDate: start,
              kind: kind,
              value: n,
            )!;
            final back = calc.startFor(expiry: expiry, kind: kind, value: n);
            expect(
              calc.compute(rechargeDate: back, kind: kind, value: n),
              expiry,
              reason: '$kind $n from $start',
            );
          }
        }
      });
    }

    test('28 days ending on 28 Jan started on 1 Jan', () {
      const calc = ExpiryCalculator();
      expect(
        calc.startFor(
          expiry: LocalDate(2026, 1, 28),
          kind: ValidityKind.days,
          value: 28,
        ),
        LocalDate(2026, 1, 1),
      );
    });
  });
}
