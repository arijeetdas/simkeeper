import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/connections/domain/connection_view.dart';
import '../../features/countries/data/country_catalogue.dart';
import '../../features/devices/domain/slot_availability.dart';
import '../../features/providers/data/provider_repository.dart';
import '../../features/providers/presentation/provider_actions.dart';
import '../../shared/models/enums.dart';
import '../../shared/providers/providers.dart';
import '../database/app_database.dart';
import '../utilities/formatters.dart';
import '../utilities/local_date.dart';
import 'glass_ui.dart';
import 'visuals.dart';

/// Result of a picker: `null` = cancelled; `Picked(null)` = "None" chosen.
class Picked<T> {
  const Picked(this.value);
  final T? value;
}

/// Searchable list inside an app sheet.
class _PickerList<T> extends StatefulWidget {
  const _PickerList({
    required this.title,
    required this.items,
    required this.itemBuilder,
    required this.searchText,
    this.noneLabel,
    this.footer,
  });

  final String title;
  final List<T> items;
  final Widget Function(BuildContext, T) itemBuilder;
  final String Function(T) searchText;
  final String? noneLabel;
  final Widget? footer;

  @override
  State<_PickerList<T>> createState() => _PickerListState<T>();
}

class _PickerListState<T> extends State<_PickerList<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final items = q.isEmpty
        ? widget.items
        : widget.items
              .where((i) => widget.searchText(i).toLowerCase().contains(q))
              .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        if (widget.items.length > 7)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search',
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        Expanded(
          child: ListView(
            children: [
              if (widget.noneLabel != null)
                ListTile(
                  leading: const Icon(Icons.remove_circle_outline),
                  title: Text(widget.noneLabel!),
                  onTap: () => Navigator.pop(context, Picked<T>(null)),
                ),
              for (final i in items) widget.itemBuilder(context, i),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No matches')),
                ),
              ?widget.footer,
            ],
          ),
        ),
      ],
    );
  }
}

Future<Picked<Owner>?> pickOwner(
  BuildContext context,
  WidgetRef ref, {
  String title = 'Choose person',
  String? noneLabel = 'No one',
}) async {
  final owners = ref.read(ownersProvider).value ?? const <Owner>[];
  return showAppSheet<Picked<Owner>>(
    context,
    ref,
    tall: true,
    builder: (ctx) => _PickerList<Owner>(
      title: title,
      items: owners,
      noneLabel: noneLabel,
      searchText: (o) =>
          '${o.name} ${o.customRelationship ?? o.relationship.label}',
      itemBuilder: (ctx, o) => ListTile(
        leading: OwnerAvatar(owner: o, size: 38),
        title: Text(o.name),
        subtitle: Text(
          o.relationship == Relationship.self
              ? 'You'
              : o.customRelationship ?? o.relationship.label,
        ),
        onTap: () => Navigator.pop(ctx, Picked(o)),
      ),
    ),
  );
}

/// Picks a device. With [simForm], devices that can't take that SIM (all
/// physical slots used, or no eSIM support) are shown but can't be chosen;
/// [exceptConnectionId] is the SIM being moved, so its own slot counts as
/// free.
Future<Picked<Device>?> pickDevice(
  BuildContext context,
  WidgetRef ref, {
  String title = 'Choose device',
  bool routersOnly = false,
  SimForm? simForm,
  String? exceptConnectionId,
  String? excludeDeviceId,
  String noneLabel = 'Not in a device',
}) async {
  var devices = ref.read(devicesProvider).value ?? const <Device>[];
  if (routersOnly) {
    devices = devices
        .where(
          (d) =>
              d.deviceType == DeviceType.router ||
              d.deviceType == DeviceType.hotspot,
        )
        .toList();
  }
  if (excludeDeviceId != null) {
    devices = devices.where((d) => d.id != excludeDeviceId).toList();
  }
  final placed = ref.read(placedSimsProvider);
  DeviceSlots slots(Device d) =>
      DeviceSlots(d, placed, except: exceptConnectionId);
  // Devices that can take the SIM first.
  if (simForm != null) {
    devices = [...devices]
      ..sort((a, b) {
        final x = slots(a).accepts(simForm) ? 0 : 1;
        final y = slots(b).accepts(simForm) ? 0 : 1;
        return x != y ? x - y : a.name.compareTo(b.name);
      });
  }
  return showAppSheet<Picked<Device>>(
    context,
    ref,
    tall: true,
    builder: (ctx) => _PickerList<Device>(
      title: title,
      items: devices,
      noneLabel: noneLabel,
      searchText: (d) => '${d.name} ${d.manufacturer} ${d.model ?? ''}',
      itemBuilder: (ctx, d) {
        final s = slots(d);
        final blocked = simForm == null ? null : s.reasonUnavailable(simForm);
        final model = [
          d.manufacturer,
          d.model,
        ].where((x) => x != null && x.isNotEmpty).join(' ');
        return ListTile(
          enabled: blocked == null,
          leading: Opacity(
            opacity: blocked == null ? 1 : 0.45,
            child: DeviceIcon.of(d, size: 36),
          ),
          title: Text(d.name),
          subtitle: Text(
            [
              if (model.isNotEmpty) model,
              blocked ?? (simForm == null ? null : s.summary()),
            ].whereType<String>().join(' · '),
          ),
          trailing: blocked == null ? null : const Icon(Icons.block, size: 18),
          onTap: () => Navigator.pop(ctx, Picked(d)),
        );
      },
    ),
  );
}

/// Asks which free slot a SIM of [form] should use in [device]. Returns
/// the only option directly, and null when cancelled or none is free.
Future<SimSlot?> pickSlot(
  BuildContext context,
  WidgetRef ref, {
  required Device device,
  required SimForm form,
  String? exceptConnectionId,
  SimSlot? current,
}) async {
  final s = DeviceSlots(
    device,
    ref.read(placedSimsProvider),
    except: exceptConnectionId,
  );
  final options = s.slotsFor(form);
  if (options.isEmpty) return null;
  if (options.length == 1) return options.single;
  return pickOption<SimSlot>(
    context,
    ref,
    title: 'Which slot in ${device.name}?',
    options: options,
    label: (x) => simSlotLabel(x, form),
    selected: current,
  );
}

Future<Picked<TelecomProvider>?> pickProvider(
  BuildContext context,
  WidgetRef ref, {
  required ConnectionKind kind,
  String? countryIso,
}) async {
  final all =
      (ref.read(providersListProvider).value ?? const <TelecomProvider>[])
          .where(
            (p) =>
                !p.isArchived && ProviderRepository.kindsOf(p).contains(kind),
          )
          .toList()
        ..sort((a, b) {
          // Same-country providers first.
          final ac = a.countryIso == countryIso ? 0 : 1;
          final bc = b.countryIso == countryIso ? 0 : 1;
          return ac != bc ? ac - bc : a.name.compareTo(b.name);
        });
  var addNew = false;
  final picked = await showAppSheet<Picked<TelecomProvider>>(
    context,
    ref,
    tall: true,
    builder: (ctx) => _PickerList<TelecomProvider>(
      title: 'Choose provider',
      items: all,
      noneLabel: 'Not specified',
      footer: ListTile(
        leading: const Icon(Icons.add_circle_outline),
        title: const Text('Add a provider not listed'),
        onTap: () {
          addNew = true;
          Navigator.pop(ctx);
        },
      ),
      searchText: (p) =>
          '${p.name} ${p.countryIso} ${CountryCatalogue.byIso(p.countryIso)?.name ?? ''}',
      itemBuilder: (ctx, p) => ListTile(
        leading: ProviderLogo(provider: p, kind: kind, size: 36),
        title: Text(p.name),
        subtitle: Text(
          '${Country.flagEmoji(p.countryIso)} ${CountryCatalogue.byIso(p.countryIso)?.name ?? p.countryIso}'
          '${p.isCustom ? ' · Custom' : ''}',
        ),
        onTap: () => Navigator.pop(ctx, Picked(p)),
      ),
    ),
  );
  if (!addNew || !context.mounted) return picked;
  final id = await editProviderSheet(
    context,
    ref,
    kind: kind,
    countryIso: countryIso,
  );
  if (id == null) return null;
  final rows = await ref.read(providerRepositoryProvider).all();
  final created = rows.where((p) => p.id == id).firstOrNull;
  return created == null ? null : Picked(created);
}

Future<Country?> pickCountry(BuildContext context, WidgetRef ref) async {
  final picked = await showAppSheet<Picked<Country>>(
    context,
    ref,
    tall: true,
    builder: (ctx) => _PickerList<Country>(
      title: 'Choose country',
      items: CountryCatalogue.all,
      searchText: (c) => '${c.name} ${c.iso} +${c.callingCode}',
      itemBuilder: (ctx, c) => ListTile(
        leading: Text(c.flag, style: const TextStyle(fontSize: 26)),
        title: Text(c.name),
        trailing: Text('+${c.callingCode}'),
        onTap: () => Navigator.pop(ctx, Picked(c)),
      ),
    ),
  );
  return picked?.value;
}

/// Picks a connection, optionally filtered (e.g. prepaid only).
Future<ConnectionView?> pickConnection(
  BuildContext context,
  WidgetRef ref, {
  String title = 'Choose connection',
  bool Function(ConnectionView)? where,
}) async {
  var views =
      ref.read(connectionViewsProvider).value ?? const <ConnectionView>[];
  if (where != null) views = views.where(where).toList();
  final picked = await showAppSheet<Picked<ConnectionView>>(
    context,
    ref,
    tall: true,
    builder: (ctx) => _PickerList<ConnectionView>(
      title: title,
      items: views,
      searchText: (v) => v.searchText,
      itemBuilder: (ctx, v) => ListTile(
        leading: ProviderLogo(provider: v.provider, kind: v.kind, size: 36),
        title: Text(v.title),
        subtitle: Text('${v.identifier} · ${v.ownerName}'),
        onTap: () => Navigator.pop(ctx, Picked(v)),
      ),
    ),
  );
  return picked?.value;
}

// ------------------------------------------------------------- form fields

/// Read-only field that opens a picker when tapped.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
    this.icon,
    this.helper,
    this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? leading;
  final IconData? icon;
  final String? helper;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label: $value',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            prefixIcon: icon == null ? null : Icon(icon),
            suffixIcon: onClear != null
                ? IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close),
                    onPressed: onClear,
                  )
                : const Icon(Icons.expand_more),
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)],
              Expanded(child: Text(value)),
            ],
          ),
        ),
      ),
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.helper,
    this.allowClear = false,
  });

  final String label;
  final LocalDate? value;
  final ValueChanged<LocalDate?> onChanged;
  final LocalDate? firstDate;
  final LocalDate? lastDate;
  final String? helper;
  final bool allowClear;

  @override
  Widget build(BuildContext context) => PickerField(
    label: label,
    icon: Icons.event,
    helper: helper,
    value: value == null ? 'Not set' : Fmt.date(value!),
    onClear: allowClear && value != null ? () => onChanged(null) : null,
    onTap: () async {
      final picked = await pickDate(
        context,
        initial: value,
        first: firstDate,
        last: lastDate,
        title: label,
      );
      if (picked != null) onChanged(picked);
    },
  );
}

class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.minutes,
    required this.onChanged,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => PickerField(
    label: label,
    icon: Icons.schedule,
    value: Fmt.minutes(minutes),
    onTap: () async {
      final picked = await pickMinutes(context, initial: minutes, title: label);
      if (picked != null) onChanged(picked);
    },
  );
}

/// Amount input (major units with up to 2 decimals) with a currency prefix.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.currency,
    this.label = 'Amount',
    this.onCurrencyTap,
    this.validator,
    this.allowZero = true,
  });

  final TextEditingController controller;
  final String currency;
  final String label;
  final VoidCallback? onCurrencyTap;
  final FormFieldValidator<String>? validator;
  final bool allowZero;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.payments_outlined),
      suffix: InkWell(
        onTap: onCurrencyTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            currency,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ),
    validator:
        validator ??
        (v) {
          final cleaned = (v ?? '').replaceAll(',', '');
          final n = double.tryParse(cleaned);
          if (n == null) return 'Enter an amount';
          if (n < 0 || (!allowZero && n == 0)) return 'Enter a positive amount';
          if (n > 10000000) return 'That amount is too large';
          if (cleaned.contains('.') && cleaned.split('.').last.length > 2) {
            return 'Use at most 2 decimals';
          }
          return null;
        },
  );
}

int parseMinor(String text) =>
    ((double.tryParse(text.replaceAll(',', '')) ?? 0) * 100).round();

String minorToText(int minor) =>
    minor % 100 == 0 ? '${minor ~/ 100}' : (minor / 100).toStringAsFixed(2);

const kCommonCurrencies = [
  'INR',
  'USD',
  'GBP',
  'EUR',
  'CAD',
  'AUD',
  'AED',
  'SAR',
  'SGD',
  'BDT',
  'PKR',
  'NPR',
  'LKR',
  'JPY',
  'MYR',
  'IDR',
  'PHP',
  'THB',
  'ZAR',
  'NGN',
  'KES',
  'BRL',
  'MXN',
  'NZD',
  'CHF',
];

Future<String?> pickCurrency(
  BuildContext context,
  WidgetRef ref,
  String current,
) async {
  final picked = await showAppSheet<Picked<String>>(
    context,
    ref,
    tall: true,
    builder: (ctx) => _PickerList<String>(
      title: 'Currency',
      items: kCommonCurrencies,
      searchText: (c) => c,
      itemBuilder: (ctx, c) => ListTile(
        title: Text(c),
        trailing: c == current ? const Icon(Icons.check) : null,
        onTap: () => Navigator.pop(ctx, Picked(c)),
      ),
    ),
  );
  return picked?.value;
}

/// Flag and dial code shown inside a phone field (e.g. "🇮🇳 +91 ▾").
/// Tapping it changes the country when [onTap] is set.
class DialCodePrefix extends StatelessWidget {
  const DialCodePrefix({super.key, required this.countryIso, this.onTap});

  final String countryIso;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = CountryCatalogue.byIso(countryIso);
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.only(left: 12, right: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(c?.flag ?? '🌐', style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 6),
          Text(
            c == null ? countryIso : '+${c.callingCode}',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.arrow_drop_down_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          Container(
            width: 1,
            height: 24,
            margin: const EdgeInsets.only(left: 4),
            color: theme.colorScheme.outlineVariant,
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      label: 'Country code ${c?.name ?? countryIso}, change',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
