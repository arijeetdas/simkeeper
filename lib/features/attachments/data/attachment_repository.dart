import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/file_storage/file_storage.dart';
import '../../../core/utilities/ids.dart';
import '../../../shared/models/enums.dart';
import '../../activity/data/timeline_repository.dart';

/// Local document vault. Files are copied into app storage; nothing is ever
/// uploaded.
class AttachmentRepository {
  AttachmentRepository(this.db, this.storage)
    : timeline = TimelineRepository(db);

  final AppDatabase db;
  final FileStorage storage;
  final TimelineRepository timeline;

  /// 25 MB per file keeps backups and storage reasonable.
  static const maxBytes = 25 * 1024 * 1024;

  Stream<List<Attachment>> watchForConnection(String connectionId) =>
      (db.select(db.attachments)
            ..where((t) => t.connectionId.equals(connectionId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<List<Attachment>> all() => db.select(db.attachments).get();

  /// Copies a file into the vault and records it. Pass either [sourcePath]
  /// (a local file) or [bytes] + [fileName] (e.g. an Android content URI that
  /// has no file path).
  Future<String> add({
    required String connectionId,
    required AttachmentTarget targetType,
    required String targetId,
    String? sourcePath,
    List<int>? bytes,
    String? fileName,
    String? displayName,
  }) async {
    assert(sourcePath != null || (bytes != null && fileName != null));
    final size = bytes?.length ?? await File(sourcePath!).length();
    if (size > maxBytes) {
      throw ArgumentError('Files larger than 25 MB are not supported.');
    }
    final originalName = fileName ?? p.basename(sourcePath!);
    final relative = bytes != null
        ? await storage.writeBytes(
            bytes,
            folder: FileStorage.attachmentsFolder,
            extension: p.extension(originalName).toLowerCase(),
          )
        : await storage.importFile(
            sourcePath!,
            folder: FileStorage.attachmentsFolder,
          );
    final id = newId();
    try {
      await db.transaction(() async {
        await db
            .into(db.attachments)
            .insert(
              AttachmentsCompanion.insert(
                id: id,
                connectionId: connectionId,
                targetType: targetType,
                targetId: targetId,
                displayName: (displayName?.trim().isNotEmpty ?? false)
                    ? displayName!.trim()
                    : originalName,
                originalFileName: originalName,
                relativePath: relative,
                mimeType: Value(FileStorage.mimeFor(originalName)),
                sizeBytes: Value(size),
                createdAt: DateTime.now(),
              ),
            );
        await timeline.log(
          connectionId: connectionId,
          type: TimelineEventType.attachmentAdded,
          relatedId: id,
          detail: originalName,
        );
      });
    } catch (_) {
      // Don't leave an orphaned copy behind if the insert fails.
      await storage.delete(relative);
      rethrow;
    }
    return id;
  }

  Future<void> rename(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await (db.update(db.attachments)..where((t) => t.id.equals(id))).write(
      AttachmentsCompanion(displayName: Value(trimmed)),
    );
  }

  Future<void> delete(String id) async {
    final a = await (db.select(
      db.attachments,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (a == null) return;
    await db.transaction(() async {
      await (db.delete(db.attachments)..where((t) => t.id.equals(id))).go();
      await timeline.log(
        connectionId: a.connectionId,
        type: TimelineEventType.attachmentRemoved,
        detail: a.displayName,
      );
    });
    await storage.delete(a.relativePath);
  }

  Future<bool> fileExists(Attachment a) => storage.exists(a.relativePath);

  File fileFor(Attachment a) => storage.resolve(a.relativePath);
}
