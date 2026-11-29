import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/value_ids.dart';
import '../../../shared/models/enums.dart';
import '../../activity/data/timeline_repository.dart';
import '../domain/relationship_rules.dart';

class OwnerRepository {
  OwnerRepository(this.db) : timeline = TimelineRepository(db);

  final AppDatabase db;
  final TimelineRepository timeline;

  /// Primary owner first, then alphabetical.
  Stream<List<Owner>> watchAll() =>
      (db.select(db.owners)..orderBy([
            (t) => OrderingTerm.desc(t.isPrimary),
            (t) => OrderingTerm.asc(t.name.collate(Collate.noCase)),
          ]))
          .watch();

  Future<List<Owner>> all() => db.select(db.owners).get();

  Future<Owner?> byId(String id) =>
      (db.select(db.owners)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The app's user (relationship Self), created during onboarding.
  Future<Owner?> self() async {
    final rows = await (db.select(
      db.owners,
    )..where((t) => t.relationship.equalsValue(Relationship.self))).get();
    return rows.firstOrNull;
  }

  /// Single-entry relationships already used, by anyone except [exceptId],
  /// mapped to that person's name.
  Future<Map<Relationship, String>> takenRelationships({
    String? exceptId,
  }) async => takenFrom(await all(), exceptId: exceptId);

  static Map<Relationship, String> takenFrom(
    Iterable<Owner> owners, {
    String? exceptId,
  }) => {
    for (final o in owners)
      if (o.id != exceptId && RelationshipRules.single.contains(o.relationship))
        o.relationship: o.name,
  };

  /// Inserts or updates, enforcing [RelationshipRules]. The Self person is
  /// always the primary owner and nobody else is. Throws
  /// [OwnerRuleException] when the rules would be broken.
  Future<String> save(OwnersCompanion owner) async {
    final id = idOrNew(owner.id);
    final now = DateTime.now();
    await db.transaction(() async {
      final existing = await byId(id);
      final relationship = owner.relationship.present
          ? owner.relationship.value
          : existing?.relationship ?? Relationship.other;
      final custom = owner.customRelationship.present
          ? owner.customRelationship.value
          : existing?.customRelationship;
      final others = (await all()).where((o) => o.id != id).toList();
      final selfExists = others.any((o) => o.relationship == Relationship.self);
      final isSelf = existing?.relationship == Relationship.self;
      final problem = RelationshipRules.problem(
        relationship: relationship,
        custom: custom,
        taken: takenFrom(others),
        // The first Self (onboarding) is allowed; afterwards only the
        // existing Self person may keep it.
        isSelf: isSelf || (relationship == Relationship.self && !selfExists),
      );
      if (problem != null) throw OwnerRuleException(problem);

      final row = owner.copyWith(
        relationship: Value(relationship),
        customRelationship: relationship == Relationship.self
            ? const Value(null)
            : Value(custom?.trim().isEmpty ?? true ? null : custom!.trim()),
        isPrimary: Value(relationship == Relationship.self),
      );
      if (existing == null) {
        await db
            .into(db.owners)
            .insert(
              row.copyWith(
                id: Value(id),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else {
        await (db.update(db.owners)..where((t) => t.id.equals(id))).write(
          row.copyWith(
            id: const Value.absent(),
            createdAt: const Value.absent(),
            updatedAt: Value(now),
          ),
        );
      }
    });
    return id;
  }

  /// Number of connections owned / paid for by this person.
  Future<({int owned, int paid})> usage(String ownerId) async {
    final owned = await (db.select(
      db.connections,
    )..where((t) => t.ownerId.equals(ownerId))).get();
    final paid = await (db.select(
      db.connections,
    )..where((t) => t.payerId.equals(ownerId))).get();
    return (owned: owned.length, paid: paid.length);
  }

  /// Deletes an owner after moving their connections to [reassignTo]
  /// (or leaving them without an owner when null). Each move is logged in
  /// the connection's timeline. Recharge / payment payer references fall
  /// back to null via the foreign key, keeping the money records.
  Future<void> delete(String ownerId, {String? reassignTo}) async {
    assert(reassignTo != ownerId);
    await db.transaction(() async {
      final owner = await byId(ownerId);
      if (owner == null) return;
      if (owner.relationship == Relationship.self) {
        throw const OwnerRuleException(
          "You can't remove yourself. You can edit your details instead.",
        );
      }
      final target = reassignTo == null ? null : await byId(reassignTo);

      final owned = await (db.select(
        db.connections,
      )..where((t) => t.ownerId.equals(ownerId))).get();
      for (final c in owned) {
        await (db.update(db.connections)..where((t) => t.id.equals(c.id)))
            .write(ConnectionsCompanion(ownerId: Value(target?.id)));
        await timeline.log(
          connectionId: c.id,
          type: TimelineEventType.ownerChanged,
          previousValue: owner.name,
          newValue: target?.name ?? 'No owner',
          detail: '${owner.name} was removed from People',
        );
      }
      final paid = await (db.select(
        db.connections,
      )..where((t) => t.payerId.equals(ownerId))).get();
      for (final c in paid) {
        await (db.update(db.connections)..where((t) => t.id.equals(c.id)))
            .write(ConnectionsCompanion(payerId: Value(target?.id)));
        await timeline.log(
          connectionId: c.id,
          type: TimelineEventType.payerChanged,
          previousValue: owner.name,
          newValue: target?.name ?? 'Owner pays',
        );
      }
      await (db.delete(db.owners)..where((t) => t.id.equals(ownerId))).go();
    });
  }
}
