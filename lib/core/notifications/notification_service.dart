import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/reminders/domain/reminder_planner.dart';

/// Result of the last sync, shown in notification settings.
class SyncResult {
  const SyncResult({
    required this.scheduled,
    required this.cancelled,
    required this.exact,
    required this.at,
  });

  final int scheduled;
  final int cancelled;
  final bool exact;
  final DateTime at;
}

enum NotificationPermission { granted, denied, unknown }

/// Thin wrapper over flutter_local_notifications for Android and iOS.
///
/// Delivery is best effort: Android may delay inexact alarms in Doze mode,
/// some OEMs kill background work, and iOS keeps at most 64 pending
/// notifications. The UI explains these limits instead of promising exact
/// delivery.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialised = false;

  /// Payloads of tapped notifications (e.g. `connection:<id>`).
  final _taps = StreamController<String>.broadcast();
  Stream<String> get taps => _taps.stream;

  static const _reminderChannel = AndroidNotificationChannel(
    'simkeeper_reminders',
    'Renewal reminders',
    description: 'Recharge expiry, bill due dates and renewals',
    importance: Importance.high,
  );

  static const _infoChannel = AndroidNotificationChannel(
    'simkeeper_updates',
    'Confirmations',
    description: 'Confirmation after a recharge or payment is saved',
    importance: Importance.defaultImportance,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  /// Safe to call more than once (also from the background isolate).
  Future<void> init() async {
    if (_initialised) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      // Unknown zone name: fall back to UTC rather than failing to start.
      debugPrint('Time zone lookup failed: $e');
      tz.setLocalLocation(tz.UTC);
    }

    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_stat_simkeeper'),
        // Ask for permission at a sensible moment, not on first launch.
        iOS: IOSInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) _taps.add(payload);
      },
    );
    await _android?.createNotificationChannel(_reminderChannel);
    await _android?.createNotificationChannel(_infoChannel);
    _initialised = true;
  }

  /// Payload of the notification that launched the app, if any.
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      return details!.notificationResponse?.payload;
    }
    return null;
  }

  // ---------------------------------------------------------- permissions

  Future<NotificationPermission> permission() async {
    if (Platform.isAndroid) {
      final enabled = await _android?.areNotificationsEnabled();
      return enabled == null
          ? NotificationPermission.unknown
          : enabled
          ? NotificationPermission.granted
          : NotificationPermission.denied;
    }
    final opts = await _ios?.checkPermissions();
    if (opts == null) return NotificationPermission.unknown;
    return opts.isEnabled
        ? NotificationPermission.granted
        : NotificationPermission.denied;
  }

  /// Android 13+ runtime permission / iOS authorization prompt.
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  /// Android 12+: exact alarms need user consent (Android 14 denies them by
  /// default). Always true on iOS, which has no such distinction.
  Future<bool> canScheduleExact() async {
    if (!Platform.isAndroid) return true;
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  Future<bool> requestExact() async {
    if (!Platform.isAndroid) return true;
    return await _android?.requestExactAlarmsPermission() ?? false;
  }

  // ------------------------------------------------------------ schedule

  /// Makes the OS queue match [plan] exactly: obsolete reminders are
  /// cancelled, current ones (re)scheduled under their stable IDs, so
  /// repeated syncs never create duplicates.
  Future<SyncResult> sync(
    List<PlannedReminder> plan, {
    bool preferExact = false,
  }) async {
    await init();
    final exact = preferExact && await canScheduleExact();
    final wanted = {for (final p in plan) p.id};

    var cancelled = 0;
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= kReminderIdFloor && !wanted.contains(pending.id)) {
        await _plugin.cancel(id: pending.id);
        cancelled++;
      }
    }

    var scheduled = 0;
    for (final p in plan) {
      final when = tz.TZDateTime(
        tz.local,
        p.date.year,
        p.date.month,
        p.date.day,
        p.minutesOfDay ~/ 60,
        p.minutesOfDay % 60,
      );
      if (!when.isAfter(tz.TZDateTime.now(tz.local))) continue;
      try {
        await _plugin.zonedSchedule(
          id: p.id,
          title: p.title,
          body: p.body,
          scheduledDate: when,
          payload: p.payload,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _reminderChannel.id,
              _reminderChannel.name,
              channelDescription: _reminderChannel.description,
              importance: Importance.high,
              priority: Priority.high,
              category: AndroidNotificationCategory.reminder,
              styleInformation: BigTextStyleInformation(p.body),
            ),
            iOS: const DarwinNotificationDetails(threadIdentifier: 'reminders'),
          ),
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
        );
        scheduled++;
      } catch (e) {
        // One bad entry (e.g. exact permission revoked mid-sync) must not
        // stop the rest from being scheduled.
        debugPrint('Failed to schedule reminder ${p.id}: $e');
      }
    }
    return SyncResult(
      scheduled: scheduled,
      cancelled: cancelled,
      exact: exact,
      at: DateTime.now(),
    );
  }

  Future<int> pendingReminderCount() async =>
      (await _plugin.pendingNotificationRequests())
          .where((p) => p.id >= kReminderIdFloor)
          .length;

  /// Immediate, low-importance confirmation (e.g. "Recharge saved").
  Future<void> showConfirmation(
    String title,
    String body, {
    String? payload,
  }) async {
    await init();
    await _plugin.show(
      // Fixed ID so consecutive confirmations replace each other.
      id: 1001,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _infoChannel.id,
          _infoChannel.name,
          channelDescription: _infoChannel.description,
        ),
        iOS: const DarwinNotificationDetails(threadIdentifier: 'updates'),
      ),
    );
  }

  /// Fires a test notification right away so users can check delivery.
  Future<void> showTest() => showConfirmation(
    'SIMKeeper notifications work',
    'Renewal reminders will look like this.',
  );

  Future<void> cancelAllReminders() async {
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= kReminderIdFloor) await _plugin.cancel(id: pending.id);
    }
  }
}
