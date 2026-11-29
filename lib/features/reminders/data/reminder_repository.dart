import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/value_ids.dart';
import '../../../core/utilities/ids.dart';

/// One editable reminder offset.
class ReminderSetting {
  const ReminderSetting({
    required this.daysBefore,
    required this.minutes,
    this.enabled = true,
  });

  final int daysBefore;
  final int minutes;
  final bool enabled;
}

class ReminderRepository {
  ReminderRepository(this.db);

  final AppDatabase db;

  Stream<List<Reminder>> watchFor(String connectionId) =>
      (db.select(db.reminders)
            ..where((t) => t.connectionId.equals(connectionId))
            ..orderBy([(t) => OrderingTerm.desc(t.daysBefore)]))
          .watch();

  Future<List<Reminder>> all() => db.select(db.reminders).get();

  /// Replaces a connection's offsets. Duplicate offsets are merged.
  Future<void> replaceFor(
    String connectionId,
    List<ReminderSetting> settings,
  ) async {
    final unique = <int, ReminderSetting>{
      for (final s in settings) s.daysBefore: s,
    };
    await db.transaction(() async {
      await (db.delete(
        db.reminders,
      )..where((t) => t.connectionId.equals(connectionId))).go();
      await db.batch((b) {
        for (final s in unique.values) {
          b.insert(
            db.reminders,
            RemindersCompanion.insert(
              id: newId(),
              connectionId: connectionId,
              daysBefore: s.daysBefore,
              notificationTime: Value(s.minutes),
              enabled: Value(s.enabled),
            ),
          );
        }
      });
    });
  }

  /// Applies one time-of-day to every offset of a connection.
  Future<void> setTimeFor(String connectionId, int minutes) async {
    await (db.update(db.reminders)
          ..where((t) => t.connectionId.equals(connectionId)))
        .write(RemindersCompanion(notificationTime: Value(minutes)));
  }

  Future<void> setConnectionOptions(
    String connectionId, {
    bool? enabled,
    int? repeatAfterDays,
  }) async {
    await (db.update(
      db.connections,
    )..where((t) => t.id.equals(connectionId))).write(
      ConnectionsCompanion(
        remindersEnabled: enabled == null
            ? const Value.absent()
            : Value(enabled),
        repeatAfterDays: repeatAfterDays == null
            ? const Value.absent()
            : Value(repeatAfterDays),
      ),
    );
  }

  // ------------------------------------------------------------- custom

  Stream<List<CustomReminder>> watchCustom({String? connectionId}) {
    final q = db.select(db.customReminders)
      ..orderBy([(t) => OrderingTerm.asc(t.date)]);
    if (connectionId != null) {
      q.where((t) => t.connectionId.equals(connectionId));
    }
    return q.watch();
  }

  Future<List<CustomReminder>> allCustom() =>
      db.select(db.customReminders).get();

  Future<String> saveCustom(CustomRemindersCompanion r) async {
    final id = idOrNew(r.id);
    await db
        .into(db.customReminders)
        .insertOnConflictUpdate(
          r.copyWith(
            id: Value(id),
            createdAt: r.createdAt.present
                ? r.createdAt
                : Value(DateTime.now()),
          ),
        );
    return id;
  }

  Future<void> deleteCustom(String id) =>
      (db.delete(db.customReminders)..where((t) => t.id.equals(id))).go();
}
