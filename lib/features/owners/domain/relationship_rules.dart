import '../../../shared/models/enums.dart';

/// Rules for who can be added to People.
///
/// * Exactly one person is "Self": the app's user, created during
///   onboarding. They are always the primary owner and can't be removed or
///   given another relationship.
/// * Father, Mother and Spouse can each be used by one person only.
/// * A custom relationship can't be a name (or common synonym) of one of
///   those single-entry relationships, so "Dad" or "Wife" can't be used to
///   add a second father or spouse.
abstract final class RelationshipRules {
  /// Relationships that only one person can have.
  static const single = {
    Relationship.self,
    Relationship.father,
    Relationship.mother,
    Relationship.spouse,
  };

  /// Relationships a person other than Self can be given in the form.
  static const choosable = [
    Relationship.father,
    Relationship.mother,
    Relationship.spouse,
    Relationship.brother,
    Relationship.sister,
    Relationship.child,
    Relationship.relative,
    Relationship.friend,
    Relationship.other,
  ];

  static const _synonyms = <Relationship, Set<String>>{
    Relationship.self: {
      'self',
      'me',
      'myself',
      'i',
      'mine',
      'my self',
      'owner',
      'primary',
      'primary owner',
      'account owner',
      'you',
      'yourself',
    },
    Relationship.father: {
      'father',
      'dad',
      'daddy',
      'dada',
      'papa',
      'pappa',
      'pa',
      'pop',
      'pops',
      'baba',
      'babuji',
      'bapu',
      'abba',
      'abbu',
      'appa',
      'pitaji',
      'pita',
      'pitah',
      'abbajan',
      'my father',
      'my dad',
      'old man',
    },
    Relationship.mother: {
      'mother',
      'mom',
      'mum',
      'mommy',
      'mummy',
      'mumma',
      'mama',
      'mamma',
      'ma',
      'maa',
      'amma',
      'ammi',
      'ammu',
      'mata',
      'mataji',
      'mai',
      'aai',
      'my mother',
      'my mom',
      'my mum',
    },
    Relationship.spouse: {
      'spouse',
      'wife',
      'husband',
      'hubby',
      'wifey',
      'better half',
      'my wife',
      'my husband',
      'patni',
      'pati',
      'biwi',
      'my spouse',
    },
  };

  /// Lower-case, single-spaced, without punctuation or emoji.
  static String normalise(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z\s]"), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// The single-entry relationship [custom] stands for, if any.
  static Relationship? reservedMeaning(String? custom) {
    if (custom == null) return null;
    final n = normalise(custom);
    if (n.isEmpty) return null;
    for (final e in _synonyms.entries) {
      if (e.value.contains(n)) return e.key;
    }
    return null;
  }

  /// Why [relationship] / [custom] can't be used for a person, or null when
  /// it can. [taken] maps each single-entry relationship already used by
  /// someone else to that person's name. [isSelf] is true when editing the
  /// Self person.
  static String? problem({
    required Relationship relationship,
    String? custom,
    required Map<Relationship, String> taken,
    bool isSelf = false,
  }) {
    if (isSelf) {
      return relationship == Relationship.self
          ? null
          : 'This is you, so the relationship stays "Self".';
    }
    if (relationship == Relationship.self) {
      return 'Only you can be "Self". Choose how this person is related to you.';
    }
    if (single.contains(relationship) && taken.containsKey(relationship)) {
      return '${relationship.label} is already set for ${taken[relationship]}.';
    }
    // A custom label may restate the chosen relationship ("Dad" for
    // Father) but can't stand for a different single-entry one.
    final meaning = reservedMeaning(custom);
    if (meaning != null && meaning != relationship) {
      if (meaning == Relationship.self) {
        return '"${custom!.trim()}" means you. Use a different description.';
      }
      final who = taken[meaning];
      return who != null
          ? '"${custom!.trim()}" means ${meaning.label}, which is already set for $who.'
          : '"${custom!.trim()}" means ${meaning.label}. Choose ${meaning.label} '
                'from the list instead.';
    }
    return null;
  }
}

/// Thrown when saving or deleting a person would break [RelationshipRules].
class OwnerRuleException implements Exception {
  const OwnerRuleException(this.message);
  final String message;

  @override
  String toString() => message;
}
