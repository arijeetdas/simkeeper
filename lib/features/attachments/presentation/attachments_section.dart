import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/file_storage/file_storage.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';

/// Picks a file and stores it in the vault for [targetType]/[targetId].
Future<void> addAttachment(
  BuildContext context,
  WidgetRef ref, {
  required String connectionId,
  AttachmentTarget targetType = AttachmentTarget.connection,
  String? targetId,
}) async {
  final files = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const [
      'pdf',
      'png',
      'jpg',
      'jpeg',
      'webp',
      'heic',
      'txt',
      'csv',
      'doc',
      'docx',
    ],
  );
  if (files.isEmpty || !context.mounted) return;
  final picked = files.first;
  try {
    final size = picked.lengthSync() ?? await picked.length() ?? 0;
    if (size > 25 * 1024 * 1024) {
      throw ArgumentError('Files larger than 25 MB are not supported.');
    }
    final path = picked.path;
    await ref
        .read(attachmentRepositoryProvider)
        .add(
          connectionId: connectionId,
          targetType: targetType,
          targetId: targetId ?? connectionId,
          sourcePath: path,
          // Android may hand back a content:// URI with no file path.
          bytes: path == null ? await picked.readAsBytes() : null,
          fileName: picked.name,
        );
    if (context.mounted) showSnack(context, 'Attachment saved on this device');
  } catch (e) {
    if (context.mounted) showSnack(context, '$e', error: true);
  }
}

/// Lists a connection's attachments (all targets) with view/rename/delete.
class AttachmentsSection extends ConsumerWidget {
  const AttachmentsSection({super.key, required this.connectionId});

  final String connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(attachmentsForConnectionProvider(connectionId));
    return SectionCard(
      title: 'Documents',
      trailing: IconButton(
        tooltip: 'Attach a file',
        icon: const Icon(Icons.attach_file),
        onPressed: () =>
            addAttachment(context, ref, connectionId: connectionId),
      ),
      children: list.when(
        loading: () => const [LoadingView()],
        error: (e, _) => [ErrorView(e)],
        data: (items) => items.isEmpty
            ? [
                const ListTile(
                  leading: Icon(Icons.folder_open_outlined),
                  title: Text('No documents'),
                  subtitle: Text(
                    'Attach invoices, receipts or plan screenshots. Files stay on this device.',
                  ),
                ),
              ]
            : [for (final a in items) _AttachmentTile(a)],
      ),
    );
  }
}

class _AttachmentTile extends ConsumerWidget {
  const _AttachmentTile(this.a);

  final Attachment a;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(attachmentRepositoryProvider);
    final isImage = FileStorage.isImage(a.mimeType);
    return FutureBuilder<bool>(
      future: repo.fileExists(a),
      builder: (context, snap) {
        final exists = snap.data ?? true;
        return ListTile(
          leading: Icon(
            !exists
                ? Icons.broken_image_outlined
                : isImage
                ? Icons.image_outlined
                : a.mimeType == 'application/pdf'
                ? Icons.picture_as_pdf_outlined
                : Icons.insert_drive_file_outlined,
          ),
          title: Text(a.displayName, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            exists
                ? '${_target(a.targetType)} · ${Fmt.fileSize(a.sizeBytes)} · ${Fmt.dateTime(a.createdAt)}'
                : 'File missing — it may not have been included in a restored backup',
          ),
          onTap: !exists ? null : () => _open(context, ref),
          trailing: HeaderMenu(
            tooltip: 'Document actions',
            actions: [
              if (exists)
                MenuAction(
                  'Open / share',
                  Icons.open_in_new_rounded,
                  () => _open(context, ref),
                ),
              MenuAction('Rename', Icons.drive_file_rename_outline, () async {
                final name = await promptText(
                  context,
                  title: 'Rename document',
                  initial: a.displayName,
                  label: 'Name',
                );
                if (name != null) await repo.rename(a.id, name);
              }),
              MenuAction('Delete', Icons.delete_outline, () async {
                if (await confirm(
                  context,
                  ref,
                  title: 'Delete document?',
                  message:
                      '"${a.displayName}" will be removed from this device.',
                  confirmLabel: 'Delete',
                  destructive: true,
                )) {
                  await repo.delete(a.id);
                }
              }, destructive: true),
            ],
          ),
        );
      },
    );
  }

  static String _target(AttachmentTarget t) => switch (t) {
    AttachmentTarget.connection => 'Connection',
    AttachmentTarget.recharge => 'Recharge',
    AttachmentTarget.bill => 'Bill',
    AttachmentTarget.payment => 'Payment',
  };

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final file = ref.read(attachmentRepositoryProvider).fileFor(a);
    if (FileStorage.isImage(a.mimeType)) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: GAppBar(title: Text(a.displayName)),
            backgroundColor: Colors.black,
            body: InteractiveViewer(
              maxScale: 6,
              child: Center(
                child: Image.file(
                  file,
                  errorBuilder: (_, _, _) => const Text(
                    'Cannot display this image',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }
    // PDFs and other documents open through the system share sheet, which
    // hands the file to a viewer app on the device (nothing is uploaded).
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(file.path, mimeType: a.mimeType, name: a.originalFileName),
        ],
        subject: a.displayName,
      ),
    );
  }
}
