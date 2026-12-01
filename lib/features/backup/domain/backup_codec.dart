import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Thrown for any backup that can't be read; [message] is user-facing.
class BackupFormatException implements Exception {
  BackupFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Wrong password or tampered file (AES-GCM authentication failed).
class BackupPasswordException extends BackupFormatException {
  BackupPasswordException()
    : super('Wrong password, or the backup file has been modified.');
}

/// Backup files use their own extension. Older `.json` backups are not
/// accepted any more.
const kBackupExtension = 'simk';

/// `.simk` has no registered media type; a generic binary type keeps file
/// savers and share targets from renaming it to `.json` or `.txt`.
const kBackupMimeType = 'application/octet-stream';

/// `simkeeper-backup-20261201-1430.simk` (or `…-protected.simk`).
String backupFileName(DateTime now, {bool protected = false}) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'simkeeper-backup-${now.year}${two(now.month)}${two(now.day)}'
      '-${two(now.hour)}${two(now.minute)}'
      '${protected ? '-protected' : ''}.$kBackupExtension';
}

/// Whether [fileName] is a SIMKeeper backup by its extension.
bool isBackupFileName(String fileName) =>
    fileName.toLowerCase().endsWith('.$kBackupExtension');

/// The table sections a backup can contain, in foreign-key-safe insert order.
const kBackupTables = [
  'owners',
  'devices',
  'providers',
  'connections',
  'simDetails',
  'lineDetails',
  'billingPlans',
  'recharges',
  'bills',
  'payments',
  'reminders',
  'customReminders',
  'timelineEvents',
  'attachments',
  'planPresets',
];

/// Parsed contents of a backup file.
class BackupDocument {
  BackupDocument({
    required this.schemaVersion,
    required this.exportedAt,
    required this.appVersion,
    required this.tables,
    required this.settings,
    required this.files,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final String appVersion;

  /// Table name → rows (drift JSON maps).
  final Map<String, List<Map<String, dynamic>>> tables;
  final Map<String, Object?> settings;

  /// Relative file path → bytes, for attachments and owner photos.
  final Map<String, List<int>> files;

  int count(String table) => tables[table]?.length ?? 0;
}

/// Versioned JSON backup format, with optional password protection.
///
/// Plain:     `{"format":"simkeeper.backup", "schemaVersion":1, ...}`
/// Encrypted: `{"format":"simkeeper.backup.encrypted", "kdf":{...},
///             "cipher":{...}, "payload":"BASE64"}` where the payload is
///             the plain JSON encrypted with AES-256-GCM using a key derived
///             from the password with PBKDF2-HMAC-SHA256.
class BackupCodec {
  BackupCodec({this.kdfIterations = 150000, Random? random})
    : _random = random ?? Random.secure();

  static const plainFormat = 'simkeeper.backup';
  static const encryptedFormat = 'simkeeper.backup.encrypted';

  /// Highest schema this build can restore.
  /// 2 added `providers.customLogoPath` and `recharges.planType`;
  /// 3 added `recharges.autoRenew` and `recharges.expiryMinutes`;
  /// 4 added the `planPresets` table.
  static const currentSchemaVersion = 4;

  final int kdfIterations;
  final Random _random;

  // ------------------------------------------------------------- encode

  String encode({
    required Map<String, List<Map<String, dynamic>>> tables,
    required Map<String, Object?> settings,
    required String appVersion,
    Map<String, List<int>> files = const {},
    DateTime? exportedAt,
  }) {
    final doc = <String, Object?>{
      'format': plainFormat,
      'schemaVersion': currentSchemaVersion,
      'appVersion': appVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'counts': {for (final t in kBackupTables) t: tables[t]?.length ?? 0},
      'data': {for (final t in kBackupTables) t: tables[t] ?? const []},
      'settings': settings,
      if (files.isNotEmpty)
        'files': files.map(
          (path, bytes) => MapEntry(path, base64Encode(bytes)),
        ),
    };
    return const JsonEncoder.withIndent(' ').convert(doc);
  }

  Future<String> encrypt(String plainJson, String password) async {
    if (password.length < 6) {
      throw ArgumentError('Use a password of at least 6 characters.');
    }
    final salt = _bytes(16);
    final key = await _deriveKey(password, salt, kdfIterations);
    final box = await AesGcm.with256bits().encrypt(
      utf8.encode(plainJson),
      secretKey: key,
      nonce: _bytes(12),
    );
    return const JsonEncoder.withIndent(' ').convert({
      'format': encryptedFormat,
      'version': 1,
      'kdf': {
        'name': 'PBKDF2-HMAC-SHA256',
        'iterations': kdfIterations,
        'salt': base64Encode(salt),
      },
      'cipher': {'name': 'AES-256-GCM', 'nonce': base64Encode(box.nonce)},
      'payload': base64Encode([...box.cipherText, ...box.mac.bytes]),
    });
  }

  // ------------------------------------------------------------- decode

  /// True if [text] is a password-protected backup.
  bool isEncrypted(String text) {
    try {
      final json = jsonDecode(text);
      return json is Map && json['format'] == encryptedFormat;
    } on FormatException {
      return false;
    }
  }

  Future<String> decrypt(String text, String password) async {
    final Map json;
    try {
      json = jsonDecode(text) as Map;
    } catch (_) {
      throw BackupFormatException('This file is not a SIMKeeper backup.');
    }
    if (json['format'] != encryptedFormat) {
      throw BackupFormatException('This backup is not password protected.');
    }
    try {
      final kdf = json['kdf'] as Map;
      final cipher = json['cipher'] as Map;
      if (kdf['name'] != 'PBKDF2-HMAC-SHA256' ||
          cipher['name'] != 'AES-256-GCM') {
        throw BackupFormatException('Unsupported encryption method.');
      }
      final iterations = kdf['iterations'] as int;
      if (iterations < 10000 || iterations > 10000000) {
        throw BackupFormatException('Invalid encryption parameters.');
      }
      final salt = base64Decode(kdf['salt'] as String);
      final nonce = base64Decode(cipher['nonce'] as String);
      final payload = base64Decode(json['payload'] as String);
      if (payload.length < 16) {
        throw BackupFormatException('Backup is truncated.');
      }
      final key = await _deriveKey(password, salt, iterations);
      final box = SecretBox(
        payload.sublist(0, payload.length - 16),
        nonce: nonce,
        mac: Mac(payload.sublist(payload.length - 16)),
      );
      final clear = await AesGcm.with256bits().decrypt(box, secretKey: key);
      return utf8.decode(clear);
    } on SecretBoxAuthenticationError {
      throw BackupPasswordException();
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      throw BackupFormatException('The encrypted backup is damaged.');
    }
  }

  /// Parses and structurally validates a plain backup.
  BackupDocument decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw BackupFormatException('This file is not valid JSON.');
    }
    if (json is! Map<String, dynamic>) {
      throw BackupFormatException('This file is not a SIMKeeper backup.');
    }
    if (json['format'] == encryptedFormat) {
      throw BackupFormatException('This backup is password protected.');
    }
    if (json['format'] != plainFormat) {
      throw BackupFormatException('This file is not a SIMKeeper backup.');
    }
    final version = json['schemaVersion'];
    if (version is! int || version < 1) {
      throw BackupFormatException('The backup has no valid schema version.');
    }
    if (version > currentSchemaVersion) {
      throw BackupFormatException(
        'This backup was made by a newer version of SIMKeeper '
        '(schema $version). Update the app to restore it.',
      );
    }
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw BackupFormatException('The backup has no data section.');
    }
    final tables = <String, List<Map<String, dynamic>>>{};
    for (final name in kBackupTables) {
      final rows = data[name] ?? const [];
      if (rows is! List) {
        throw BackupFormatException('Section "$name" is not a list.');
      }
      final list = <Map<String, dynamic>>[];
      for (var i = 0; i < rows.length; i++) {
        final row = rows[i];
        if (row is! Map<String, dynamic> ||
            row['id'] == null && row['connectionId'] == null) {
          throw BackupFormatException(
            'Record ${i + 1} in "$name" is malformed.',
          );
        }
        list.add(row);
      }
      tables[name] = list;
    }
    final settings = json['settings'];
    final filesJson = json['files'];
    final files = <String, List<int>>{};
    if (filesJson is Map) {
      for (final e in filesJson.entries) {
        final path = e.key as String;
        if (path.contains('..') || path.startsWith('/') || path.contains(':')) {
          throw BackupFormatException(
            'The backup contains an unsafe file path.',
          );
        }
        try {
          files[path] = base64Decode(e.value as String);
        } catch (_) {
          throw BackupFormatException(
            'An attached file in the backup is damaged.',
          );
        }
      }
    }
    return BackupDocument(
      schemaVersion: version,
      exportedAt:
          DateTime.tryParse(json['exportedAt']?.toString() ?? '') ??
          DateTime.now(),
      appVersion: json['appVersion']?.toString() ?? 'unknown',
      tables: tables,
      settings: settings is Map<String, dynamic> ? settings : const {},
      files: files,
    );
  }

  /// PBKDF2 is deliberately slow; run it on a background isolate so the UI
  /// stays responsive while the key is derived.
  Future<SecretKey> _deriveKey(
    String password,
    List<int> salt,
    int iterations,
  ) async {
    final bytes = await Isolate.run(() async {
      final key = await Pbkdf2.hmacSha256(
        iterations: iterations,
        bits: 256,
      ).deriveKeyFromPassword(password: password, nonce: salt);
      return key.extractBytes();
    });
    return SecretKey(bytes);
  }

  List<int> _bytes(int n) => List<int>.generate(n, (_) => _random.nextInt(256));
}
