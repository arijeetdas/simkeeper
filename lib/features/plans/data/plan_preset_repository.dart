import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/value_ids.dart';

class PlanPresetRepository {
  PlanPresetRepository(this.db);

  final AppDatabase db;

  /// Alphabetical.
  Stream<List<PlanPreset>> watchAll() =>
      (db.select(
            db.planPresets,
          )..orderBy([(t) => OrderingTerm.asc(t.name.collate(Collate.noCase))]))
          .watch();

  Future<PlanPreset?> byId(String id) => (db.select(
    db.planPresets,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Inserts or updates; returns the id.
  Future<String> save(PlanPresetsCompanion preset) async {
    final id = idOrNew(preset.id);
    final now = DateTime.now();
    final existing = await byId(id);
    if (existing == null) {
      await db
          .into(db.planPresets)
          .insert(
            preset.copyWith(
              id: Value(id),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    } else {
      await (db.update(db.planPresets)..where((t) => t.id.equals(id))).write(
        preset.copyWith(
          id: const Value.absent(),
          createdAt: const Value.absent(),
          updatedAt: Value(now),
        ),
      );
    }
    return id;
  }

  Future<void> delete(String id) =>
      (db.delete(db.planPresets)..where((t) => t.id.equals(id))).go();
}
