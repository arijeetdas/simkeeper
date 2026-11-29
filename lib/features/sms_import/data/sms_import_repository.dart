import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/ids.dart';
import '../../../shared/models/enums.dart';
import '../domain/sms_parser.dart';

class SmsImportRepository {
  SmsImportRepository(this.db);

  final AppDatabase db;

  /// Normalises whitespace before hashing so the same SMS pasted twice (or
  /// shared once and pasted once) is recognised.
  static String hashOf(String message) =>
      sha256Hex(message.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase());

  /// A previous import of the same text, if it was confirmed.
  Future<SmsImport?> previousImport(String message) => (db.select(
    db.smsImports,
  )..where((t) => t.messageHash.equals(hashOf(message)))).getSingleOrNull();

  /// Records the outcome. Message text is kept only while pending; once the
  /// user confirms or discards, only the hash and parsed values remain.
  Future<void> record({
    required String message,
    required ParsedSms parsed,
    required SmsImportStatus status,
    String? connectionId,
    String? rechargeId,
  }) async {
    final hash = hashOf(message);
    await db
        .into(db.smsImports)
        .insert(
          SmsImportsCompanion.insert(
            id: newId(),
            messageHash: hash,
            messageContent: Value(
              status == SmsImportStatus.pending ? message : null,
            ),
            parsedAmount: Value(parsed.amountMinor?.value),
            parsedDate: Value(parsed.rechargeDate?.value),
            parsedValidity: Value(parsed.validityDays?.value),
            parsedExpiry: Value(parsed.expiryDate?.value),
            matchedProvider: Value(parsed.operatorId?.value),
            matchedConnectionId: Value(connectionId),
            rechargeId: Value(rechargeId),
            confirmationStatus: status,
            createdAt: DateTime.now(),
          ),
          onConflict: DoUpdate(
            (_) => SmsImportsCompanion(
              messageContent: const Value(null),
              confirmationStatus: Value(status),
              matchedConnectionId: Value(connectionId),
              rechargeId: Value(rechargeId),
            ),
            target: [db.smsImports.messageHash],
          ),
        );
  }

  /// Removes any message text still stored (Settings → Privacy).
  Future<int> clearStoredText() =>
      (db.update(db.smsImports)..where((t) => t.messageContent.isNotNull()))
          .write(const SmsImportsCompanion(messageContent: Value(null)));

  Future<int> clearLog() => db.delete(db.smsImports).go();
}
