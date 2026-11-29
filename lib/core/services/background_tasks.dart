import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/settings/data/app_settings.dart';
import '../database/app_database.dart';
import '../notifications/notification_service.dart';
import '../notifications/reminder_sync.dart';

const kReminderRefreshTask = 'simkeeper.reminderRefresh';

/// Android background task (WorkManager): re-plans reminders twice a day so
/// the schedule keeps rolling forward, follows time-zone changes and recovers
/// if the OS dropped alarms. Reboots are handled separately by the
/// notification plugin's boot receiver.
@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, _) async {
    if (task != kReminderRefreshTask) return true;
    WidgetsFlutterBinding.ensureInitialized();
    AppDatabase? db;
    try {
      db = AppDatabase.open();
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsStore(prefs).load();
      await ReminderSync(db, NotificationService()).run(settings);
      return true;
    } catch (e) {
      debugPrint('Background reminder refresh failed: $e');
      return false; // WorkManager retries with backoff.
    } finally {
      await db?.close();
    }
  });
}

/// Registers the periodic refresh. iOS isn't registered: background fetch
/// there is opportunistic, so iOS relies on schedules made while the app is
/// open (documented in docs/LIMITATIONS.md).
Future<void> registerBackgroundTasks() async {
  if (!Platform.isAndroid) return;
  await Workmanager().initialize(backgroundDispatcher);
  await Workmanager().registerPeriodicTask(
    kReminderRefreshTask,
    kReminderRefreshTask,
    frequency: const Duration(hours: 12),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    constraints: Constraints(networkType: NetworkType.notRequired),
  );
}
