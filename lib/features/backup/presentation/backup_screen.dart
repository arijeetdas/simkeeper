import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utilities/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../shared/providers/providers.dart';
import '../../settings/data/app_settings.dart';
import '../data/backup_service.dart';
import '../domain/backup_codec.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _includeFiles = false;
  bool _encrypt = false;
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  bool _busy = false;
  String? _status;

  @override
  void dispose() {
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  Future<String> _buildBackup() async {
    final info = await PackageInfo.fromPlatform();
    final service = ref.read(backupServiceProvider);
    final json = await service.exportJson(
      settings: ref.read(settingsProvider).toJson(),
      appVersion: '${info.version}+${info.buildNumber}',
      includeFiles: _includeFiles,
    );
    return _encrypt ? service.codec.encrypt(json, _password.text) : json;
  }

  String get _fileName => backupFileName(DateTime.now(), protected: _encrypt);

  bool _validatePassword() {
    if (!_encrypt) return true;
    if (_password.text.length < 6) {
      showSnack(
        context,
        'Use a password of at least 6 characters',
        error: true,
      );
      return false;
    }
    if (_password.text != _password2.text) {
      showSnack(context, 'The passwords do not match', error: true);
      return false;
    }
    return true;
  }

  Future<void> _save() async {
    if (!_validatePassword()) return;
    setState(() {
      _busy = true;
      _status = 'Preparing backup…';
    });
    try {
      final text = await _buildBackup();
      final uri = await FilePicker.saveFile(
        fileName: _fileName,
        bytes: Uint8List.fromList(utf8.encode(text)),
        mimeType: kBackupMimeType,
        dialogTitle: 'Save SIMKeeper backup',
      );
      setState(
        () => _status = uri == null
            ? 'Cancelled'
            : 'Backup saved (${Fmt.fileSize(text.length)})',
      );
    } catch (e) {
      setState(() => _status = 'Backup failed: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    if (!_validatePassword()) return;
    setState(() {
      _busy = true;
      _status = 'Preparing backup…';
    });
    try {
      final text = await _buildBackup();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$_fileName');
      await file.writeAsString(text, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: kBackupMimeType)],
          subject: 'SIMKeeper backup',
        ),
      );
      setState(
        () => _status =
            'Backup handed to the share sheet. Where it goes is your choice.',
      );
    } catch (e) {
      setState(() => _status = 'Backup failed: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    // Any file: Android's picker can't filter by an extension it doesn't
    // know, so the name is checked after picking instead.
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty || !mounted) return;
    final name = files.first.name;
    if (!isBackupFileName(name)) {
      final oldJson = name.toLowerCase().endsWith('.json');
      setState(
        () => _status = oldJson
            ? 'Older .json backups are no longer supported. Choose a '
                  'SIMKeeper backup (.$kBackupExtension).'
            : 'That is not a SIMKeeper backup. Choose a '
                  '.$kBackupExtension file.',
      );
      showSnack(context, _status!, error: true);
      return;
    }
    setState(() {
      _busy = true;
      _status = 'Reading backup…';
    });
    try {
      var text = utf8.decode(await files.first.readAsBytes());
      final service = ref.read(backupServiceProvider);
      if (service.codec.isEncrypted(text)) {
        final pw = await _askPassword();
        if (pw == null) {
          setState(() => _status = 'Cancelled');
          return;
        }
        text = await service.codec.decrypt(text, pw);
      }
      final doc = service.codec.decode(text);
      if (!mounted) return;
      final mode = await _askMode(doc);
      if (mode == null) {
        setState(() => _status = 'Cancelled');
        return;
      }
      setState(() => _status = 'Restoring…');
      final report = await service.restore(doc, mode: mode);
      if (doc.settings.isNotEmpty) {
        await ref
            .read(settingsProvider.notifier)
            .replace(AppSettings.fromJson(doc.settings));
      }
      // Rebuild every reminder from the restored data.
      final sync = await ref.read(reminderSyncProvider.notifier).runNow();
      if (!mounted) return;
      setState(
        () => _status =
            'Restore complete: ${report.totalInserted} records added, '
            '${report.totalSkipped} already present${report.filesRestored > 0 ? ', ${report.filesRestored} files' : ''}. '
            '${sync == null ? '' : '${sync.scheduled} reminders scheduled.'}',
      );
      await showAppDialog<void>(
        context,
        title: 'Restore complete',
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 280),
          child: SingleChildScrollView(
            child: Text(
              [
                'Added: ${report.totalInserted}',
                for (final e in report.inserted.entries)
                  '  • ${e.key}: ${e.value}',
                'Already present (skipped): ${report.totalSkipped}',
                if (report.filesRestored > 0)
                  'Files restored: ${report.filesRestored}',
                if (report.warnings.isNotEmpty) '\nNotes:',
                for (final w in report.warnings.toSet()) '  • $w',
              ].join('\n'),
            ),
          ),
        ),
        actions: [DialogAction('OK', (pop) => pop(), primary: true)],
      );
    } on BackupFormatException catch (e) {
      setState(() => _status = e.message);
      if (mounted) showSnack(context, e.message, error: true);
    } catch (e) {
      setState(() => _status = 'Restore failed: $e. Nothing was changed.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPassword() => promptText(
    context,
    title: 'Backup password',
    message: 'This backup is password protected.',
    label: 'Password',
    obscure: true,
    confirmLabel: 'Unlock',
  );

  Future<RestoreMode?> _askMode(
    BackupDocument doc,
  ) => showAppSheet<RestoreMode>(
    context,
    ref,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SectionHeader('Restore this backup?'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Made ${Fmt.dateTime(doc.exportedAt)} with SIMKeeper ${doc.appVersion}. '
            'Contains ${doc.count('connections')} connections, ${doc.count('owners')} people, '
            '${doc.count('devices')} devices, ${doc.count('recharges')} recharges, '
            '${doc.count('bills')} bills and ${doc.count('payments')} payments'
            '${doc.files.isNotEmpty ? ', plus ${doc.files.length} files' : ''}.',
          ),
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.merge_type),
          title: const Text('Merge with what is on this phone'),
          subtitle: const Text(
            'Adds records that are missing. Duplicates are skipped.',
          ),
          onTap: () => Navigator.pop(ctx, RestoreMode.merge),
        ),
        ListTile(
          leading: Icon(
            Icons.restore_page_outlined,
            color: Theme.of(ctx).colorScheme.error,
          ),
          title: const Text('Replace everything on this phone'),
          subtitle: const Text(
            'Deletes current data first, then restores the backup exactly.',
          ),
          onTap: () => Navigator.pop(ctx, RestoreMode.replace),
        ),
        ListTile(
          leading: const Icon(Icons.close),
          title: const Text('Cancel'),
          onTap: () => Navigator.pop(ctx),
        ),
        const SizedBox(height: 8),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: GAppBar(title: const Text('Backup and restore')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Backups are .simk files that you save wherever you choose. SIMKeeper never uploads them. '
                'Use a backup to move to a new phone or to keep a copy. Older .json backups '
                "can't be restored.",
              ),
            ),
            SectionCard(
              title: 'Create backup',
              children: [
                SwitchListTile(
                  title: const Text('Include documents and photos'),
                  subtitle: const Text('Makes the file larger'),
                  value: _includeFiles,
                  onChanged: (v) => setState(() => _includeFiles = v),
                ),
                SwitchListTile(
                  title: const Text('Protect with a password'),
                  subtitle: const Text(
                    'AES-256-GCM encryption. A lost password cannot be recovered.',
                  ),
                  value: _encrypt,
                  onChanged: (v) => setState(() => _encrypt = v),
                ),
                if (_encrypt)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _password,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password (6+ characters)',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _password2,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Repeat password',
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _save,
                          icon: const Icon(Icons.save_alt),
                          label: const Text('Save to file'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _share,
                          icon: const Icon(Icons.ios_share),
                          label: const Text('Share…'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SectionCard(
              title: 'Restore',
              children: [
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Choose a SIMKeeper backup file'),
                  subtitle: Text(
                    'The file is checked before anything changes. Restores are all-or-nothing, '
                    'and reminders are rebuilt afterwards.',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: FilledButton.tonalIcon(
                    onPressed: _restore,
                    icon: const Icon(Icons.settings_backup_restore),
                    label: const Text('Restore from file…'),
                  ),
                ),
              ],
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_status!, style: theme.textTheme.bodyMedium),
              ),
          ],
        ),
      ),
    );
  }
}
