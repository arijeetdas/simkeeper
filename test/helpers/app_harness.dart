import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simkeeper/app/app.dart';
import 'package:simkeeper/core/database/app_database.dart';
import 'package:simkeeper/core/file_storage/file_storage.dart';
import 'package:simkeeper/core/notifications/notification_service.dart';
import 'package:simkeeper/features/reminders/domain/reminder_planner.dart';
import 'package:simkeeper/shared/providers/providers.dart';

/// In-memory database whose streams close synchronously, so widget tests
/// don't end with a pending drift timer.
AppDatabase testDb() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Records what would have been scheduled instead of calling the OS.
class FakeNotificationService extends NotificationService {
  List<PlannedReminder> lastPlan = const [];
  final confirmations = <String>[];

  @override
  Future<void> init() async {}

  @override
  Future<SyncResult> sync(
    List<PlannedReminder> plan, {
    bool preferExact = false,
  }) async {
    lastPlan = plan;
    return SyncResult(
      scheduled: plan.length,
      cancelled: 0,
      exact: false,
      at: DateTime.now(),
    );
  }

  @override
  Future<NotificationPermission> permission() async =>
      NotificationPermission.granted;

  @override
  Future<bool> canScheduleExact() async => true;

  @override
  Future<int> pendingReminderCount() async => lastPlan.length;

  @override
  Future<void> showConfirmation(
    String title,
    String body, {
    String? payload,
  }) async => confirmations.add(title);

  @override
  Future<String?> launchPayload() async => null;

  @override
  Future<void> cancelAllReminders() async => lastPlan = const [];
}

class Harness {
  Harness(this.db, this.notifications);
  final AppDatabase db;
  final FakeNotificationService notifications;
}

/// Pumps the full app with an in-memory database. Glass is turned off
/// (reduce transparency) because the test VM has no GPU shaders.
Future<Harness> pumpApp(
  WidgetTester tester, {
  AppDatabase? db,
  Map<String, Object> prefs = const {},
  Size size = const Size(1080, 2400),
  double pixelRatio = 2.75,
}) async {
  // Each test opens its own in-memory database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  SharedPreferences.setMockInitialValues({
    'settings.reduceTransparency': true,
    'settings.useDynamicColor': false,
    // Most tests start after onboarding; onboarding tests pass false.
    'settings.onboardingComplete': true,
    ...prefs,
  });
  final sp = await SharedPreferences.getInstance();
  final database = db ?? testDb();
  final dir = Directory.systemTemp.createTempSync('simkeeper_widget');
  final notifications = FakeNotificationService();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);
  // Teardown runs in the fake-async zone where drift's close() never
  // completes, so it is not awaited.
  addTearDown(() {
    database.close();
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Best effort on Windows if a file is still open.
    }
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        sharedPreferencesProvider.overrideWithValue(sp),
        fileStorageProvider.overrideWithValue(FileStorage(dir)),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: const SimKeeperApp(),
    ),
  );
  await settle(tester);
  return Harness(database, notifications);
}

/// pumpAndSettle with a cap: database streams and timers keep scheduling
/// frames briefly after writes.
Future<void> settle(WidgetTester tester, [int frames = 30]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}
