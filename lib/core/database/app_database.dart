import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/providers/data/provider_catalogue.dart';
import '../../shared/models/enums.dart';
import '../utilities/local_date.dart';
import 'converters.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Default reminder offsets for a new connection: 7, 3, 1 days before and on
/// the day of expiry / due date.
const kDefaultReminderOffsets = [7, 3, 1, 0];

/// 09:00 local time.
const kDefaultReminderMinutes = 9 * 60;

@DriftDatabase(
  tables: [
    Owners,
    Devices,
    Providers,
    Connections,
    SimDetails,
    LineDetails,
    BillingPlans,
    Recharges,
    Bills,
    Payments,
    Reminders,
    CustomReminders,
    TimelineEvents,
    Attachments,
    SmsImports,
    PlanPresets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the on-device database. `shareAcrossIsolates` lets the Android
  /// background reminder task reuse the same connection safely.
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'simkeeper',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    ),
  );

  /// Bumped whenever the schema changes; see [migration].
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Explicit, ordered steps; each runs once when upgrading past it.
      if (from < 2) {
        await m.addColumn(providers, providers.customLogoPath);
        await m.addColumn(recharges, recharges.planType);
        await _normaliseSelf();
      }
      if (from < 3) {
        await m.addColumn(recharges, recharges.autoRenew);
        await m.addColumn(recharges, recharges.expiryMinutes);
      }
      if (from < 4) {
        await m.createTable(planPresets);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await seedProviders();
    },
  );

  /// Schema 2 makes "Self" unique and always the primary owner. The primary
  /// owner (else the first Self) becomes Self; other Self entries become
  /// "Other".
  Future<void> _normaliseSelf() async {
    final rows = await select(owners).get();
    if (rows.isEmpty) return;
    final me =
        rows.where((o) => o.isPrimary).firstOrNull ??
        rows.where((o) => o.relationship == Relationship.self).firstOrNull;
    for (final o in rows) {
      final isMe = o.id == me?.id;
      if (isMe == o.isPrimary &&
          isMe == (o.relationship == Relationship.self)) {
        continue;
      }
      await (update(owners)..where((t) => t.id.equals(o.id))).write(
        OwnersCompanion(
          isPrimary: Value(isMe),
          relationship: Value(
            isMe
                ? Relationship.self
                : o.relationship == Relationship.self
                ? Relationship.other
                : o.relationship,
          ),
        ),
      );
    }
  }

  /// Upserts the bundled catalogue. Custom providers are never touched, and
  /// a bundled provider the user archived stays archived.
  Future<void> seedProviders() async {
    final existing = {
      for (final row in await select(providers).get()) row.id: row,
    };
    await batch((b) {
      for (final seed in ProviderCatalogue.all) {
        final current = existing[seed.id];
        final companion = ProvidersCompanion.insert(
          id: seed.id,
          name: seed.name,
          countryIso: seed.countryIso,
          logoAsset: Value(seed.logoAsset),
          brandColor: Value(seed.brandColor),
          serviceKinds: Value(seed.kindsCsv),
          isArchived: Value(current?.isArchived ?? false),
          customLogoPath: Value(current?.customLogoPath),
          isCustom: const Value(false),
        );
        b.insert(
          providers,
          companion,
          // An upsert updates the row in place. "INSERT OR REPLACE" would
          // delete it first, and with foreign keys on that delete cleared
          // the operator of every connection using it on each launch.
          onConflict: DoUpdate((_) => companion),
        );
      }
    });
  }
}
