import 'package:intl/intl.dart';

import '../../features/analytics/domain/expense_ledger.dart';
import 'local_date.dart';
import 'money.dart';

/// Display formatting shared by all screens.
class Fmt {
  Fmt._();

  static final _date = DateFormat('d MMM yyyy');
  static final _dateShort = DateFormat('d MMM');
  static final _month = DateFormat('MMM yyyy');
  static final _monthShort = DateFormat('MMM');
  static final _dateTime = DateFormat('d MMM yyyy, h:mm a');

  static String date(LocalDate d) => _date.format(d.toLocalDateTime());

  static String dateShort(LocalDate d, {LocalDate? today}) =>
      (today == null || d.year == today.year ? _dateShort : _date).format(
        d.toLocalDateTime(),
      );

  static String month(LocalDate d) => _month.format(d.toLocalDateTime());
  static String monthShort(LocalDate d) =>
      _monthShort.format(d.toLocalDateTime());
  static String dateTime(DateTime d) => _dateTime.format(d.toLocal());

  /// "Today", "Tomorrow", "in 5 days", "3 days ago".
  static String relative(LocalDate d, LocalDate today) {
    final n = today.daysUntil(d);
    if (n == 0) return 'Today';
    if (n == 1) return 'Tomorrow';
    if (n == -1) return 'Yesterday';
    if (n > 1) return 'in $n days';
    return '${-n} days ago';
  }

  /// 540 → "9:00 AM".
  static String minutes(int minutes) =>
      DateFormat.jm().format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

  static String money(int minor, String currency) =>
      Money.formatMinor(minor, currency);

  /// "₹1,200 + $15" — never converts between currencies.
  static String totals(MoneyTotals t, {String empty = '—'}) {
    final parts = t.sorted
        .map((e) => Money.formatMinor(e.value, e.key))
        .toList();
    return parts.isEmpty ? empty : parts.join(' + ');
  }

  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
}
