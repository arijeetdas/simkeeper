import 'dart:io';

import '../../features/connections/data/connection_repository.dart';
import '../../features/connections/domain/connection_view.dart';
import '../../features/recharge/domain/expiry_calculator.dart';
import '../../features/reminders/data/reminder_repository.dart';
import '../../features/reminders/domain/reminder_planner.dart';
import '../../features/settings/data/app_settings.dart';
import '../../shared/models/enums.dart';
import '../database/app_database.dart';
import '../utilities/local_date.dart';
import 'notification_service.dart';

/// Rebuilds the full reminder plan from the database and hands it to the
/// OS scheduler. Called after data changes, on app start / resume, after a
/// backup restore and from the Android background task.
class ReminderSync {
  ReminderSync(this.db, this.notifications);

  final AppDatabase db;
  final NotificationService notifications;

  /// Pure part: database rows + settings → reminders to schedule.
  Future<List<PlannedReminder>> buildPlan(
    AppSettings settings, {
    DateTime? now,
  }) async {
    final clock = now ?? DateTime.now();
    final rows = await ConnectionRepository(db).loadRows();
    final views = ConnectionViewBuilder(
      rules: ValidityRules(expiringSoonDays: settings.expiringSoonDays),
      dueSoonDays: settings.expiringSoonDays,
    ).build(rows, LocalDate.fromDateTime(clock));
    final reminderRepo = ReminderRepository(db);
    final rules = <String, List<ReminderRule>>{};
    for (final r in await reminderRepo.all()) {
      (rules[r.connectionId] ??= []).add(
        ReminderRule(
          daysBefore: r.daysBefore,
          minutesOfDay: r.notificationTime,
          enabled: r.enabled,
        ),
      );
    }

    final inputs = [
      for (final v in views)
        if (!v.isArchived)
          ConnectionReminderInput(
            connectionId: v.id,
            title: v.title,
            subtitle: [
              settings.maskNumbersInNotifications
                  ? v.maskedIdentifier
                  : v.identifier,
              if (v.owner != null && v.owner!.relationship != Relationship.self)
                v.owner!.name,
              if (v.device != null) v.device!.name,
            ].join(' · '),
            remindersEnabled: v.connection.remindersEnabled,
            rules: rules[v.id] ?? const [],
            deadlines: v.deadlines,
            repeatAfterDays: v.connection.repeatAfterDays,
          ),
    ];
    final archived = {
      for (final v in views)
        if (v.isArchived) v.id,
    };
    final custom = [
      for (final c in await reminderRepo.allCustom())
        if (c.enabled && !archived.contains(c.connectionId))
          CustomReminderInput(
            id: c.id,
            title: c.title,
            body: c.notes,
            connectionId: c.connectionId,
            date: c.date,
            minutesOfDay: c.notificationTime,
            repeat: c.repeat,
          ),
    ];
    // iOS: 64 pending max, keep headroom. Android has a much higher limit
    // (some OEMs cap alarms at 500), so allow more there.
    final planner = ReminderPlanner(maxPending: Platform.isIOS ? 60 : 400);
    return planner.plan(inputs, now: clock, custom: custom);
  }

  Future<SyncResult> run(AppSettings settings) async {
    final plan = await buildPlan(settings);
    return notifications.sync(plan, preferExact: settings.preciseReminders);
  }
}
