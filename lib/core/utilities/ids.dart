import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// New random primary key. UUIDs keep IDs unique across backups made on
/// different phones, so a restore can merge without renumbering.
String newId() => _uuid.v4();

/// Deterministic 31-bit positive integer for [key] (FNV-1a).
///
/// Notification IDs must be ints and stable across app launches so that a
/// re-sync replaces an existing scheduled reminder instead of duplicating it.
int stableIntId(String key, {int floor = 0}) {
  var hash = 0x811c9dc5;
  for (final unit in utf8.encode(key)) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  final range = 0x7fffffff - floor;
  return floor + (hash % range);
}

/// SHA-256 hex digest, used to recognise an SMS that was already imported
/// without having to keep the message text.
String sha256Hex(String value) => sha256.convert(utf8.encode(value)).toString();
