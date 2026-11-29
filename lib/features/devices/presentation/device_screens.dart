import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../connections/data/connection_repository.dart';
import '../../connections/domain/connection_view.dart';
import '../../connections/presentation/widgets/connection_tile.dart';
import '../domain/slot_availability.dart';

String deviceSubtitle(Device d) => [
  DeviceIcon.semanticLabel(d.deviceType, d.platform),
  [d.manufacturer, d.model].where((s) => s != null && s.isNotEmpty).join(' '),
  ?d.osVersion,
].where((s) => s.isNotEmpty).join(' · ');

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  String _query = '';

  static String groupOf(DeviceType t) => switch (t) {
    DeviceType.smartphone => 'Phones',
    DeviceType.tablet => 'Tablets',
    DeviceType.router => 'Routers',
    DeviceType.hotspot || DeviceType.dongle => 'Hotspots and dongles',
    DeviceType.other => 'Other devices',
  };

  @override
  Widget build(BuildContext context) {
    final devices = ref.watch(devicesProvider);
    final views =
        ref.watch(connectionViewsProvider).value ?? const <ConnectionView>[];
    return AppPage(
      title: 'Devices',
      actions: [
        HeaderIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Add device',
          prominent: true,
          onPressed: () => context.push('/device/new'),
        ),
      ],
      slivers: devices.when(
        loading: () => [const SliverToBoxAdapter(child: LoadingView())],
        error: (e, _) => [SliverToBoxAdapter(child: ErrorView(e))],
        data: (list) {
          if (list.isEmpty) {
            return [
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.devices_other,
                  title: 'No devices yet',
                  message: 'Add phones, tablets, routers and hotspots, then assign SIMs and broadband to them.',
                  action: FilledButton.icon(
                    onPressed: () => context.push('/device/new'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add device'),
                  ),
                ),
              ),
            ];
          }
          final q = _query.trim().toLowerCase();
          final shown = q.isEmpty
              ? list
              : list.where((d) {
                  final inside = views
                      .where((v) => v.connection.deviceId == d.id)
                      .map((v) => v.searchText);
                  return [
                    d.name,
                    d.manufacturer,
                    d.model ?? '',
                    d.osVersion ?? '',
                    d.deviceType.label,
                    ...inside,
                  ].join(' ').toLowerCase().contains(q);
                }).toList();
          final unassigned = views
              .where((v) => v.connection.deviceId == null && v.kind.hasSim)
              .toList();
          final groups = <String, List<Device>>{};
          for (final d in shown) {
            (groups[groupOf(d.deviceType)] ??= []).add(d);
          }
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: AppSearchField(
                  hint: 'Search devices or numbers',
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
            ),
            if (q.isEmpty && unassigned.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.sim_card_alert_outlined,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                      title: Text(
                        '${unassigned.length} SIM${unassigned.length == 1 ? ' is' : 's are'} not in any device',
                      ),
                      subtitle: Text(
                        unassigned.take(3).map((v) => v.title).join(', '),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          context.push('/connection/${unassigned.first.id}'),
                    ),
                  ),
                ),
              ),
            if (shown.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off,
                  title: 'No devices match',
                  message: 'Try a name, maker, model or phone number.',
                ),
              ),
            for (final g in groups.entries) ...[
              SliverToBoxAdapter(
                child: SectionHeader('${g.key} · ${g.value.length}'),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final columns = c.maxWidth >= 900
                          ? 4
                          : c.maxWidth >= 600
                          ? 3
                          : c.maxWidth >= 330
                          ? 2
                          : 1;
                      final w = (c.maxWidth - (columns - 1) * 10) / columns;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final d in g.value)
                            SizedBox(
                              width: w,
                              child: _DeviceCard(
                                device: d,
                                inside: views
                                    .where((v) => v.connection.deviceId == d.id)
                                    .toList(),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ];
        },
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.inside});

  final Device device;
  final List<ConnectionView> inside;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = device;
    final sims = inside.where((v) => v.sim != null).toList();
    final slots = [
      SimSlot.sim1,
      SimSlot.sim2,
      SimSlot.sim3,
    ].take(d.simSlotCount.clamp(0, 3)).toList();
    // SIMs without a slot number (older records) are listed after the slots.
    final unnumbered = sims
        .where((v) => !slots.contains(v.sim!.simSlot))
        .toList();
    final attention = inside.where((v) => v.status.needsAttention).length;

    Widget slotRow(String label, ConnectionView? v) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Container(
            width: 48,
            padding: const EdgeInsets.symmetric(vertical: 2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: (v == null ? scheme.outlineVariant : scheme.primary)
                  .withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: v == null ? scheme.onSurfaceVariant : scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (v != null) ...[
            ProviderLogo(provider: v.provider, kind: v.kind, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                v.providerName,
                style: theme.textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ] else
            Expanded(
              child: Text(
                'Empty',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/device/${d.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: DeviceIcon.of(d, size: 44),
                  ),
                  const Spacer(),
                  if (attention > 0)
                    Badge(
                      label: Text('$attention'),
                      backgroundColor: AppTheme.warning(scheme),
                      child: Icon(
                        Icons.schedule_rounded,
                        size: 20,
                        color: AppTheme.warning(scheme),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                d.name,
                style: theme.textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [d.manufacturer, d.model]
                    .where((s) => s != null && s.isNotEmpty)
                    .join(' ')
                    .ifEmpty(
                      DeviceIcon.semanticLabel(d.deviceType, d.platform),
                    ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (d.deviceType.hasSimSlots) ...[
                for (var i = 0; i < slots.length; i++)
                  Builder(
                    builder: (context) {
                      final v = sims
                          .where((v) => v.sim!.simSlot == slots[i])
                          .firstOrNull;
                      final esim = v?.sim!.simForm == SimForm.esim;
                      return slotRow('${esim ? 'eSIM' : 'SIM'} ${i + 1}', v);
                    },
                  ),
                for (final v in unnumbered)
                  slotRow(v.sim!.simForm == SimForm.esim ? 'eSIM' : 'SIM', v),
              ] else ...[
                const SizedBox(height: 6),
                Text(
                  inside.isEmpty
                      ? 'No line assigned'
                      : inside.map((v) => v.providerName).join(', '),
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

class DeviceDetailScreen extends ConsumerWidget {
  const DeviceDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(devicesProvider);
    final d = devices.value?.where((x) => x.id == id).firstOrNull;
    if (d == null) {
      return Scaffold(
        appBar: GAppBar(),
        body: devices.isLoading
            ? const LoadingView()
            : const EmptyState(
                icon: Icons.devices_other,
                title: 'Device not found',
                message: 'It may have been removed.',
              ),
      );
    }
    final views =
        ref.watch(connectionViewsProvider).value ?? const <ConnectionView>[];
    final inside = views.where((v) => v.connection.deviceId == id).toList();
    final theme = Theme.of(context);
    final slots = DeviceSlots(d, ref.watch(placedSimsProvider));
    // Connections that can move into this device right now.
    bool fits(ConnectionView v) {
      if (v.connection.deviceId == id) return false;
      final sim = v.sim;
      if (sim != null) return slots.accepts(sim.simForm);
      return d.deviceType == DeviceType.router ||
          d.deviceType == DeviceType.hotspot ||
          d.deviceType == DeviceType.other;
    }

    final canAssign = views.any(fits);
    final fullNote = slots.capacity > 0 && slots.isFull
        ? 'Every SIM slot is in use (physical SIMs and eSIMs share them). '
              'Move a SIM to another device to free one.'
        : null;
    return Scaffold(
      appBar: GAppBar(
        title: Text(d.name),
        actions: [
          HeaderIconButton(
            icon: Icons.edit_outlined,
            tooltip: 'Edit',
            onPressed: () => context.push('/device/$id/edit'),
          ),
          HeaderIconButton(
            icon: Icons.delete_outline,
            tooltip: 'Delete',
            onPressed: () => deleteDeviceFlow(context, ref, d),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          const SizedBox(height: 8),
          Center(child: DeviceIcon.of(d, size: 120)),
          const SizedBox(height: 8),
          Center(
            child: Text(
              deviceSubtitle(d),
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          if (slots.capacity > 0)
            SectionCard(
              title: 'SIM slots · ${slots.summary()}',
              children: [
                for (final slot in slots.slots)
                  Builder(
                    builder: (context) {
                      final inSlot = slots.taken[slot];
                      return ListTile(
                        leading: Icon(
                          inSlot == null
                              ? Icons.sim_card_outlined
                              : inSlot.isEsim
                              ? Icons.qr_code_2
                              : Icons.sim_card_rounded,
                          color: inSlot == null
                              ? null
                              : theme.colorScheme.primary,
                        ),
                        title: Text(
                          inSlot == null
                              ? 'Slot ${slots.slots.indexOf(slot) + 1}'
                              : simSlotLabel(slot, inSlot.form),
                        ),
                        subtitle: Text(
                          inSlot?.label ??
                              (slots.isFull
                                  ? 'Unavailable'
                                  : slots.supportsEsim
                                  ? 'Free for a physical SIM or an eSIM'
                                  : 'Free for a physical SIM'),
                        ),
                      );
                    },
                  ),
                for (final u in slots.unnumbered)
                  ListTile(
                    leading: Icon(
                      u.isEsim ? Icons.qr_code_2 : Icons.sim_card_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      '${simSlotLabel(u.slot, u.form)} (slot not set)',
                    ),
                    subtitle: Text(u.label),
                  ),
                if (fullNote != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: FormNote(fullNote),
                  ),
              ],
            ),
          if (d.description != null || d.notes != null)
            SectionCard(
              children: [
                if (d.description != null)
                  InfoRow(
                    'Description',
                    d.description!,
                    icon: Icons.short_text,
                  ),
                if (d.notes != null)
                  InfoRow('Notes', d.notes!, icon: Icons.notes),
              ],
            ),
          SectionHeader(
            'Connections in this device · ${inside.length}',
            trailing: TextButton.icon(
              onPressed: canAssign
                  ? () => _assignTo(context, ref, d, fits)
                  : null,
              icon: const Icon(Icons.add_link, size: 18),
              label: Text(canAssign ? 'Assign' : 'Slots full'),
            ),
          ),
          if (inside.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Nothing assigned yet.'),
            ),
          for (final v in inside) ConnectionTile(v),
        ],
      ),
    );
  }
}

/// Picks a connection that fits in [d], then a free slot for it.
Future<void> _assignTo(
  BuildContext context,
  WidgetRef ref,
  Device d,
  bool Function(ConnectionView) fits,
) async {
  final c = await pickConnection(
    context,
    ref,
    title: 'Assign to ${d.name}',
    where: fits,
  );
  if (c == null || !context.mounted) return;
  SimSlot? slot;
  final sim = c.sim;
  if (sim != null) {
    slot = await pickSlot(
      context,
      ref,
      device: d,
      form: sim.simForm,
      exceptConnectionId: c.id,
    );
    if (slot == null) return;
  }
  try {
    await ref
        .read(connectionRepositoryProvider)
        .assignDevice(c.id, d.id, slot: slot);
    if (context.mounted) {
      showSnack(
        context,
        '${c.title} is now in ${d.name}'
        '${slot == null || sim == null ? '' : ' · ${simSlotLabel(slot, sim.simForm)}'}',
      );
    }
  } on SimSlotException catch (e) {
    if (context.mounted) showSnack(context, e.message, error: true);
  }
}

Future<void> deleteDeviceFlow(
  BuildContext context,
  WidgetRef ref,
  Device d,
) async {
  final repo = ref.read(deviceRepositoryProvider);
  final count = await repo.connectionCount(d.id);
  if (!context.mounted) return;
  String? reassignTo;
  if (count > 0) {
    final choice = await showAppSheet<String>(
      context,
      ref,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionHeader('Remove ${d.name}?'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '$count connection(s) are assigned to it. They and their recharge history are kept.',
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: const Text('Move them to another device'),
            onTap: () => Navigator.pop(ctx, 'move'),
          ),
          ListTile(
            leading: const Icon(Icons.link_off),
            title: const Text('Leave them unassigned'),
            onTap: () => Navigator.pop(ctx, 'unassign'),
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
    if (choice == null || !context.mounted) return;
    if (choice == 'move') {
      final p = await pickDevice(
        context,
        ref,
        title: 'Move to',
        excludeDeviceId: d.id,
        noneLabel: 'Leave them unassigned',
      );
      if (p == null) return;
      reassignTo = p.value?.id;
    }
  } else if (!await confirm(
    context,
    ref,
    title: 'Remove ${d.name}?',
    message: 'Nothing is assigned to it.',
    confirmLabel: 'Remove',
    destructive: true,
  )) {
    return;
  }
  await repo.delete(d.id, reassignTo: reassignTo);
  if (context.mounted) {
    showSnack(context, '${d.name} removed. Connections were kept.');
    context.go('/devices');
  }
}

class DeviceFormScreen extends ConsumerStatefulWidget {
  const DeviceFormScreen({super.key, this.editId});
  final String? editId;

  @override
  ConsumerState<DeviceFormScreen> createState() => _DeviceFormScreenState();
}

class _DeviceFormScreenState extends ConsumerState<DeviceFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _maker = TextEditingController();
  final _model = TextEditingController();
  final _os = TextEditingController();
  final _desc = TextEditingController();
  final _notes = TextEditingController();
  DevicePlatform _platform = DevicePlatform.android;
  DeviceType _type = DeviceType.smartphone;
  int _slots = 2;
  bool _saving = false;
  String? _slotError;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) {
      final d = (ref.read(devicesProvider).value ?? const <Device>[])
          .where((x) => x.id == widget.editId)
          .firstOrNull;
      if (d != null) {
        _name.text = d.name;
        _maker.text = d.manufacturer;
        _model.text = d.model ?? '';
        _os.text = d.osVersion ?? '';
        _desc.text = d.description ?? '';
        _notes.text = d.notes ?? '';
        _platform = d.platform;
        _type = d.deviceType;
        _slots = d.simSlotCount.clamp(0, 3);
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _maker, _model, _os, _desc, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Physical SIMs already in this device (when editing).
  /// SIMs already in this device (when editing), physical and eSIM.
  List<PlacedSim> get _simsInside => [
    for (final s in ref.read(placedSimsProvider))
      if (s.deviceId == widget.editId) s,
  ];

  String? _checkSlots() {
    if (widget.editId == null) return null;
    final count = _type.hasSimSlots ? _slots : 0;
    final inside = _simsInside;
    if (inside.length > count) {
      return '${inside.length} SIM${inside.length == 1 ? ' is' : 's are'} '
          'in this device. Move ${inside.length - count} to another device first.';
    }
    final beyond = inside.where(
      (s) =>
          s.slot != SimSlot.unassigned &&
          DeviceSlots.numbered.indexOf(s.slot) >= count,
    );
    if (beyond.isNotEmpty) {
      final b = beyond.first;
      return '${b.label} is in ${simSlotLabel(b.slot, b.form)}. '
          'Move it to another slot first.';
    }
    return null;
  }

  Future<void> _save() async {
    final slotProblem = _checkSlots();
    setState(() => _slotError = slotProblem);
    if (!_form.currentState!.validate() || slotProblem != null) return;
    setState(() => _saving = true);
    String? t(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    try {
      final id = await ref
          .read(deviceRepositoryProvider)
          .save(
            DevicesCompanion(
              id: Value(widget.editId ?? ''),
              name: Value(_name.text.trim()),
              manufacturer: Value(_maker.text.trim()),
              model: Value(t(_model)),
              platform: Value(_platform),
              deviceType: Value(_type),
              osVersion: Value(t(_os)),
              description: Value(t(_desc)),
              notes: Value(t(_notes)),
              simSlotCount: Value(_type.hasSimSlots ? _slots : 0),
              createdAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
            ),
          );
      if (mounted) {
        widget.editId == null
            ? context.pushReplacement('/device/$id')
            : context.pop();
      }
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final phoneLike =
        _type == DeviceType.smartphone || _type == DeviceType.tablet;
    return FormPage(
      title: widget.editId == null ? 'Add device' : 'Edit device',
      formKey: _form,
      saving: _saving,
      onSave: _save,
      children: [
        FormSection(
          children: [
            Row(
              children: [
                DeviceIcon(type: _type, platform: _platform, size: 64),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _name,
                    autofocus: widget.editId == null,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      hintText: "My Pixel, Dad's iPhone",
                    ),
                    validator: (s) =>
                        (s ?? '').trim().isEmpty ? 'Enter a name' : null,
                  ),
                ),
              ],
            ),
            ChipChoice<DeviceType>(
              label: 'Type',
              options: DeviceType.values,
              value: _type,
              optionLabel: (t) => t.label,
              onChanged: (t) => setState(() {
                _type = t;
                if (t == DeviceType.router) _platform = DevicePlatform.other;
                if (t == DeviceType.hotspot || t == DeviceType.dongle) {
                  _slots = 1;
                }
                _slotError = null;
              }),
            ),
            if (phoneLike)
              ChipChoice<DevicePlatform>(
                label: 'Platform',
                options: DevicePlatform.values,
                value: _platform,
                optionLabel: (p) => p == DevicePlatform.apple
                    ? (_type == DeviceType.tablet ? 'iPad' : 'iPhone')
                    : p.label,
                onChanged: (p) => setState(() => _platform = p),
              ),
          ],
        ),
        if (_type.hasSimSlots)
          FormSection(
            title: 'SIM slots',
            hint:
                'How many SIMs it can use at once. Each slot takes a '
                'physical SIM or an eSIM (dual SIM = 2).',
            children: [
              ChipChoice<int>(
                label: 'SIMs at once',
                options: const [0, 1, 2, 3],
                value: _slots,
                optionLabel: (n) => switch (n) {
                  0 => 'None',
                  1 => 'Single SIM',
                  2 => 'Dual SIM',
                  _ => '$n SIMs',
                },
                onChanged: (n) => setState(() {
                  _slots = n;
                  _slotError = _checkSlots();
                }),
              ),
              if (_slotError != null)
                Text(
                  _slotError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        MoreDetails(
          summary: 'Maker, model, OS and notes',
          initiallyOpen: _maker.text.isNotEmpty || _model.text.isNotEmpty,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _maker,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Manufacturer',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _model,
                    decoration: const InputDecoration(labelText: 'Model'),
                  ),
                ),
              ],
            ),
            TextFormField(
              controller: _os,
              decoration: const InputDecoration(
                labelText: 'Operating system',
                hintText: 'Android 16, iOS 26',
              ),
            ),
            TextFormField(
              controller: _desc,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextFormField(
              controller: _notes,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
      ],
    );
  }
}
