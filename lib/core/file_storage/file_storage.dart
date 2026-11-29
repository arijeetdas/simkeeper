import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../utilities/ids.dart';

/// App-private file storage for attachments and owner photos.
///
/// Files live under the app's documents directory (sandboxed on Android and
/// iOS, excluded from other apps). The database stores only *relative*
/// paths, because the absolute container path on iOS changes between
/// installs and restores.
class FileStorage {
  FileStorage(this.root);

  final Directory root;

  static Future<FileStorage> open() async =>
      FileStorage(await getApplicationDocumentsDirectory());

  static const attachmentsFolder = 'attachments';
  static const photosFolder = 'owner_photos';
  static const logosFolder = 'provider_logos';

  File resolve(String relativePath) => File(p.join(root.path, relativePath));

  Future<bool> exists(String? relativePath) async =>
      relativePath != null && await resolve(relativePath).exists();

  /// Copies [sourcePath] into [folder] under a fresh name and returns the
  /// relative path. The original file is left untouched.
  Future<String> importFile(String sourcePath, {required String folder}) async {
    final ext = p.extension(sourcePath).toLowerCase();
    final relative = p.join(folder, '${newId()}$ext');
    final target = resolve(relative);
    await target.parent.create(recursive: true);
    await File(sourcePath).copy(target.path);
    return relative;
  }

  /// Writes bytes (used by backup restore) and returns the relative path.
  Future<String> writeBytes(
    List<int> bytes, {
    required String folder,
    String extension = '',
    String? relativePath,
  }) async {
    final relative = relativePath ?? p.join(folder, '${newId()}$extension');
    final target = resolve(relative);
    await target.parent.create(recursive: true);
    await target.writeAsBytes(bytes, flush: true);
    return relative;
  }

  Future<List<int>?> readBytes(String relativePath) async {
    final f = resolve(relativePath);
    return await f.exists() ? f.readAsBytes() : null;
  }

  /// Deletes a stored file. Missing files are ignored.
  Future<void> delete(String? relativePath) async {
    if (relativePath == null) return;
    final f = resolve(relativePath);
    if (await f.exists()) await f.delete();
  }

  static String? mimeFor(String fileName) {
    return switch (p.extension(fileName).toLowerCase()) {
      '.pdf' => 'application/pdf',
      '.png' => 'image/png',
      '.jpg' || '.jpeg' => 'image/jpeg',
      '.webp' => 'image/webp',
      '.heic' => 'image/heic',
      '.gif' => 'image/gif',
      '.txt' => 'text/plain',
      '.csv' => 'text/csv',
      '.doc' => 'application/msword',
      '.docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      _ => null,
    };
  }

  static bool isImage(String? mime) =>
      mime != null && mime.startsWith('image/');
}
