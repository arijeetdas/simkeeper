import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/phone_utils.dart';
import '../../../shared/models/enums.dart';

/// Appends to and reads the connection timeline. Writes are meant to run
/// inside the caller's transaction so history and data change together.
class TimelineRepository {
  TimelineRepository(this.db);

  final AppDatabase db;

  Future<void> log({
    required String? connectionId,
    required TimelineEventType type,
    String? title,
    String? detail,
    String? previousValue,
    String? newValue,
    int? amount,
    String? currency,
    String? relatedId,
    DateTime? at,
  }) async {
    final snapshot = connectionId == null
        ? ''
        : await snapshotFor(connectionId);
    await db
        .into(db.timelineEvents)
        .insert(
          TimelineEventsCompanion.insert(
            id: newId(),
            connectionId: Value(connectionId),
            type: type,
            title: title ?? type.label,
            detail: Value(detail),
            previousValue: Value(previousValue),
            newValue: Value(newValue),
            amount: Value(amount),
            currency: Value(currency),
            relatedId: Value(relatedId),
            connectionSnapshot: Value(snapshot),
            occurredAt: at ?? DateTime.now(),
          ),
        );
  }

  /// "Jio · +91 ••••••3210", kept on the event so it stays readable even if
  /// the connection is later deleted.
  Future<String> snapshotFor(String connectionId) async {
    final c = await (db.select(
      db.connections,
    )..where((t) => t.id.equals(connectionId))).getSingleOrNull();
    if (c == null) return '';
    final provider = c.providerId == null
        ? null
        : await (db.select(
            db.providers,
          )..where((t) => t.id.equals(c.providerId!))).getSingleOrNull();
    final sim = await (db.select(
      db.simDetails,
    )..where((t) => t.connectionId.equals(connectionId))).getSingleOrNull();
    final line = await (db.select(
      db.lineDetails,
    )..where((t) => t.connectionId.equals(connectionId))).getSingleOrNull();
    final name = (c.label?.isNotEmpty ?? false)
        ? c.label!
        : provider?.name ?? c.kind.label;
    final id = sim != null
        ? PhoneUtils.mask(sim.phoneNumber)
        : line?.accountNumber ?? '';
    return id.isEmpty ? name : '$name · $id';
  }

  Stream<List<TimelineEvent>> watchForConnection(String connectionId) =>
      (db.select(db.timelineEvents)
            ..where((t) => t.connectionId.equals(connectionId))
            ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
          .watch();

  Stream<List<TimelineEvent>> watchRecent({int limit = 30}) =>
      (db.select(db.timelineEvents)
            ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
            ..limit(limit))
          .watch();
}
