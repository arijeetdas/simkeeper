import 'package:flutter_test/flutter_test.dart';
import 'package:simkeeper/core/utilities/local_date.dart';
import 'package:simkeeper/features/reminders/domain/reminder_planner.dart';
import 'package:simkeeper/shared/models/enums.dart';

ConnectionReminderInput conn(
  String id, {
  LocalDate? expiry,
  LocalDate? due,
  LocalDate? renewal,
  bool enabled = true,
  List<int> offsets = const [7, 3, 1, 0],
  int minutes = 540,
  int repeat = 0,
}) => ConnectionReminderInput(
  connectionId: id,
  title: 'Jio',
  subtitle: '+91 ••••••3210 · Father · Pixel',
  remindersEnabled: enabled,
  rules: [
    for (final o in offsets) ReminderRule(daysBefore: o, minutesOfDay: minutes),
  ],
  deadlines: [
    if (expiry != null) Deadline(DeadlineKind.validityExpiry, expiry),
    if (due != null) Deadline(DeadlineKind.billDue, due),
    if (renewal != null) Deadline(DeadlineKind.planRenewal, renewal),
  ],
  repeatAfterDays: repeat,
);

void main() {
  const planner = ReminderPlanner();
  final now = DateTime(2026, 6, 1, 12);

  test('schedules 7/3/1/0-day reminders at the configured time', () {
    final plan = planner.plan([
      conn('a', expiry: LocalDate(2026, 6, 28)),
    ], now: now);
    expect(plan.map((p) => p.date), [
      LocalDate(2026, 6, 21),
      LocalDate(2026, 6, 25),
      LocalDate(2026, 6, 27),
      LocalDate(2026, 6, 28),
    ]);
    expect(plan.every((p) => p.minutesOfDay == 540), isTrue);
    expect(plan.last.kind, ReminderKind.onDeadline);
    expect(plan.first.title, 'Jio expires in 7 days');
    expect(plan.first.body, contains('+91 ••••••3210 · Father · Pixel'));
    expect(plan.first.body, contains('28 Jun 2026'));
    expect(plan.first.payload, 'connection:a');
  });

  test('bill due dates and plan renewals use their own wording', () {
    final plan = planner.plan([
      conn(
        'b',
        due: LocalDate(2026, 6, 10),
        renewal: LocalDate(2026, 6, 20),
        offsets: const [1],
      ),
    ], now: now);
    expect(plan.map((p) => p.title), [
      'Jio payment due in 1 day',
      'Jio plan renews in 1 day',
    ]);
  });

  test('IDs are stable between runs and unique within a plan', () {
    final input = [
      conn('a', expiry: LocalDate(2026, 6, 28)),
      conn('b', expiry: LocalDate(2026, 6, 28)),
    ];
    final first = planner.plan(input, now: now);
    final second = planner.plan(input, now: now);
    expect(first.map((p) => p.id), second.map((p) => p.id));
    expect(first.map((p) => p.id).toSet().length, first.length);
    expect(first.every((p) => p.id >= kReminderIdFloor), isTrue);
  });

  test('changing the expiry changes the IDs (old ones become obsolete)', () {
    final before = planner.plan([
      conn('a', expiry: LocalDate(2026, 6, 28)),
    ], now: now);
    final after = planner.plan([
      conn('a', expiry: LocalDate(2026, 7, 26)),
    ], now: now);
    expect(
      before
          .map((p) => p.id)
          .toSet()
          .intersection(after.map((p) => p.id).toSet()),
      isEmpty,
    );
  });

  test('skips reminders already in the past', () {
    final plan = planner.plan([
      conn('a', expiry: LocalDate(2026, 6, 3)),
    ], now: DateTime(2026, 6, 2, 10));
    expect(plan.map((p) => p.date), [LocalDate(2026, 6, 3)]);
  });

  test('disabled connections, disabled rules and no deadlines are ignored', () {
    final plan = planner.plan([
      conn('off', expiry: LocalDate(2026, 6, 28), enabled: false),
      conn('none'),
      ConnectionReminderInput(
        connectionId: 'partial',
        title: 'Airtel',
        subtitle: 'x',
        remindersEnabled: true,
        deadlines: [
          Deadline(DeadlineKind.validityExpiry, LocalDate(2026, 6, 28)),
        ],
        rules: const [
          ReminderRule(daysBefore: 3, minutesOfDay: 600, enabled: false),
          ReminderRule(daysBefore: 1, minutesOfDay: 600),
        ],
      ),
    ], now: now);
    expect(plan.single.connectionId, 'partial');
    expect(plan.single.date, LocalDate(2026, 6, 27));
  });

  test('repeat-after adds daily nudges for expiry and overdue bills only', () {
    final plan = planner.plan([
      conn(
        'a',
        expiry: LocalDate(2026, 6, 10),
        renewal: LocalDate(2026, 6, 10),
        offsets: const [0],
        repeat: 3,
      ),
    ], now: now);
    final after = plan.where((p) => p.kind == ReminderKind.afterDeadline);
    expect(after.map((p) => p.date), [
      LocalDate(2026, 6, 11),
      LocalDate(2026, 6, 12),
      LocalDate(2026, 6, 13),
    ]);
    expect(after.first.title, 'Jio has expired');
  });

  test('duplicate offsets do not produce duplicate notifications', () {
    final plan = planner.plan([
      conn('a', expiry: LocalDate(2026, 6, 28), offsets: const [3, 3, 3]),
    ], now: now);
    expect(plan.length, 1);
  });

  test('caps the plan to the soonest N (iOS 64 limit)', () {
    final input = [
      for (var i = 0; i < 30; i++)
        conn('s$i', expiry: LocalDate(2026, 7, 1).addDays(i)),
    ];
    final plan = const ReminderPlanner(maxPending: 60).plan(input, now: now);
    expect(plan.length, 60);
    for (var i = 1; i < plan.length; i++) {
      expect(
        plan[i].localDateTime.isBefore(plan[i - 1].localDateTime),
        isFalse,
      );
    }
  });

  test('month boundary and leap day', () {
    final plan = planner.plan([
      conn('a', expiry: LocalDate(2028, 3, 2), offsets: const [3]),
    ], now: DateTime(2028, 2, 1));
    expect(plan.single.date, LocalDate(2028, 2, 28));
    final plan2 = planner.plan([
      conn('a', expiry: LocalDate(2028, 3, 1), offsets: const [1]),
    ], now: DateTime(2028, 2, 1));
    expect(plan2.single.date, LocalDate(2028, 2, 29));
  });

  group('custom reminders', () {
    test('one-off in the future is scheduled, in the past is skipped', () {
      final plan = planner.plan(
        const [],
        now: now,
        custom: [
          CustomReminderInput(
            id: 'c1',
            title: 'Renew AirFiber',
            date: LocalDate(2026, 6, 15),
            minutesOfDay: 600,
          ),
          CustomReminderInput(
            id: 'c2',
            title: 'Old',
            date: LocalDate(2026, 5, 15),
            minutesOfDay: 600,
          ),
        ],
      );
      expect(plan.single.title, 'Renew AirFiber');
      expect(plan.single.kind, ReminderKind.custom);
      expect(plan.single.payload, 'home');
    });

    test('monthly repeats roll forward from the anchor without drift', () {
      final plan = const ReminderPlanner(customOccurrences: 3).plan(
        const [],
        now: DateTime(2026, 2, 1),
        custom: [
          CustomReminderInput(
            id: 'm',
            title: 'Pay DTH',
            date: LocalDate(2025, 10, 31),
            minutesOfDay: 540,
            repeat: CustomReminderRepeat.monthly,
          ),
        ],
      );
      expect(plan.map((p) => p.date), [
        LocalDate(2026, 2, 28),
        LocalDate(2026, 3, 31),
        LocalDate(2026, 4, 30),
      ]);
    });
  });
}
