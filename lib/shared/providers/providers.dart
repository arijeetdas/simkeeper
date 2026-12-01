import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/database/app_database.dart';
import '../../core/file_storage/file_storage.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/notifications/reminder_sync.dart';
import '../../core/services/share_intent_service.dart';
import '../../core/utilities/local_date.dart';
import '../../features/plans/data/plan_preset_repository.dart';
import '../../features/devices/domain/slot_availability.dart';
import '../../features/activity/data/timeline_repository.dart';
import '../../features/attachments/data/attachment_repository.dart';
import '../../features/backup/data/backup_service.dart';
import '../../features/connections/data/connection_repository.dart';
import '../../features/connections/domain/connection_view.dart';
import '../../features/devices/data/device_repository.dart';
import '../../features/owners/data/owner_repository.dart';
import '../../features/payments/data/billing_repository.dart';
import '../../features/providers/data/provider_repository.dart';
import '../../features/recharge/data/recharge_repository.dart';
import '../../features/recharge/domain/expiry_calculator.dart';
import '../../features/reminders/data/reminder_repository.dart';
import '../../features/settings/data/app_settings.dart';
import '../../features/sms_import/data/sms_import_repository.dart';

// ------------------------------------------------------------ bootstrapped
// These are overridden in main() with instances created before runApp.

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

final fileStorageProvider = Provider<FileStorage>(
  (ref) => throw UnimplementedError('fileStorageProvider must be overridden'),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final shareIntentServiceProvider = Provider<ShareIntentService>(
  (ref) => ShareIntentService(),
);

// ---------------------------------------------------------------- settings

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() =>
      SettingsStore(ref.watch(sharedPreferencesProvider)).load();

  Future<void> update(AppSettings Function(AppSettings) change) async {
    final next = change(state);
    state = next;
    await SettingsStore(ref.read(sharedPreferencesProvider)).save(next);
  }

  Future<void> replace(AppSettings settings) => update((_) => settings);
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

// ------------------------------------------------------------ repositories

final connectionRepositoryProvider = Provider(
  (ref) => ConnectionRepository(ref.watch(databaseProvider)),
);
final ownerRepositoryProvider = Provider(
  (ref) => OwnerRepository(ref.watch(databaseProvider)),
);
final deviceRepositoryProvider = Provider(
  (ref) => DeviceRepository(ref.watch(databaseProvider)),
);
final providerRepositoryProvider = Provider(
  (ref) => ProviderRepository(ref.watch(databaseProvider)),
);
final rechargeRepositoryProvider = Provider(
  (ref) => RechargeRepository(ref.watch(databaseProvider)),
);
final billingRepositoryProvider = Provider(
  (ref) => BillingRepository(ref.watch(databaseProvider)),
);
final reminderRepositoryProvider = Provider(
  (ref) => ReminderRepository(ref.watch(databaseProvider)),
);
final timelineRepositoryProvider = Provider(
  (ref) => TimelineRepository(ref.watch(databaseProvider)),
);
final planPresetRepositoryProvider = Provider(
  (ref) => PlanPresetRepository(ref.watch(databaseProvider)),
);

/// Saved plans, alphabetical.
final planPresetsProvider = StreamProvider<List<PlanPreset>>(
  (ref) => ref.watch(planPresetRepositoryProvider).watchAll(),
);

final smsImportRepositoryProvider = Provider(
  (ref) => SmsImportRepository(ref.watch(databaseProvider)),
);
final attachmentRepositoryProvider = Provider(
  (ref) => AttachmentRepository(
    ref.watch(databaseProvider),
    ref.watch(fileStorageProvider),
  ),
);
final backupServiceProvider = Provider(
  (ref) => BackupService(
    ref.watch(databaseProvider),
    storage: ref.watch(fileStorageProvider),
  ),
);

// ---------------------------------------------------------------- "today"

/// The current local date. Rolls over at midnight and when the app resumes
/// (see AppShell), so statuses never go stale overnight.
class TodayController extends Notifier<LocalDate> {
  Timer? _timer;

  @override
  LocalDate build() {
    ref.onDispose(() => _timer?.cancel());
    _schedule();
    return LocalDate.today();
  }

  void _schedule() {
    _timer?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 5);
    _timer = Timer(next.difference(now), () {
      refresh();
      _schedule();
    });
  }

  void refresh() {
    final today = LocalDate.today();
    if (today != state) state = today;
  }
}

final todayProvider = NotifierProvider<TodayController, LocalDate>(
  TodayController.new,
);

// ------------------------------------------------------------------- data

final connectionRowsProvider = StreamProvider<ConnectionRows>(
  (ref) => ref.watch(connectionRepositoryProvider).watchRows(),
);

/// Every connection including archived ones, with derived status.
final allConnectionViewsProvider = Provider<AsyncValue<List<ConnectionView>>>((
  ref,
) {
  final rows = ref.watch(connectionRowsProvider);
  final today = ref.watch(todayProvider);
  final soon = ref.watch(settingsProvider.select((s) => s.expiringSoonDays));
  final builder = ConnectionViewBuilder(
    rules: ValidityRules(expiringSoonDays: soon),
    dueSoonDays: soon,
  );
  return rows.whenData((r) => builder.build(r, today));
});

/// Non-archived connections — what lists and the dashboard show.
final connectionViewsProvider = Provider<AsyncValue<List<ConnectionView>>>(
  (ref) => ref
      .watch(allConnectionViewsProvider)
      .whenData((all) => all.where((v) => !v.isArchived).toList()),
);

/// SIMs currently placed in devices (non-archived connections only).
final placedSimsProvider = Provider<List<PlacedSim>>((ref) {
  final views = ref.watch(connectionViewsProvider).value ?? const [];
  return [
    for (final v in views)
      if (v.sim != null && v.connection.deviceId != null)
        PlacedSim(
          connectionId: v.id,
          deviceId: v.connection.deviceId!,
          slot: v.sim!.simSlot,
          form: v.sim!.simForm,
          label: '${v.provider?.name ?? v.title} · ${v.identifier}',
        ),
  ];
});

final connectionViewProvider = Provider.family<ConnectionView?, String>((
  ref,
  id,
) {
  final all = ref.watch(allConnectionViewsProvider).value;
  return all?.where((v) => v.id == id).firstOrNull;
});

final ownersProvider = StreamProvider<List<Owner>>(
  (ref) => ref.watch(ownerRepositoryProvider).watchAll(),
);

final devicesProvider = StreamProvider<List<Device>>(
  (ref) => ref.watch(deviceRepositoryProvider).watchAll(),
);

final providersListProvider = StreamProvider<List<TelecomProvider>>(
  (ref) => ref.watch(providerRepositoryProvider).watchAll(),
);

final timelineForConnectionProvider =
    StreamProvider.family<List<TimelineEvent>, String>(
      (ref, id) => ref.watch(timelineRepositoryProvider).watchForConnection(id),
    );

final recentActivityProvider = StreamProvider<List<TimelineEvent>>(
  (ref) => ref.watch(timelineRepositoryProvider).watchRecent(limit: 50),
);

final remindersForConnectionProvider =
    StreamProvider.family<List<Reminder>, String>(
      (ref, id) => ref.watch(reminderRepositoryProvider).watchFor(id),
    );

final customRemindersProvider = StreamProvider<List<CustomReminder>>(
  (ref) => ref.watch(reminderRepositoryProvider).watchCustom(),
);

final attachmentsForConnectionProvider =
    StreamProvider.family<List<Attachment>, String>(
      (ref, id) =>
          ref.watch(attachmentRepositoryProvider).watchForConnection(id),
    );

// --------------------------------------------------------- reminder sync

/// Keeps OS-scheduled reminders in step with the database. Any write to a
/// table that affects deadlines (or a settings change) triggers a debounced
/// full re-plan; the planner's stable IDs make this idempotent.
class ReminderSyncController extends Notifier<SyncResult?> {
  Timer? _debounce;
  StreamSubscription<void>? _sub;

  @override
  SyncResult? build() {
    final db = ref.watch(databaseProvider);
    ref.listen(settingsProvider, (_, _) => schedule());
    _sub = db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            db.connections,
            db.simDetails,
            db.lineDetails,
            db.billingPlans,
            db.recharges,
            db.bills,
            db.payments,
            db.reminders,
            db.customReminders,
            db.owners,
            db.devices,
          ]),
        )
        .listen((_) => schedule());
    ref.onDispose(() {
      _debounce?.cancel();
      _sub?.cancel();
    });
    schedule(const Duration(seconds: 2));
    return null;
  }

  void schedule([Duration delay = const Duration(milliseconds: 800)]) {
    _debounce?.cancel();
    _debounce = Timer(delay, runNow);
  }

  Future<SyncResult?> runNow() async {
    try {
      final result = await ReminderSync(
        ref.read(databaseProvider),
        ref.read(notificationServiceProvider),
      ).run(ref.read(settingsProvider));
      state = result;
      return result;
    } catch (_) {
      // Scheduling must never crash the UI; settings shows the last result.
      return null;
    }
  }
}

final reminderSyncProvider =
    NotifierProvider<ReminderSyncController, SyncResult?>(
      ReminderSyncController.new,
    );
