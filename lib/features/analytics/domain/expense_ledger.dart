import '../../../core/utilities/local_date.dart';
import '../../../shared/models/enums.dart';
import '../../connections/domain/connection_view.dart';
import '../../reminders/domain/reminder_planner.dart';

/// Amounts per currency. Different currencies are never added together or
/// converted (no exchange rates are available offline).
class MoneyTotals {
  MoneyTotals([Map<String, int>? values]) : values = values ?? {};

  final Map<String, int> values;

  bool get isEmpty => values.values.every((v) => v == 0);

  void add(String currency, int minor) =>
      values[currency] = (values[currency] ?? 0) + minor;

  int of(String currency) => values[currency] ?? 0;

  /// Currencies sorted by largest amount first (for display).
  List<MapEntry<String, int>> get sorted =>
      values.entries.where((e) => e.value != 0).toList()
        ..sort((a, b) => b.value.compareTo(a.value));

  MoneyTotals operator +(MoneyTotals other) {
    final out = MoneyTotals(Map.of(values));
    other.values.forEach(out.add);
    return out;
  }
}

class DateRange {
  const DateRange(this.start, this.end);

  /// Inclusive bounds.
  final LocalDate start;
  final LocalDate end;

  bool contains(LocalDate d) => d.isSameOrAfter(start) && d.isSameOrBefore(end);

  static DateRange thisMonth(LocalDate today) => DateRange(
    today.startOfMonth,
    today.startOfMonth.addMonths(1).addDays(-1),
  );

  static DateRange lastMonths(LocalDate today, int months) =>
      DateRange(today.startOfMonth.addMonths(-(months - 1)), today);

  static DateRange thisYear(LocalDate today) =>
      DateRange(LocalDate(today.year, 1, 1), LocalDate(today.year, 12, 31));

  static final allTime = DateRange(
    LocalDate(1970, 1, 1),
    LocalDate(2999, 12, 31),
  );
}

enum ExpenseSource { recharge, billPayment, otherPayment, refund }

/// One recorded money movement.
class ExpenseEntry {
  const ExpenseEntry({
    required this.connectionId,
    required this.source,
    required this.date,
    required this.amount,
    required this.currency,
    required this.connectionKind,
    required this.countryIso,
    this.ownerId,
    this.payerId,
    this.providerId,
  });

  final String connectionId;
  final ExpenseSource source;
  final LocalDate date;

  /// Signed: refunds are negative.
  final int amount;
  final String currency;
  final ConnectionKind connectionKind;
  final String countryIso;
  final String? ownerId;

  /// Who actually paid: the record's payer, else the connection's payer,
  /// else the owner.
  final String? payerId;
  final String? providerId;
}

enum ExpenseGroup {
  owner,
  payer,
  provider,
  country,
  connectionKind,
  connection,
}

/// What counts as "spending":
/// * every prepaid recharge, on its recharge date;
/// * every payment on its payment date, minus refunds on their date.
/// Bills are obligations, not spending: a bill only becomes expenditure when
/// it is paid, partial payments count as paid so far, and waived bills
/// count as nothing. Recharges don't create payment rows, so nothing is
/// counted twice.
class ExpenseLedger {
  ExpenseLedger(this.entries);

  /// Builds the ledger. Connections marked "exclude from expenses" are left
  /// out unless [includeExcluded] is set (e.g. on their own detail screen).
  factory ExpenseLedger.fromViews(
    Iterable<ConnectionView> views, {
    bool includeExcluded = false,
  }) {
    final entries = <ExpenseEntry>[];
    for (final v in views) {
      if (!includeExcluded && v.connection.excludeFromExpenses) continue;
      final c = v.connection;
      final fallbackPayer = c.payerId ?? c.ownerId;
      for (final r in v.recharges) {
        entries.add(
          ExpenseEntry(
            connectionId: c.id,
            source: ExpenseSource.recharge,
            date: r.rechargeDate,
            amount: r.amount,
            currency: r.currency,
            connectionKind: c.kind,
            countryIso: c.countryIso,
            ownerId: c.ownerId,
            payerId: r.payerId ?? fallbackPayer,
            providerId: c.providerId,
          ),
        );
      }
      for (final p in v.payments) {
        final refund = p.kind == PaymentKind.refund;
        entries.add(
          ExpenseEntry(
            connectionId: c.id,
            source: refund
                ? ExpenseSource.refund
                : p.billId != null
                ? ExpenseSource.billPayment
                : ExpenseSource.otherPayment,
            date: p.paymentDate,
            amount: refund ? -p.amount : p.amount,
            currency: p.currency,
            connectionKind: c.kind,
            countryIso: c.countryIso,
            ownerId: c.ownerId,
            payerId: p.payerId ?? fallbackPayer,
            providerId: c.providerId,
          ),
        );
      }
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    return ExpenseLedger(entries);
  }

  final List<ExpenseEntry> entries;

  Iterable<ExpenseEntry> inRange(DateRange range) =>
      entries.where((e) => range.contains(e.date));

  MoneyTotals total(DateRange range, {bool Function(ExpenseEntry)? where}) {
    final t = MoneyTotals();
    for (final e in inRange(range)) {
      if (where == null || where(e)) t.add(e.currency, e.amount);
    }
    return t;
  }

  /// Recharges (mobile prepaid) vs everything paid as bills / payments.
  MoneyTotals rechargeTotal(DateRange range) =>
      total(range, where: (e) => e.source == ExpenseSource.recharge);

  MoneyTotals broadbandTotal(DateRange range) => total(
    range,
    where: (e) =>
        e.source != ExpenseSource.recharge &&
        (e.connectionKind == ConnectionKind.broadband ||
            e.connectionKind == ConnectionKind.fixedWireless),
  );

  /// Grouped totals; the key is null for "no owner / provider".
  Map<String?, MoneyTotals> groupBy(ExpenseGroup group, DateRange range) {
    final out = <String?, MoneyTotals>{};
    for (final e in inRange(range)) {
      final key = switch (group) {
        ExpenseGroup.owner => e.ownerId,
        ExpenseGroup.payer => e.payerId,
        ExpenseGroup.provider => e.providerId,
        ExpenseGroup.country => e.countryIso,
        ExpenseGroup.connectionKind => e.connectionKind.name,
        ExpenseGroup.connection => e.connectionId,
      };
      (out[key] ??= MoneyTotals()).add(e.currency, e.amount);
    }
    return out;
  }

  /// Totals per calendar month (keyed by the first day of the month), with
  /// empty months filled in so trend charts have no gaps.
  Map<LocalDate, MoneyTotals> byMonth(DateRange range) {
    final out = <LocalDate, MoneyTotals>{};
    var month = range.start.startOfMonth;
    final last = range.end.startOfMonth;
    while (month.isSameOrBefore(last)) {
      out[month] = MoneyTotals();
      month = month.addMonths(1);
    }
    for (final e in inRange(range)) {
      out[e.date.startOfMonth]?.add(e.currency, e.amount);
    }
    return out;
  }
}

/// Estimated recurring cost per month — a projection, not recorded spend.
MoneyTotals estimatedMonthly(Iterable<ConnectionView> views) {
  final t = MoneyTotals();
  for (final v in views) {
    if (v.connection.excludeFromExpenses) continue;
    final amount = v.estimatedMonthly;
    final currency = v.estimateCurrency;
    if (amount != null && currency != null) t.add(currency, amount);
  }
  return t;
}

/// An item on the unified "upcoming" timeline.
class UpcomingItem {
  const UpcomingItem({
    required this.view,
    required this.kind,
    required this.date,
    this.amount,
    this.currency,
    this.isEstimate = true,
    this.title,
  });

  final ConnectionView? view;
  final DeadlineKind? kind;
  final LocalDate date;

  /// Expected amount: the outstanding bill amount when a bill exists,
  /// otherwise an estimate from the plan / last recharge.
  final int? amount;
  final String? currency;
  final bool isEstimate;

  /// For custom reminders without a connection.
  final String? title;
}

/// Unified upcoming list: recharge expiries, bill due dates, renewals.
List<UpcomingItem> upcomingItems(
  Iterable<ConnectionView> views, {
  required LocalDate today,
  int withinDays = 30,
  bool includeOverdue = true,
}) {
  final horizon = today.addDays(withinDays);
  final items = <UpcomingItem>[];
  for (final v in views) {
    for (final d in v.deadlines) {
      if (d.date.isAfter(horizon)) continue;
      if (!includeOverdue && d.date.isBefore(today)) continue;
      // Expired prepaid plans long in the past are not "upcoming".
      if (d.kind == DeadlineKind.validityExpiry &&
          d.date.isBefore(today.addDays(-7))) {
        continue;
      }
      int? amount;
      String? currency;
      var estimate = true;
      switch (d.kind) {
        case DeadlineKind.validityExpiry:
          amount = v.latestRecharge?.amount;
          currency = v.latestRecharge?.currency;
        case DeadlineKind.billDue:
          final bill = v.bills
              .where((b) => b.bill.dueDate == d.date && b.status.isOutstanding)
              .firstOrNull;
          if (bill != null) {
            amount = bill.state.outstanding;
            currency = bill.bill.currency;
            estimate = false;
          } else {
            amount = v.billing?.amount;
            currency = v.billing?.currency;
          }
        case DeadlineKind.planRenewal:
          amount = null;
      }
      items.add(
        UpcomingItem(
          view: v,
          kind: d.kind,
          date: d.date,
          amount: amount,
          currency: currency,
          isEstimate: estimate,
        ),
      );
    }
  }
  items.sort((a, b) => a.date.compareTo(b.date));
  return items;
}
