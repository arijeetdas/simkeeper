import '../../../core/utilities/local_date.dart';
import '../../../shared/models/enums.dart';

/// Expiry rules.
///
/// The stored expiry date is the **last valid day, inclusive**. Indian
/// operators (Jio, Airtel, Vi, BSNL) count the recharge day as day 1, so a
/// 28-day pack bought on 1 Jan is valid through 28 Jan. Some carriers count
/// from the next day instead; [countRechargeDay] switches between the two
/// (it is a user setting). Either way the user can override the date.
class ExpiryCalculator {
  const ExpiryCalculator({this.countRechargeDay = true});

  final bool countRechargeDay;

  /// Returns the computed expiry, or null when the plan does not expire.
  ///
  /// Throws [ArgumentError] for impossible input (zero/negative validity,
  /// missing manual date, manual date before the recharge date).
  LocalDate? compute({
    required LocalDate rechargeDate,
    required ValidityKind kind,
    int? value,
    LocalDate? manualDate,
  }) {
    switch (kind) {
      case ValidityKind.unlimited:
      case ValidityKind.noExpiry:
        return null;
      case ValidityKind.manualDate:
        if (manualDate == null) {
          throw ArgumentError('Pick an expiry date');
        }
        if (manualDate.isBefore(rechargeDate)) {
          throw ArgumentError('Expiry cannot be before the recharge date');
        }
        return manualDate;
      case ValidityKind.days:
        if (value == null || value < 1) {
          throw ArgumentError('Validity must be at least 1 day');
        }
        if (value > 3660) {
          throw ArgumentError('Validity is too long');
        }
        return rechargeDate.addDays(countRechargeDay ? value - 1 : value);
      case ValidityKind.months:
        if (value == null || value < 1) {
          throw ArgumentError('Validity must be at least 1 month');
        }
        if (value > 120) {
          throw ArgumentError('Validity is too long');
        }
        final end = rechargeDate.addMonths(value);
        return countRechargeDay ? end.addDays(-1) : end;
    }
  }

  /// Inverse of [compute]: the recharge date whose [value] days or months
  /// of validity end on [expiry]. For months, where month lengths make
  /// several start dates possible, it picks the latest one that gives
  /// exactly [expiry], or the closest when none does exactly.
  LocalDate startFor({
    required LocalDate expiry,
    required ValidityKind kind,
    required int value,
  }) {
    if (value < 1) {
      throw ArgumentError('Validity must be at least 1');
    }
    switch (kind) {
      case ValidityKind.days:
        return expiry.addDays(-(countRechargeDay ? value - 1 : value));
      case ValidityKind.months:
        final guess = (countRechargeDay ? expiry.addDays(1) : expiry).addMonths(
          -value,
        );
        LocalDate? best;
        for (var d = -4; d <= 4; d++) {
          final candidate = guess.addDays(d);
          final end = compute(
            rechargeDate: candidate,
            kind: kind,
            value: value,
          );
          if (end == expiry && (best == null || candidate.isAfter(best))) {
            best = candidate;
          }
        }
        return best ?? guess;
      case ValidityKind.manualDate:
      case ValidityKind.unlimited:
      case ValidityKind.noExpiry:
        throw ArgumentError('Choose a validity in days or months');
    }
  }

  /// Inverse of [compute] for [ValidityKind.days]: the validity in days that
  /// produces [expiry]. Used when an SMS gives an expiry date but no days.
  int daysBetween(LocalDate rechargeDate, LocalDate expiry) {
    final diff = rechargeDate.daysUntil(expiry);
    return countRechargeDay ? diff + 1 : diff;
  }
}

/// Minimal view of a recharge used by the status logic, so the rules can be
/// tested without a database.
class ValidityWindow {
  const ValidityWindow({
    required this.start,
    required this.end,
    this.id,
    this.recordedAt,
  });

  final String? id;

  /// When the recharge was entered; breaks ties between same-day recharges.
  final DateTime? recordedAt;
  final LocalDate start;

  /// Inclusive last day, or null for no-expiry / unlimited plans.
  final LocalDate? end;

  bool get isOpenEnded => end == null;
}

/// Coverage of a SIM on a given day, derived from all of its recharges.
class SimCoverage {
  const SimCoverage({
    required this.status,
    this.expiry,
    this.daysLeft,
    this.nextStart,
  });

  static const empty = SimCoverage(status: ValidityStatus.none);

  final ValidityStatus status;

  /// Last valid day of the current (possibly chained) coverage.
  final LocalDate? expiry;

  /// Days from today until [expiry]: 0 = expires today, negative = expired.
  final int? daysLeft;

  /// When nothing is active yet, the start of the next queued recharge.
  final LocalDate? nextStart;
}

class ValidityRules {
  const ValidityRules({this.expiringSoonDays = 7});

  /// A plan with this many days or fewer left is "expiring soon".
  final int expiringSoonDays;

  ValidityStatus statusOf(ValidityWindow w, LocalDate today) {
    if (w.start.isAfter(today)) return ValidityStatus.upcoming;
    final end = w.end;
    if (end == null) return ValidityStatus.unlimited;
    final left = today.daysUntil(end);
    if (left < 0) return ValidityStatus.expired;
    if (left <= expiringSoonDays) return ValidityStatus.expiringSoon;
    return ValidityStatus.active;
  }

  /// Combines recharges into one coverage period: the most recent recharge
  /// that has started defines validity, extended by any future-dated
  /// (queued) recharge that begins no later than the day after it ends.
  SimCoverage coverage(Iterable<ValidityWindow> windows, LocalDate today) {
    final list = windows.toList()..sort(_byStartThenRecorded);
    if (list.isEmpty) return SimCoverage.empty;

    final started = list.where((w) => w.start.isSameOrBefore(today)).toList();
    final upcoming = list.where((w) => w.start.isAfter(today)).toList();

    if (started.isEmpty) {
      return SimCoverage(
        status: ValidityStatus.upcoming,
        nextStart: upcoming.first.start,
      );
    }

    // The most recent recharge sets the SIM's validity — this is what the
    // user just saved and what the operator shows. (Taking the longest
    // end date of all recharges hid a newer, shorter plan.)
    final current = started.last;
    if (current.isOpenEnded) {
      return const SimCoverage(status: ValidityStatus.unlimited);
    }
    var end = current.end!;

    // Recharges dated in the future are queued packs that start when the
    // current one ends; they extend validity if there is no gap.
    for (final w in upcoming) {
      if (w.start.isAfter(end.addDays(1))) break;
      if (w.isOpenEnded) {
        return const SimCoverage(status: ValidityStatus.unlimited);
      }
      end = LocalDate.max(end, w.end!);
    }

    final left = today.daysUntil(end);
    final ValidityStatus status;
    if (left < 0) {
      status = ValidityStatus.expired;
    } else if (left <= expiringSoonDays) {
      status = ValidityStatus.expiringSoon;
    } else {
      status = ValidityStatus.active;
    }
    return SimCoverage(
      status: status,
      expiry: end,
      daysLeft: left,
      nextStart: upcoming.isEmpty ? null : upcoming.first.start,
    );
  }

  static int _byStartThenRecorded(ValidityWindow a, ValidityWindow b) {
    final c = a.start.compareTo(b.start);
    if (c != 0) return c;
    final ra = a.recordedAt;
    final rb = b.recordedAt;
    if (ra == null || rb == null) return 0;
    return ra.compareTo(rb);
  }
}

/// "Expires today", "3 days left", "Expired 2 days ago".
String describeDaysLeft(int daysLeft) {
  if (daysLeft == 0) return 'Expires today';
  if (daysLeft == 1) return '1 day left';
  if (daysLeft > 1) return '$daysLeft days left';
  if (daysLeft == -1) return 'Expired yesterday';
  return 'Expired ${-daysLeft} days ago';
}
