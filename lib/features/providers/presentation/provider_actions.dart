import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/file_storage/file_storage.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../countries/data/country_catalogue.dart';
import '../data/provider_repository.dart';

/// Lets the user pick an image (e.g. the operator's real logo saved from
/// their website or app) to use as the provider's badge. The image is
/// copied into the app's private storage; nothing is downloaded.
/// Returns true when a logo was set.
Future<bool> chooseProviderLogo(
  BuildContext context,
  WidgetRef ref,
  TelecomProvider provider,
) async {
  final files = await FilePicker.pickFiles(type: FileType.image);
  if (files.isEmpty) return false;
  final f = files.first;
  final storage = ref.read(fileStorageProvider);
  final ext = (f.extension ?? 'png').toLowerCase();
  final path = f.path != null
      ? await storage.importFile(f.path!, folder: FileStorage.logosFolder)
      : await storage.writeBytes(
          await f.readAsBytes(),
          folder: FileStorage.logosFolder,
          extension: '.$ext',
        );
  final old = await ref
      .read(providerRepositoryProvider)
      .setCustomLogo(provider.id, path);
  if (old != null && old != path) await storage.delete(old);
  if (context.mounted) showSnack(context, 'Logo updated for ${provider.name}');
  return true;
}

/// Removes the user's logo; the bundled badge is shown again.
Future<void> removeProviderLogo(
  BuildContext context,
  WidgetRef ref,
  TelecomProvider provider,
) async {
  final old = await ref
      .read(providerRepositoryProvider)
      .setCustomLogo(provider.id, null);
  await ref.read(fileStorageProvider).delete(old);
  if (context.mounted) showSnack(context, 'Using the standard badge again');
}

/// Small sheet: preview plus "Choose image" / "Remove your logo".
Future<void> showProviderLogoSheet(
  BuildContext context,
  WidgetRef ref,
  TelecomProvider provider, {
  ConnectionKind kind = ConnectionKind.mobileSim,
}) async {
  final action = await showAppSheet<String>(
    context,
    ref,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProviderLogo(provider: provider, kind: kind, size: 56),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    Text(
                      provider.customLogoPath == null
                          ? 'Standard badge'
                          : 'Your logo',
                      style: TextStyle(
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Use the real logo: save it as an image (PNG or JPG, ideally '
            'square) and choose it here. It stays on this device.',
            style: Theme.of(ctx).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, 'choose'),
            icon: const Icon(Icons.image_outlined),
            label: Text(
              provider.customLogoPath == null
                  ? 'Choose logo image'
                  : 'Choose another image',
            ),
          ),
          if (provider.customLogoPath != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(ctx, 'remove'),
              icon: const Icon(Icons.restore),
              label: const Text('Use the standard badge'),
            ),
          ],
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  if (action == 'choose') await chooseProviderLogo(context, ref, provider);
  if (action == 'remove' && context.mounted) {
    await removeProviderLogo(context, ref, provider);
  }
}

/// Adds a custom provider (or edits one). Returns its id when saved.
Future<String?> editProviderSheet(
  BuildContext context,
  WidgetRef ref, {
  TelecomProvider? existing,
  ConnectionKind? kind,
  String? countryIso,
}) async {
  final name = TextEditingController(text: existing?.name ?? '');
  var iso =
      existing?.countryIso ??
      countryIso ??
      ref.read(settingsProvider).defaultCountryIso;
  var kinds = existing == null
      ? {kind ?? ConnectionKind.mobileSim}
      : ProviderRepository.kindsOf(existing);
  String? error;
  final ok = await showAppSheet<bool>(
    context,
    ref,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          16 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    existing == null ? 'Add provider' : 'Edit provider',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(ctx, false),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: name,
              autofocus: existing == null,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Name', errorText: error),
            ),
            const SizedBox(height: 12),
            PickerField(
              label: 'Country',
              value:
                  '${Country.flagEmoji(iso)} ${CountryCatalogue.byIso(iso)?.name ?? iso}',
              onTap: () async {
                final c = await pickCountry(ctx, ref);
                if (c != null) setLocal(() => iso = c.iso);
              },
            ),
            const SizedBox(height: 12),
            Text('Services', style: Theme.of(ctx).textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final k in ConnectionKind.values)
                  FilterChip(
                    label: Text(k.label),
                    selected: kinds.contains(k),
                    onSelected: (v) => setLocal(
                      () => kinds = v ? {...kinds, k} : ({...kinds}..remove(k)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) {
                  setLocal(() => error = 'Enter a name');
                  return;
                }
                if (kinds.isEmpty) {
                  setLocal(() => error = 'Choose at least one service');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text(existing == null ? 'Add provider' : 'Save'),
            ),
          ],
        ),
      ),
    ),
  );
  if (ok != true) return null;
  final repo = ref.read(providerRepositoryProvider);
  if (existing == null) {
    return repo.addCustom(name: name.text, countryIso: iso, kinds: kinds);
  }
  await repo.updateCustom(
    existing.id,
    name: name.text,
    countryIso: iso,
    kinds: kinds,
  );
  return existing.id;
}
