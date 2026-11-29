import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/utilities/local_date.dart';

void main() {
  group('LocalDate', () {
    test('parses and prints ISO dates', () {
      final d = LocalDate.parse('2026-03-09');
      expect(d.year, 2026);
      expect(d.month, 3);
      expect(d.day, 9);
      expect(d.toIso(), '2026-03-09');
    });

    test('rejects impossible dates', () {
      expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
      expect(() => LocalDate.parse('2026-13-01'), throwsFormatException);
      expect(() => LocalDate.parse('29/02/2024'), throwsFormatException);
      expect(LocalDate.tryParse('nope'), isNull);
    });

    test('addDays crosses month and year boundaries', () {
      expect(LocalDate(2026, 1, 31).addDays(1), LocalDate(2026, 2, 1));
      expect(LocalDate(2026, 12, 31).addDays(1), LocalDate(2027, 1, 1));
      expect(LocalDate(2026, 3, 1).addDays(-1), LocalDate(2026, 2, 28));
    });

    test('leap years', () {
      expect(LocalDate.isLeapYear(2024), isTrue);
      expect(LocalDate.isLeapYear(2026), isFalse);
      expect(LocalDate.isLeapYear(1900), isFalse);
      expect(LocalDate.isLeapYear(2000), isTrue);
      expect(LocalDate(2028, 2, 28).addDays(1), LocalDate(2028, 2, 29));
      expect(LocalDate(2027, 2, 28).addDays(1), LocalDate(2027, 3, 1));
    });

    test('addMonths clamps to month end', () {
      expect(LocalDate(2026, 1, 31).addMonths(1), LocalDate(2026, 2, 28));
      expect(LocalDate(2028, 1, 31).addMonths(1), LocalDate(2028, 2, 29));
      expect(LocalDate(2026, 11, 30).addMonths(3), LocalDate(2027, 2, 28));
      expect(LocalDate(2026, 5, 15).addMonths(-6), LocalDate(2025, 11, 15));
    });

    test('daysUntil is DST-proof', () {
      // Spans the EU and US DST changes; UTC arithmetic means no 23/25h days.
      expect(LocalDate(2026, 3, 1).daysUntil(LocalDate(2026, 4, 1)), 31);
      expect(LocalDate(2026, 10, 20).daysUntil(LocalDate(2026, 11, 10)), 21);
      expect(LocalDate(2026, 1, 10).daysUntil(LocalDate(2026, 1, 1)), -9);
    });

    test('fromDateTime uses the DateTime own calendar date', () {
      // 23:30 local should still be that local day, not "tomorrow in UTC".
      final late = DateTime(2026, 6, 30, 23, 30);
      expect(LocalDate.fromDateTime(late), LocalDate(2026, 6, 30));
      final utc = DateTime.utc(2026, 6, 30, 23, 30);
      expect(LocalDate.fromDateTime(utc), LocalDate(2026, 6, 30));
    });

    test('ordering and equality', () {
      final a = LocalDate(2026, 1, 1);
      final b = LocalDate(2026, 1, 2);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a, LocalDate.parse('2026-01-01'));
      expect({a, LocalDate(2026, 1, 1)}.length, 1);
      expect(LocalDate.max(a, b), b);
    });
  });
}
