import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/ids.dart';
import '../../../shared/models/enums.dart';
import 'provider_catalogue.dart';

class ProviderRepository {
  ProviderRepository(this.db);

  final AppDatabase db;

  Stream<List<TelecomProvider>> watchAll() =>
      (db.select(
            db.providers,
          )..orderBy([(t) => OrderingTerm.asc(t.name.collate(Collate.noCase))]))
          .watch();

  Future<List<TelecomProvider>> all() => db.select(db.providers).get();

  /// Adds a user-defined provider. Its ID is prefixed so it can never clash
  /// with a bundled catalogue ID.
  Future<String> addCustom({
    required String name,
    required String countryIso,
    required Set<ConnectionKind> kinds,
    int? brandColor,
  }) async {
    final id = 'custom_${newId()}';
    await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            id: id,
            name: name.trim(),
            countryIso: countryIso.toUpperCase(),
            brandColor: Value(brandColor),
            serviceKinds: Value(kinds.map((k) => k.name).join(',')),
            isCustom: const Value(true),
          ),
        );
    return id;
  }

  Future<void> updateCustom(
    String id, {
    required String name,
    required String countryIso,
    required Set<ConnectionKind> kinds,
    int? brandColor,
  }) async {
    await (db.update(
      db.providers,
    )..where((t) => t.id.equals(id) & t.isCustom.equals(true))).write(
      ProvidersCompanion(
        name: Value(name.trim()),
        countryIso: Value(countryIso.toUpperCase()),
        serviceKinds: Value(kinds.map((k) => k.name).join(',')),
        brandColor: Value(brandColor),
      ),
    );
  }

  /// Sets (or clears, with null) the user's own logo image for any
  /// provider, bundled or custom. Returns the previous image path so the
  /// caller can delete the old file.
  Future<String?> setCustomLogo(String id, String? relativePath) async {
    final current = await (db.select(
      db.providers,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    await (db.update(db.providers)..where((t) => t.id.equals(id))).write(
      ProvidersCompanion(customLogoPath: Value(relativePath)),
    );
    return current?.customLogoPath;
  }

  /// Archiving hides a provider from pickers but keeps it on connections.
  Future<void> setArchived(String id, bool archived) async {
    await (db.update(db.providers)..where((t) => t.id.equals(id))).write(
      ProvidersCompanion(isArchived: Value(archived)),
    );
  }

  /// Custom providers that no connection uses can be deleted outright;
  /// otherwise they're archived. Returns true if deleted.
  Future<bool> deleteCustom(String id) async {
    final used = await (db.select(
      db.connections,
    )..where((t) => t.providerId.equals(id))).get();
    if (used.isNotEmpty) {
      await setArchived(id, true);
      return false;
    }
    await (db.delete(
      db.providers,
    )..where((t) => t.id.equals(id) & t.isCustom.equals(true))).go();
    return true;
  }

  static Set<ConnectionKind> kindsOf(TelecomProvider p) =>
      ProviderCatalogue.parseKinds(p.serviceKinds);
}
