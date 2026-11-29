/// A calendar date with no time-of-day and no time zone.
///
/// Recharge validity is a calendar concept ("valid till 28 Jan"), so storing
/// it as an instant would invite off-by-one errors whenever the device time
/// zone or daylight-saving offset changes. All arithmetic here is done on UTC
/// midnights, which never observe DST, and the result is always a whole date.
class LocalDate implements Comparable<LocalDate> {
  LocalDate(int year, int month, int day)
    : this._fromUtc(DateTime.utc(year, month, day));

  LocalDate._fromUtc(DateTime utc)
    : year = utc.year,
      month = utc.month,
      day = utc.day;

  /// The calendar date of [dateTime] as seen in its own zone (local or UTC).
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  /// Today's date in the device's local time zone.
  factory LocalDate.today([DateTime Function()? clock]) =>
      LocalDate.fromDateTime((clock ?? DateTime.now)());

  /// Parses `YYYY-MM-DD`. Throws [FormatException] on anything else,
  /// including impossible dates such as `2026-02-30`.
  factory LocalDate.parse(String value) {
    final match = _isoPattern.firstMatch(value.trim());
    if (match == null) {
      throw FormatException('Expected YYYY-MM-DD', value);
    }
    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);
    final date = LocalDate(y, m, d);
    if (date.year != y || date.month != m || date.day != d) {
      throw FormatException('Not a real calendar date', value);
    }
    return date;
  }

  static LocalDate? tryParse(String? value) {
    if (value == null) return null;
    try {
      return LocalDate.parse(value);
    } on FormatException {
      return null;
    }
  }

  static final _isoPattern = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  /// Midnight at the start of this date in the device's local zone.
  DateTime toLocalDateTime() => DateTime(year, month, day);

  LocalDate addDays(int days) =>
      LocalDate._fromUtc(DateTime.utc(year, month, day + days));

  /// Adds calendar months, clamping to the last day of the target month
  /// (31 Jan + 1 month = 28/29 Feb, never 2/3 Mar).
  LocalDate addMonths(int months) {
    final totalMonths = (year * 12 + (month - 1)) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = totalMonths % 12 + 1;
    final lastDay = daysInMonth(targetYear, targetMonth);
    return LocalDate(targetYear, targetMonth, day > lastDay ? lastDay : day);
  }

  /// Whole days from this date to [other]; positive when [other] is later.
  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  bool isBefore(LocalDate other) => compareTo(other) < 0;
  bool isAfter(LocalDate other) => compareTo(other) > 0;
  bool isSameOrBefore(LocalDate other) => compareTo(other) <= 0;
  bool isSameOrAfter(LocalDate other) => compareTo(other) >= 0;

  /// First day of this date's month.
  LocalDate get startOfMonth => LocalDate(year, month, 1);

  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

  static LocalDate max(LocalDate a, LocalDate b) => a.isAfter(b) ? a : b;
  static LocalDate min(LocalDate a, LocalDate b) => a.isBefore(b) ? a : b;

  /// `YYYY-MM-DD`, which also sorts correctly as a string in SQLite.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
