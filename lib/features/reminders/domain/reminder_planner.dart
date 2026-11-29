import '../../../core/utilities/ids.dart';
import '../../../core/utilities/local_date.dart';
import '../../../shared/models/enums.dart';

/// One reminder offset configured for a connection.
class ReminderRule {
  const ReminderRule({
    required this.daysBefore,
    required this.minutesOfDay,
    this.enabled = true,
  });

  /// 0 = on the deadline day itself.
  final int daysBefore;
  final int minutesOfDay;
  final bool enabled;
}

/// What a deadline is, which changes the wording of its notifications.
enum DeadlineKind {
  validityExpiry('expires', 'Last valid day', 'Recharge to stay active.'),
  billDue('payment due', 'Due on', 'Pay to avoid disconnection.'),
  planRenewal('plan renews', 'Renewal on', 'Renew or change your plan.');

  const DeadlineKind(this.verb, this.dateLabel, this.callToAction);
  final String verb;
  final String dateLabel;
  final String callToAction;
}

class Deadline {
  const Deadline(this.kind, this.date);
  final DeadlineKind kind;
  final LocalDate date;
}

/// Everything the planner needs to know about one connection.
class ConnectionReminderInput {
  const ConnectionReminderInput({
    required this.connectionId,
    required this.title,
    required this.subtitle,
    required this.remindersEnabled,
    required this.rules,
    this.deadlines = const [],
    this.repeatAfterDays = 0,
  });

  final String connectionId;

  /// Provider or label, e.g. "Jio" or "Home fibre".
  final String title;

  /// Masked number / account, owner and device, joined for display.
  final String subtitle;
  final bool remindersEnabled;
  final List<ReminderRule> rules;
  final List<Deadline> deadlines;
  final int repeatAfterDays;
}

/// A user-defined reminder (renewal of a non-standard plan, etc.).
class CustomReminderInput {
  const CustomReminderInput({
    required this.id,
    required this.title,
    required this.date,
    required this.minutesOfDay,
    this.body,
    this.connectionId,
    this.repeat = CustomReminderRepeat.none,
  });

  final String id;
  final String title;
  final String? body;
  final String? connectionId;
  final LocalDate date;
  final int minutesOfDay;
  final CustomReminderRepeat repeat;
}

enum ReminderKind { beforeDeadline, onDeadline, afterDeadline, custom }

/// A notification that should be pending in the OS scheduler.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.date,
    required this.minutesOfDay,
    required this.kind,
    required this.title,
    required this.body,
    this.connectionId,
  });

  /// Stable across runs, so re-planning replaces rather than duplicates.
  final int id;
  final String? connectionId;
  final LocalDate date;
  final int minutesOfDay;
  final ReminderKind kind;
  final String title;
  final String body;

  String get payload =>
      connectionId == null ? 'home' : 'connection:$connectionId';

  /// Wall-clock time in the device zone.
  DateTime get localDateTime => DateTime(
    date.year,
    date.month,
    date.day,
    minutesOfDay ~/ 60,
    minutesOfDay % 60,
  );

  @override
  String toString() =>
      'PlannedReminder($connectionId, $date '
      '${minutesOfDay ~/ 60}:${(minutesOfDay % 60).toString().padLeft(2, '0')}'
      ', $kind)';
}

/// Notification IDs at or above this value belong to reminders; lower IDs are
/// reserved for one-off notifications (e.g. recharge confirmations).
const kReminderIdFloor = 1000000;

/// Turns connection deadlines into the exact set of reminders to schedule.
///
/// A pure function of its inputs: the same data always gives the same IDs,
/// so syncing is idempotent and never duplicates a notification.
class ReminderPlanner {
  const ReminderPlanner({this.maxPending = 60, this.customOccurrences = 3});

  /// iOS keeps only 64 pending notifications per app, so the plan is capped
  /// (soonest first) with headroom for one-off notifications. The window
  /// rolls forward on every launch and background refresh.
  final int maxPending;

  /// How many future occurrences of a repeating custom reminder to schedule.
  final int customOccurrences;

  List<PlannedReminder> plan(
    Iterable<ConnectionReminderInput> connections, {
    required DateTime now,
    Iterable<CustomReminderInput> custom = const [],
  }) {
    final byId = <int, PlannedReminder>{};

    for (final c in connections) {
      if (!c.remindersEnabled) continue;
      for (final deadline in c.deadlines) {
        final dateText = formatShortDate(deadline.date);
        for (final rule in c.rules) {
          if (!rule.enabled) continue;
          final onDay = rule.daysBefore == 0;
          final title = onDay
              ? '${c.title} ${deadline.kind.verb} today'
              : '${c.title} ${deadline.kind.verb} in ${_days(rule.daysBefore)}';
          final body = onDay
              ? '${c.subtitle}\n${deadline.kind.dateLabel}: $dateText. '
                    '${deadline.kind.callToAction}'
              : '${c.subtitle}\n${deadline.kind.dateLabel} $dateText · '
                    '${_days(rule.daysBefore)} remaining.';
          _add(
            byId,
            now,
            key: '${c.connectionId}|${deadline.kind.name}|${deadline.date}',
            connectionId: c.connectionId,
            date: deadline.date.addDays(-rule.daysBefore),
            minutes: rule.minutesOfDay,
            kind: onDay ? ReminderKind.onDeadline : ReminderKind.beforeDeadline,
            title: title,
            body: body,
          );
        }

        // Daily nudges after an expiry or a missed due date.
        if (c.repeatAfterDays > 0 &&
            deadline.kind != DeadlineKind.planRenewal) {
          final enabled = c.rules.where((r) => r.enabled);
          final minutes = enabled.isEmpty
              ? 9 * 60
              : enabled
                    .map((r) => r.minutesOfDay)
                    .reduce((a, b) => a < b ? a : b);
          final missed = deadline.kind == DeadlineKind.billDue
              ? 'payment is overdue'
              : 'has expired';
          for (var i = 1; i <= c.repeatAfterDays; i++) {
            _add(
              byId,
              now,
              key: '${c.connectionId}|${deadline.kind.name}|${deadline.date}',
              connectionId: c.connectionId,
              date: deadline.date.addDays(i),
              minutes: minutes,
              kind: ReminderKind.afterDeadline,
              title: '${c.title} $missed',
              body:
                  '${c.subtitle}\n${deadline.kind.dateLabel} $dateText '
                  '(${_days(i)} ago). ${deadline.kind.callToAction}',
            );
          }
        }
      }
    }

    for (final r in custom) {
      for (final date in _occurrences(r, now)) {
        _add(
          byId,
          now,
          key: 'custom|${r.id}',
          connectionId: r.connectionId,
          date: date,
          minutes: r.minutesOfDay,
          kind: ReminderKind.custom,
          title: r.title,
          body: r.body ?? 'Custom reminder for ${formatShortDate(date)}',
        );
      }
    }

    final list = byId.values.toList()
      ..sort((a, b) {
        final c = a.localDateTime.compareTo(b.localDateTime);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    return list.length > maxPending ? list.sublist(0, maxPending) : list;
  }

  Iterable<LocalDate> _occurrences(CustomReminderInput r, DateTime now) sync* {
    final today = LocalDate.fromDateTime(now);
    switch (r.repeat) {
      case CustomReminderRepeat.none:
        yield r.date;
      case CustomReminderRepeat.monthly:
      case CustomReminderRepeat.yearly:
        final step = r.repeat == CustomReminderRepeat.monthly ? 1 : 12;
        var n = 0;
        // Skip past occurrences, computing from the anchor to avoid drift.
        while (r.date.addMonths(step * n).isBefore(today)) {
          n++;
        }
        for (var i = 0; i < customOccurrences; i++) {
          yield r.date.addMonths(step * (n + i));
        }
    }
  }

  void _add(
    Map<int, PlannedReminder> out,
    DateTime now, {
    required String key,
    required String? connectionId,
    required LocalDate date,
    required int minutes,
    required ReminderKind kind,
    required String title,
    required String body,
  }) {
    final reminder = PlannedReminder(
      id: stableIntId(
        'reminder|$key|${date.toIso()}|$minutes|${kind.name}',
        floor: kReminderIdFloor,
      ),
      connectionId: connectionId,
      date: date,
      minutesOfDay: minutes,
      kind: kind,
      title: title,
      body: body,
    );
    // Only future reminders; past ones are skipped rather than fired late.
    if (!reminder.localDateTime.isAfter(now)) return;
    out.putIfAbsent(reminder.id, () => reminder);
  }

  static String _days(int n) => n == 1 ? '1 day' : '$n days';
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "28 Jun 2026" — locale-independent so it also works in a background
/// isolate without initialising intl.
String formatShortDate(LocalDate d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';
