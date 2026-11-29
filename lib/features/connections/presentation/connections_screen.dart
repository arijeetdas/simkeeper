import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../countries/data/country_catalogue.dart';
import '../../owners/presentation/owner_screens.dart';
import '../domain/connection_filter.dart';
import '../domain/connection_view.dart';
import 'widgets/connection_tile.dart';

/// Filter state survives tab switches (it lives above the screen), and other
/// screens (e.g. Home) can open Connections with a preset.
class ConnectionFilterController extends Notifier<ConnectionFilter> {
  @override
  ConnectionFilter build() => const ConnectionFilter();

  void set(ConnectionFilter f) => state = f;
}

final connectionFilterProvider =
    NotifierProvider<ConnectionFilterController, ConnectionFilter>(
      ConnectionFilterController.new,
    );

/// Everything chosen in the filter sheet, counted for the button badge.
int filterCount(ConnectionFilter f) =>
    f.activeFilterCount +
    (f.category != CategoryTab.all ? 1 : 0) +
    (f.status != StatusTab.all ? 1 : 0);

class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({super.key});

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  late final _search = TextEditingController(
    text: ref.read(connectionFilterProvider).query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(connectionFilterProvider);
    final set = ref.read(connectionFilterProvider.notifier).set;
    final viewsAsync = ref.watch(connectionViewsProvider);
    final count = filterCount(filter);

    return AppPage(
      title: 'Connections',
      actions: [
        HeaderIconButton(
          icon: Icons.tune_rounded,
          tooltip: 'Filter and sort',
          badgeCount: count,
          onPressed: () => showConnectionFilters(context, ref),
        ),
        HeaderIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Add connection',
          prominent: true,
          onPressed: () => addConnection(context, ref),
        ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: AppSearchField(
              controller: _search,
              hint: 'Search numbers, names, accounts',
              onChanged: (q) =>
                  set(ref.read(connectionFilterProvider).copyWith(query: q)),
            ),
          ),
        ),
        ...viewsAsync.when(
          loading: () => [const SliverToBoxAdapter(child: LoadingView())],
          error: (e, _) => [SliverToBoxAdapter(child: ErrorView(e))],
          data: (views) => _results(views, filter),
        ),
      ],
    );
  }

  List<Widget> _results(List<ConnectionView> views, ConnectionFilter filter) {
    if (views.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.sim_card_outlined,
            title: 'No connections yet',
            message: 'Add your SIM cards, broadband and other services to track validity, bills and spending.',
            action: FilledButton.icon(
              onPressed: () => addConnection(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Add connection'),
            ),
          ),
        ),
      ];
    }
    final filtered = filter.apply(views);
    return [
      SliverToBoxAdapter(
        child: _AppliedBar(
          filter: filter,
          shown: filtered.length,
          total: views.length,
        ),
      ),
      if (filtered.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.search_off,
            title: 'Nothing matches',
            message: 'Change the search or the filters.',
            action: OutlinedButton(
              onPressed: () {
                _search.clear();
                ref
                    .read(connectionFilterProvider.notifier)
                    .set(const ConnectionFilter());
              },
              child: const Text('Reset filters'),
            ),
          ),
        )
      else
        ..._grouped(filtered, filter),
    ];
  }

  List<Widget> _grouped(
    List<ConnectionView> filtered,
    ConnectionFilter filter,
  ) {
    final groups = filter.group(filtered);
    final owners = {
      for (final o in ref.watch(ownersProvider).value ?? const <Owner>[])
        o.id: o.name,
    };
    final devices = {
      for (final d in ref.watch(devicesProvider).value ?? const <Device>[])
        d.id: d.name,
    };
    final providers = {
      for (final p
          in ref.watch(providersListProvider).value ??
              const <TelecomProvider>[])
        p.id: p.name,
    };
    String groupName(String? key) => switch (filter.groupBy) {
      GroupBy.owner => key == null ? 'No owner' : owners[key] ?? 'Unknown',
      GroupBy.device => key == null ? 'Unassigned' : devices[key] ?? 'Unknown',
      GroupBy.country =>
        key == null
            ? 'Unknown'
            : '${Country.flagEmoji(key)} ${CountryCatalogue.byIso(key)?.name ?? key}',
      GroupBy.provider =>
        key == null ? 'No provider' : providers[key] ?? 'Unknown',
      GroupBy.none => '',
    };
    return [
      for (final entry in groups.entries) ...[
        if (filter.groupBy != GroupBy.none)
          SliverToBoxAdapter(
            child: SectionHeader(
              '${groupName(entry.key)} · ${entry.value.length}',
            ),
          ),
        SliverList.builder(
          itemCount: entry.value.length,
          itemBuilder: (context, i) => ConnectionTile(
            entry.value[i],
            showOwner: filter.groupBy != GroupBy.owner,
          ),
        ),
      ],
    ];
  }
}

/// One quiet line describing what is applied (not interactive filters —
/// those all live in the filter sheet).
class _AppliedBar extends ConsumerWidget {
  const _AppliedBar({
    required this.filter,
    required this.shown,
    required this.total,
  });

  final ConnectionFilter filter;
  final int shown;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final parts = <String>[
      if (filter.category != CategoryTab.all) filter.category.label,
      if (filter.status != StatusTab.all) filter.status.label,
      if (filter.activeFilterCount > 0) '${filter.activeFilterCount} more',
    ];
    final sortNote = filter.groupBy == GroupBy.none
        ? 'by ${filter.sortBy.label.toLowerCase()}'
        : 'grouped by ${filter.groupBy.label.toLowerCase()}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              parts.isEmpty
                  ? '$total connections · $sortNote'
                  : '$shown of $total · ${parts.join(' · ')}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (parts.isNotEmpty)
            TextButton(
              onPressed: () {
                final f = ref.read(connectionFilterProvider);
                ref
                    .read(connectionFilterProvider.notifier)
                    .set(
                      ConnectionFilter(
                        query: f.query,
                        sortBy: f.sortBy,
                        groupBy: f.groupBy,
                      ),
                    );
              },
              child: const Text('Reset'),
            ),
        ],
      ),
    );
  }
}

/// "What do you want to add?" glass sheet, used by the Connections header.
Future<void> addConnection(BuildContext context, WidgetRef ref) async {
  if (!await ensureSelf(context, ref) || !context.mounted) return;
  final kind = await pickOption<ConnectionKind>(
    context,
    ref,
    title: 'Add a connection',
    options: ConnectionKind.values,
    label: (k) => k.label,
    icon: (k) => switch (k) {
      ConnectionKind.mobileSim => Icons.sim_card_outlined,
      ConnectionKind.broadband => Icons.router_outlined,
      ConnectionKind.fixedWireless => Icons.settings_input_antenna,
      ConnectionKind.dataConnection => Icons.wifi_tethering,
      ConnectionKind.other => Icons.cell_tower,
    },
    subtitle: (k) => switch (k) {
      ConnectionKind.mobileSim => 'Prepaid or postpaid phone number',
      ConnectionKind.broadband => 'Fiber, cable or DSL home internet',
      ConnectionKind.fixedWireless => 'AirFiber, 5G home internet',
      ConnectionKind.dataConnection => 'Data SIM, dongle or hotspot',
      ConnectionKind.other => 'Any other telecom service',
    },
  );
  if (kind != null && context.mounted) {
    context.push('/connection/new?kind=${kind.name}');
  }
}

/// The single filter sheet, in Liquid Glass: categories on the left, the
/// chosen category's options on the right, Reset at the top and Apply at
/// the bottom. Changes are drafted in the sheet and only applied on Apply.
Future<void> showConnectionFilters(BuildContext context, WidgetRef ref) =>
    showAppSheet<void>(
      context,
      ref,
      tall: true,
      clearGlass: true,
      builder: (ctx) => const _FilterSheet(),
    );

enum _Pane {
  type('Type', Icons.category_outlined),
  status('Status', Icons.flag_outlined),
  sort('Sort by', Icons.sort_rounded),
  group('Group by', Icons.view_agenda_outlined),
  recharge('Recharge', Icons.event_available_outlined),
  service('Service', Icons.power_settings_new),
  owner('Owner', Icons.person_outline),
  device('Device', Icons.smartphone),
  provider('Provider', Icons.cell_tower),
  country('Country', Icons.public),
  simType('SIM type', Icons.sim_card_outlined),
  slot('SIM slot', Icons.view_week_outlined),
  more('More', Icons.star_outline);

  const _Pane(this.label, this.icon);
  final String label;
  final IconData icon;

  bool get simOnly => this == recharge || this == simType || this == slot;

  /// Whether [f] differs from the default for this pane.
  bool isSet(ConnectionFilter f) => switch (this) {
    type => f.category != CategoryTab.all,
    status => f.status != StatusTab.all,
    sort => f.sortBy != const ConnectionFilter().sortBy,
    group => f.groupBy != GroupBy.none,
    recharge => f.validityStatus != null,
    service => f.serviceStatus != null,
    owner => f.ownerId != null,
    device => f.deviceId != null,
    provider => f.providerId != null,
    country => f.countryIso != null,
    simType => f.simForm != null,
    slot => f.simSlot != null,
    more => f.favouritesOnly,
  };
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late ConnectionFilter _draft = ref.read(connectionFilterProvider);
  _Pane _pane = _Pane.type;

  void _set(ConnectionFilter f) => setState(() => _draft = f);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final views =
        ref.watch(connectionViewsProvider).value ?? const <ConnectionView>[];
    final f = _draft;
    final simFilters =
        f.category == CategoryTab.sims ||
        f.category == CategoryTab.data ||
        f.category == CategoryTab.all;
    final panes = [
      for (final p in _Pane.values)
        if (!p.simOnly || simFilters) p,
    ];
    final pane = panes.contains(_pane) ? _pane : _Pane.type;
    final matching = f.apply(views).length;
    // The sheet can reach under the gesture bar; keep Apply above it.
    final bottomInset = sheetBottomInset(context);
    final changed =
        filterCount(f) +
        (f.sortBy != const ConnectionFilter().sortBy ? 1 : 0) +
        (f.groupBy != GroupBy.none ? 1 : 0);

    return Column(
      children: [
        // ---------------------------------------------------- top: reset
        Padding(
          // Clear of the sheet's drag handle.
          padding: EdgeInsets.fromLTRB(20, sheetTopPadding(context), 14, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter and sort', style: theme.textTheme.titleLarge),
                    Text(
                      changed == 0
                          ? 'Showing everything'
                          : '$changed change${changed == 1 ? '' : 's'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: changed == 0 ? 0 : 1,
                duration: const Duration(milliseconds: 180),
                child: IgnorePointer(
                  ignoring: changed == 0,
                  child: GlassWideButton(
                    label: 'Reset',
                    icon: Icons.restart_alt_rounded,
                    prominent: false,
                    width: 104,
                    height: 40,
                    onPressed: () => _set(ConnectionFilter(query: f.query)),
                  ),
                ),
              ),
            ],
          ),
        ),
        // ------------------------------------- left rail | right options
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 128,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(10, 0, 4, 12),
                  children: [
                    for (final p in panes)
                      _RailItem(
                        pane: p,
                        selected: p == pane,
                        isSet: p.isSet(f),
                        onTap: () => setState(() => _pane = p),
                      ),
                  ],
                ),
              ),
              VerticalDivider(
                width: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: KeyedSubtree(
                    key: ValueKey(pane),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 16, 8),
                          child: Text(
                            pane.label,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Expanded(child: _options(pane, views)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // ------------------------------------------------- bottom: apply
        Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, bottomInset),
          child: GlassWideButton(
            label: 'Show $matching connection${matching == 1 ? '' : 's'}',
            icon: Icons.check_rounded,
            onPressed: () {
              ref.read(connectionFilterProvider.notifier).set(_draft);
              Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }

  Widget _options(_Pane pane, List<ConnectionView> views) {
    final f = _draft;
    final owners = ref.watch(ownersProvider).value ?? const <Owner>[];
    final devices = ref.watch(devicesProvider).value ?? const <Device>[];
    final providers =
        ref.watch(providersListProvider).value ?? const <TelecomProvider>[];

    Widget list<T>(
      List<T> values,
      T selected,
      String Function(T) label,
      ValueChanged<T> onSelected, {
      int Function(T)? count,
      Widget Function(T)? leading,
    }) => ListView(
      padding: const EdgeInsets.fromLTRB(8, 0, 12, 12),
      children: [
        for (final v in values)
          SheetOptionRow(
            label: label(v),
            selected: v == selected,
            count: count?.call(v),
            leading: leading?.call(v),
            onTap: () => onSelected(v),
          ),
      ],
    );

    int countWhere(bool Function(ConnectionView) test) =>
        views.where(test).length;

    switch (pane) {
      case _Pane.type:
        return list<CategoryTab>(
          CategoryTab.values,
          f.category,
          (c) => c.label,
          (c) => _set(f.copyWith(category: c, status: StatusTab.all)),
        );
      case _Pane.status:
        return list<StatusTab>(
          StatusTab.forCategory(f.category),
          f.status,
          (s) => s.label,
          (s) => _set(f.copyWith(status: s)),
          count: (s) =>
              countWhere((v) => f.matchesExceptStatus(v) && s.matches(v)),
        );
      case _Pane.sort:
        return list<SortBy>(
          SortBy.values,
          f.sortBy,
          (s) => s.label,
          (s) => _set(f.copyWith(sortBy: s)),
        );
      case _Pane.group:
        return list<GroupBy>(
          GroupBy.values,
          f.groupBy,
          (g) => g.label,
          (g) => _set(f.copyWith(groupBy: g)),
        );
      case _Pane.recharge:
        return list<ValidityStatus?>(
          [null, ...ValidityStatus.values],
          f.validityStatus,
          (s) => s?.label ?? 'Any',
          (s) => _set(f.copyWith(validityStatus: () => s)),
        );
      case _Pane.service:
        return list<ServiceStatus?>(
          [null, ...ServiceStatus.values],
          f.serviceStatus,
          (s) => s?.label ?? 'Any',
          (s) => _set(f.copyWith(serviceStatus: () => s)),
        );
      case _Pane.owner:
        return list<String?>(
          [null, ...owners.map((o) => o.id)],
          f.ownerId,
          (id) =>
              id == null ? 'Anyone' : owners.firstWhere((o) => o.id == id).name,
          (id) => _set(f.copyWith(ownerId: () => id)),
          count: (id) => id == null
              ? views.length
              : countWhere((v) => v.connection.ownerId == id),
          leading: (id) => id == null
              ? const Icon(Icons.groups_outlined, size: 22)
              : OwnerAvatar(
                  owner: owners.firstWhere((o) => o.id == id),
                  size: 26,
                ),
        );
      case _Pane.device:
        return list<String?>(
          [null, ...devices.map((d) => d.id)],
          f.deviceId,
          (id) => id == null
              ? 'Any device'
              : devices.firstWhere((d) => d.id == id).name,
          (id) => _set(f.copyWith(deviceId: () => id)),
          count: (id) => id == null
              ? views.length
              : countWhere((v) => v.connection.deviceId == id),
          leading: (id) => id == null
              ? const Icon(Icons.devices_other_outlined, size: 22)
              : DeviceIcon.of(devices.firstWhere((d) => d.id == id), size: 26),
        );
      case _Pane.provider:
        final used = {for (final v in views) ?v.connection.providerId};
        final options = providers.where((p) => used.contains(p.id)).toList();
        return list<String?>(
          [null, ...options.map((p) => p.id)],
          f.providerId,
          (id) => id == null
              ? 'Any provider'
              : options.firstWhere((p) => p.id == id).name,
          (id) => _set(f.copyWith(providerId: () => id)),
          count: (id) => id == null
              ? views.length
              : countWhere((v) => v.connection.providerId == id),
          leading: (id) => id == null
              ? const Icon(Icons.cell_tower, size: 22)
              : ProviderLogo(
                  provider: options.firstWhere((p) => p.id == id),
                  kind: ConnectionKind.mobileSim,
                  size: 26,
                ),
        );
      case _Pane.country:
        final inUse = [
          ...{for (final v in views) v.connection.countryIso, ?f.countryIso},
        ]..sort();
        return ListView(
          padding: const EdgeInsets.fromLTRB(8, 0, 12, 12),
          children: [
            SheetOptionRow(
              label: 'All countries',
              selected: f.countryIso == null,
              onTap: () => _set(f.copyWith(countryIso: () => null)),
            ),
            for (final iso in inUse)
              SheetOptionRow(
                label:
                    '${Country.flagEmoji(iso)}  ${CountryCatalogue.byIso(iso)?.name ?? iso}',
                selected: f.countryIso == iso,
                count: countWhere((v) => v.connection.countryIso == iso),
                onTap: () => _set(f.copyWith(countryIso: () => iso)),
              ),
            SheetOptionRow(
              label: 'Other country…',
              selected: false,
              leading: const Icon(Icons.travel_explore, size: 22),
              onTap: () async {
                final c = await pickCountry(context, ref);
                if (c != null) _set(_draft.copyWith(countryIso: () => c.iso));
              },
            ),
          ],
        );
      case _Pane.simType:
        return list<SimForm?>(
          [null, ...SimForm.values],
          f.simForm,
          (s) => s?.label ?? 'Any',
          (s) => _set(f.copyWith(simForm: () => s)),
        );
      case _Pane.slot:
        return list<SimSlot?>(
          [null, ...SimSlot.values],
          f.simSlot,
          (s) => s?.label ?? 'Any',
          (s) => _set(f.copyWith(simSlot: () => s)),
        );
      case _Pane.more:
        return ListView(
          padding: const EdgeInsets.fromLTRB(8, 0, 12, 12),
          children: [
            SheetSwitchRow(
              title: 'Favourites only',
              value: f.favouritesOnly,
              onChanged: (v) => _set(f.copyWith(favouritesOnly: v)),
            ),
          ],
        );
    }
  }
}

/// A category in the left rail. The selected one sits on a glass pill.
class _RailItem extends ConsumerWidget {
  const _RailItem({
    required this.pane,
    required this.selected,
    required this.isSet,
    required this.onTap,
  });

  final _Pane pane;
  final bool selected;
  final bool isSet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final row = Row(
      children: [
        Icon(
          pane.icon,
          size: 19,
          color: selected ? scheme.primary : scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            pane.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ),
        if (isSet)
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
    final glass = useGlass(context, ref);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selected,
        label: '${pane.label}${isSet ? ', filtered' : ''}',
        excludeSemantics: true,
        child: selected && glass
            ? GlassButton.custom(
                onTap: onTap,
                width: 114,
                height: 44,
                useOwnLayer: true,
                shape: const LiquidRoundedSuperellipse(borderRadius: 14),
                style: GlassButtonStyle.filled,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: row,
                ),
              )
            : InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onTap,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer.withValues(alpha: 0.7)
                        : null,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: row,
                ),
              ),
      ),
    );
  }
}

/// One option on the right: label, optional count and a check when chosen.
