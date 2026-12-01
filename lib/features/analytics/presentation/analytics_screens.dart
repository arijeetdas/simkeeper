import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../activity/presentation/timeline_list.dart';
import '../../connections/domain/connection_view.dart';
import '../../countries/data/country_catalogue.dart';
import '../../dashboard/presentation/dashboard_screen.dart' show UpcomingTile;
import '../domain/expense_ledger.dart';

enum _Preset {
  month('This month'),
  three('Last 3 months'),
  twelve('Last 12 months'),
  year('This year'),
  all('All time'),
  custom('Custom range');

  const _Preset(this.label);
  final String label;
}

enum _SourceFilter {
  all('All'),
  recharges('Recharges'),
  bills('Bill payments'),
  other('Other payments'),
  refunds('Refunds');

  const _SourceFilter(this.label);
  final String label;

  bool matches(ExpenseSource s) => switch (this) {
    all => true,
    recharges => s == ExpenseSource.recharge,
    bills => s == ExpenseSource.billPayment,
    other => s == ExpenseSource.otherPayment,
    refunds => s == ExpenseSource.refund,
  };
}

/// Full expense picture: totals, trend, breakdowns, upcoming costs and every
/// recorded transaction. Amounts are never converted between currencies.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key, this.connectionId});
  final String? connectionId;

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  _Preset _preset = _Preset.twelve;
  DateRange? _custom;
  ExpenseGroup _group = ExpenseGroup.connectionKind;
  _SourceFilter _source = _SourceFilter.all;
  String? _currency;
  bool _includeExcluded = false;
  int _txShown = 40;

  // The choices stick (saved on this device) so the page opens the way the
  // user left it. The per-connection view keeps its own defaults.
  static const _k = 'expenses.';
  bool get _remember => widget.connectionId == null;

  @override
  void initState() {
    super.initState();
    if (!_remember) return;
    final p = ref.read(sharedPreferencesProvider);
    T? pick<T extends Enum>(List<T> values, String key) {
      final name = p.getString('$_k$key');
      return values.where((v) => v.name == name).firstOrNull;
    }

    _preset = pick(_Preset.values, 'preset') ?? _preset;
    _group = pick(ExpenseGroup.values, 'group') ?? _group;
    _source = pick(_SourceFilter.values, 'source') ?? _source;
    _currency = p.getString('${_k}currency');
    _includeExcluded = p.getBool('${_k}includeExcluded') ?? false;
    final from = LocalDate.tryParse(p.getString('${_k}from'));
    final to = LocalDate.tryParse(p.getString('${_k}to'));
    if (from != null && to != null && !to.isBefore(from)) {
      _custom = DateRange(from, to);
    } else if (_preset == _Preset.custom) {
      _preset = _Preset.twelve;
    }
  }

  /// setState that also saves the choices.
  void _choose(VoidCallback change) {
    setState(change);
    if (!_remember) return;
    final p = ref.read(sharedPreferencesProvider);
    p.setString('${_k}preset', _preset.name);
    p.setString('${_k}group', _group.name);
    p.setString('${_k}source', _source.name);
    p.setBool('${_k}includeExcluded', _includeExcluded);
    if (_currency != null) p.setString('${_k}currency', _currency!);
    if (_custom != null) {
      p.setString('${_k}from', _custom!.start.toIso());
      p.setString('${_k}to', _custom!.end.toIso());
    }
  }

  DateRange _range(LocalDate today, List<ExpenseEntry> all) =>
      switch (_preset) {
        _Preset.month => DateRange.thisMonth(today),
        _Preset.three => DateRange.lastMonths(today, 3),
        _Preset.twelve => DateRange.lastMonths(today, 12),
        _Preset.year => DateRange.thisYear(today),
        _Preset.all => DateRange(
          all.isEmpty
              ? today.startOfMonth
              : all.map((e) => e.date).reduce(LocalDate.min).startOfMonth,
          today,
        ),
        _Preset.custom => _custom ?? DateRange.lastMonths(today, 12),
      };

  /// The same-length period immediately before [r].
  static DateRange _previous(DateRange r) {
    final days = r.start.daysUntil(r.end) + 1;
    return DateRange(r.start.addDays(-days), r.start.addDays(-1));
  }

  Future<void> _choosePeriod() async {
    await showAppSheet<void>(
      context,
      ref,
      clearGlass: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final theme = Theme.of(ctx);
          final scheme = theme.colorScheme;
          final isCustom = _preset == _Preset.custom && _custom != null;

          Future<void> pickFrom() async {
            final d = await pickDate(
              ctx,
              initial: _custom?.start,
              title: 'From',
            );
            if (d == null) return;
            final end = _custom?.end ?? LocalDate.today();
            setLocal(() {});
            _choose(() {
              _custom = DateRange(d, end.isBefore(d) ? d : end);
              _preset = _Preset.custom;
            });
          }

          Future<void> pickTo() async {
            final d = await pickDate(
              ctx,
              initial: _custom?.end,
              first: _custom?.start,
              title: 'To',
            );
            if (d == null) return;
            final start = _custom?.start ?? d.startOfMonth;
            setLocal(() {});
            _choose(() {
              _custom = DateRange(start.isAfter(d) ? d : start, d);
              _preset = _Preset.custom;
            });
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              16,
              sheetTopPadding(ctx),
              16,
              sheetBottomInset(ctx),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                  child: Text('Period', style: theme.textTheme.titleLarge),
                ),
                for (final p in _Preset.values.where(
                  (p) => p != _Preset.custom,
                ))
                  SheetOptionRow(
                    label: p.label,
                    selected: _preset == p,
                    onTap: () {
                      _choose(() => _preset = p);
                      Navigator.pop(ctx);
                    },
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Custom range',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (isCustom)
                        Icon(
                          Icons.radio_button_checked_rounded,
                          size: 22,
                          color: scheme.primary,
                        ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: GlassWideButton(
                        label: _custom == null
                            ? 'From'
                            : Fmt.date(_custom!.start),
                        icon: Icons.event_rounded,
                        prominent: false,
                        height: 46,
                        onPressed: pickFrom,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GlassWideButton(
                        label: _custom == null ? 'To' : Fmt.date(_custom!.end),
                        icon: Icons.event_rounded,
                        prominent: false,
                        height: 46,
                        onPressed: pickTo,
                      ),
                    ),
                  ],
                ),
                if (widget.connectionId == null) ...[
                  const SizedBox(height: 10),
                  SheetSwitchRow(
                    title: 'Include excluded connections',
                    subtitle: 'Connections you left out of expenses',
                    value: _includeExcluded,
                    onChanged: (v) {
                      setLocal(() {});
                      _choose(() => _includeExcluded = v);
                    },
                  ),
                ],
                const SizedBox(height: 14),
                GlassWideButton(
                  label: 'Done',
                  icon: Icons.check_rounded,
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final all =
        ref.watch(allConnectionViewsProvider).value ?? const <ConnectionView>[];
    final views = widget.connectionId == null
        ? all
        : all.where((v) => v.id == widget.connectionId).toList();
    final ledger = ExpenseLedger.fromViews(
      views,
      includeExcluded: _includeExcluded || widget.connectionId != null,
    );
    final range = _range(today, ledger.entries);
    final prevRange = _previous(range);
    final total = ledger.total(range);
    final currencies = {
      ...total.sorted.map((e) => e.key),
      ...ledger.entries.map((e) => e.currency),
      ref.watch(settingsProvider).defaultCurrency,
    }.toList();
    final currency = _currency != null && currencies.contains(_currency)
        ? _currency!
        : currencies.first;
    final names = {for (final v in all) v.id: v};
    final owners = {
      for (final o in ref.watch(ownersProvider).value ?? const <Owner>[])
        o.id: o.name,
    };
    final providers = {
      for (final p
          in ref.watch(providersListProvider).value ??
              const <TelecomProvider>[])
        p.id: p.name,
    };

    final inRange = ledger
        .inRange(range)
        .where((e) => e.currency == currency)
        .toList();
    final sum = inRange.fold<int>(0, (s, e) => s + e.amount);
    final prevSum = ledger.total(prevRange).of(currency);
    final months = ledger.byMonth(range);
    final monthValues = [for (final t in months.values) t.of(currency)];
    final monthCount = months.length.clamp(1, 1000);
    final avg = (sum / monthCount).round();
    final estimate = estimatedMonthly(views).of(currency);
    final otherCurrencies = total.sorted
        .where((e) => e.key != currency)
        .toList();

    String groupLabel(String? key) => switch (_group) {
      ExpenseGroup.owner ||
      ExpenseGroup.payer => key == null ? 'No one' : owners[key] ?? '—',
      ExpenseGroup.provider => key == null ? 'Unknown' : providers[key] ?? '—',
      ExpenseGroup.country =>
        key == null
            ? '—'
            : '${Country.flagEmoji(key)} ${CountryCatalogue.byIso(key)?.name ?? key}',
      ExpenseGroup.connectionKind =>
        ConnectionKind.values.where((k) => k.name == key).firstOrNull?.label ??
            '—',
      ExpenseGroup.connection => names[key]?.title ?? 'Deleted',
    };

    final periodLabel = _preset == _Preset.custom && _custom != null
        ? '${Fmt.dateShort(_custom!.start, today: today)} – ${Fmt.dateShort(_custom!.end, today: today)}'
        : _preset.label;

    return Scaffold(
      appBar: GAppBar(
        title: Text(
          widget.connectionId == null
              ? 'Expenses'
              : names[widget.connectionId]?.title ?? 'Expenses',
        ),
        actions: [
          if (currencies.length > 1)
            HeaderMenu(
              icon: Icons.currency_exchange_rounded,
              tooltip: 'Currency',
              actions: [
                for (final c in currencies)
                  MenuAction(
                    c,
                    c == currency
                        ? Icons.check_rounded
                        : Icons.payments_outlined,
                    () => _choose(() => _currency = c),
                  ),
              ],
            ),
          HeaderIconButton(
            icon: Icons.date_range_rounded,
            tooltip: 'Choose period',
            onPressed: _choosePeriod,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              // ------------------------------------------------ summary
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.heroGradient(theme.colorScheme),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: _Summary(
                      period: periodLabel,
                      range: range,
                      currency: currency,
                      sum: sum,
                      prevSum: prevSum,
                      avg: avg,
                      count: inRange.length,
                      estimate: estimate,
                      others: otherCurrencies,
                      onPeriod: _choosePeriod,
                    ),
                  ),
                ),
              ),

              // ------------------------------------------------- trend
              const SectionHeader('Monthly trend'),
              SectionCard(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: TrendBarChart(
                      semanticTitle: 'Spending per month in $currency',
                      labels: [
                        for (final m in months.keys)
                          months.length > 12 ? Fmt.month(m) : Fmt.monthShort(m),
                      ],
                      values: [for (final v in monthValues) v < 0 ? 0 : v],
                      formatValue: (v) => Fmt.money(v, currency),
                    ),
                  ),
                  if (monthValues.any((v) => v > 0))
                    _TrendFacts(months: months, currency: currency),
                ],
              ),

              // ------------------------------------------------ flow
              const SectionHeader('Money flow'),
              _Flow(entries: inRange, currency: currency),

              // ------------------------------------------- breakdown
              SectionHeader('Breakdown · $currency'),
              SectionCard(
                children: [
                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                      children: [
                        for (final (g, l) in const [
                          (ExpenseGroup.connectionKind, 'Type'),
                          (ExpenseGroup.payer, 'Payer'),
                          (ExpenseGroup.owner, 'Owner'),
                          (ExpenseGroup.provider, 'Provider'),
                          (ExpenseGroup.country, 'Country'),
                          (ExpenseGroup.connection, 'Connection'),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(l),
                              selected: _group == g,
                              onSelected: (_) => _choose(() => _group = g),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Builder(
                      builder: (context) {
                        final groups = ledger.groupBy(_group, range);
                        final items = [
                          for (final e in groups.entries)
                            if (e.value.of(currency) > 0)
                              RankedItem(
                                label: groupLabel(e.key),
                                value: e.value.of(currency),
                                valueText:
                                    '${Fmt.money(e.value.of(currency), currency)}'
                                    '${sum > 0 ? ' · ${(e.value.of(currency) * 100 / sum).round()}%' : ''}',
                              ),
                        ];
                        return items.isEmpty
                            ? const Text('Nothing recorded in this period.')
                            : RankedBars(items: items, maxItems: 8);
                      },
                    ),
                  ),
                ],
              ),

              // ---------------------------------------- top connections
              if (widget.connectionId == null) ...[
                const SectionHeader('Top connections'),
                Builder(
                  builder: (context) {
                    final byConn =
                        ledger
                            .groupBy(ExpenseGroup.connection, range)
                            .entries
                            .where((e) => e.value.of(currency) > 0)
                            .toList()
                          ..sort(
                            (a, b) => b.value
                                .of(currency)
                                .compareTo(a.value.of(currency)),
                          );
                    if (byConn.isEmpty) {
                      return const SectionCard(
                        children: [
                          ListTile(
                            title: Text('Nothing recorded in this period'),
                          ),
                        ],
                      );
                    }
                    return SectionCard(
                      children: [
                        for (final e in byConn.take(5))
                          Builder(
                            builder: (context) {
                              final v = names[e.key];
                              return ListTile(
                                leading: v == null
                                    ? const Icon(Icons.link_off)
                                    : ProviderLogo(
                                        provider: v.provider,
                                        kind: v.kind,
                                        size: 36,
                                      ),
                                title: Text(v?.title ?? 'Deleted connection'),
                                subtitle: Text(
                                  v == null
                                      ? ''
                                      : '${v.identifier} · ${v.ownerName}',
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      Fmt.money(e.value.of(currency), currency),
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    if (sum > 0)
                                      Text(
                                        '${(e.value.of(currency) * 100 / sum).round()}%',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                  ],
                                ),
                                onTap: v == null
                                    ? null
                                    : () => context.push('/connection/${v.id}'),
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
              ],

              // ------------------------------------------- upcoming
              Builder(
                builder: (context) {
                  final upcoming =
                      upcomingItems(
                            views,
                            today: today,
                            withinDays: 30,
                            includeOverdue: true,
                          )
                          .where(
                            (u) => u.amount != null && u.currency == currency,
                          )
                          .toList();
                  if (upcoming.isEmpty) return const SizedBox.shrink();
                  final expected = upcoming.fold<int>(
                    0,
                    (s, u) => s + u.amount!,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        'Expected in the next 30 days · ≈ ${Fmt.money(expected, currency)}',
                      ),
                      SectionCard(
                        children: [
                          for (final u in upcoming.take(6))
                            UpcomingTile(u, today: today),
                          if (upcoming.length > 6)
                            ListTile(
                              title: Text('${upcoming.length - 6} more'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push('/upcoming'),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),

              // --------------------------------------- transactions
              SectionHeader('Transactions · ${inRange.length}'),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final f in _SourceFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(f.label),
                          selected: _source == f,
                          onSelected: (_) => _choose(() {
                            _source = f;
                            _txShown = 40;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              ..._transactions(inRange, names, owners),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _transactions(
    List<ExpenseEntry> entries,
    Map<String, ConnectionView> names,
    Map<String, String> owners,
  ) {
    final theme = Theme.of(context);
    final filtered = entries.where((e) => _source.matches(e.source)).toList();
    if (filtered.isEmpty) {
      return [
        const SectionCard(
          children: [ListTile(title: Text('No transactions in this period'))],
        ),
      ];
    }
    final shown = filtered.take(_txShown).toList();
    final byMonth = <LocalDate, List<ExpenseEntry>>{};
    for (final e in shown) {
      (byMonth[e.date.startOfMonth] ??= []).add(e);
    }
    return [
      for (final m in byMonth.entries)
        SectionCard(
          title: Fmt.month(m.key),
          trailing: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              Fmt.money(
                filtered
                    .where((e) => e.date.startOfMonth == m.key)
                    .fold<int>(0, (s, e) => s + e.amount),
                m.value.first.currency,
              ),
              style: theme.textTheme.titleSmall,
            ),
          ),
          children: [
            for (final e in m.value)
              Builder(
                builder: (context) {
                  final v = names[e.connectionId];
                  final (icon, kind) = switch (e.source) {
                    ExpenseSource.recharge => (Icons.bolt_rounded, 'Recharge'),
                    ExpenseSource.billPayment => (
                      Icons.receipt_long_outlined,
                      'Bill payment',
                    ),
                    ExpenseSource.otherPayment => (
                      Icons.payments_outlined,
                      'Payment',
                    ),
                    ExpenseSource.refund => (Icons.undo_rounded, 'Refund'),
                  };
                  return ListTile(
                    dense: true,
                    leading: v == null
                        ? Icon(icon)
                        : ProviderLogo(
                            provider: v.provider,
                            kind: v.kind,
                            size: 32,
                          ),
                    title: Text(v?.title ?? 'Deleted connection'),
                    subtitle: Text(
                      [
                        Fmt.dateShort(e.date),
                        kind,
                        if (e.payerId != null) owners[e.payerId] ?? '',
                      ].where((s) => s.isNotEmpty).join(' · '),
                    ),
                    trailing: Text(
                      '${e.amount < 0 ? '−' : ''}${Fmt.money(e.amount.abs(), e.currency)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: e.amount < 0
                            ? AppTheme.success(theme.colorScheme)
                            : null,
                      ),
                    ),
                    onTap: v == null
                        ? null
                        : () => context.push('/connection/${v.id}'),
                  );
                },
              ),
          ],
        ),
      if (filtered.length > shown.length)
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton(
            onPressed: () => setState(() => _txShown += 60),
            child: Text('Show more (${filtered.length - shown.length} left)'),
          ),
        ),
    ];
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({
    required this.period,
    required this.range,
    required this.currency,
    required this.sum,
    required this.prevSum,
    required this.avg,
    required this.count,
    required this.estimate,
    required this.others,
    required this.onPeriod,
  });

  final String period;
  final DateRange range;
  final String currency;
  final int sum;
  final int prevSum;
  final int avg;
  final int count;
  final int estimate;
  final List<MapEntry<String, int>> others;
  final VoidCallback onPeriod;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final on = useGlass(context, ref)
        ? Colors.white
        : scheme.onPrimaryContainer;
    final change = prevSum == 0 ? null : (sum - prevSum) * 100 / prevSum;
    Widget fact(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: on.withValues(alpha: 0.8), fontSize: 12),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: on,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onPeriod,
            borderRadius: BorderRadius.circular(10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  period,
                  style: TextStyle(
                    color: on.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.expand_more_rounded,
                  color: on.withValues(alpha: 0.9),
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Fmt.money(sum, currency),
              style: TextStyle(
                color: on,
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
          ),
          if (others.isNotEmpty)
            Text(
              '+ ${others.map((e) => Fmt.money(e.value, e.key)).join(' + ')} in other currencies',
              style: TextStyle(
                color: on.withValues(alpha: 0.85),
                fontSize: 12.5,
              ),
            ),
          if (change != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(
                    change >= 0
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: on,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '${change >= 0 ? '+' : ''}${change.toStringAsFixed(0)}% vs previous ${range.start.daysUntil(range.end) + 1} days',
                      style: TextStyle(
                        color: on.withValues(alpha: 0.9),
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              fact('Per month', Fmt.money(avg, currency)),
              fact('Transactions', '$count'),
              fact(
                'Estimated / month',
                estimate == 0 ? '—' : '≈ ${Fmt.money(estimate, currency)}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Recorded = recharges and payments, minus refunds. Bills count only when paid; '
            'waived bills count as nothing.',
            style: TextStyle(color: on.withValues(alpha: 0.75), fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _TrendFacts extends StatelessWidget {
  const _TrendFacts({required this.months, required this.currency});

  final Map<LocalDate, MoneyTotals> months;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = months.entries.toList();
    final nonZero = entries.where((e) => e.value.of(currency) > 0).toList();
    final high = entries.reduce(
      (a, b) => b.value.of(currency) > a.value.of(currency) ? b : a,
    );
    final low = nonZero.isEmpty
        ? null
        : nonZero.reduce(
            (a, b) => b.value.of(currency) < a.value.of(currency) ? b : a,
          );
    Widget fact(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Row(
        children: [
          fact(
            'Highest',
            '${Fmt.monthShort(high.key)} · ${Fmt.money(high.value.of(currency), currency)}',
          ),
          if (low != null)
            fact(
              'Lowest',
              '${Fmt.monthShort(low.key)} · ${Fmt.money(low.value.of(currency), currency)}',
            ),
          fact('Active months', '${nonZero.length} of ${entries.length}'),
        ],
      ),
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow({required this.entries, required this.currency});

  final List<ExpenseEntry> entries;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    int sumOf(ExpenseSource s) => entries
        .where((e) => e.source == s)
        .fold<int>(0, (a, e) => a + e.amount.abs());
    final parts = [
      (
        Icons.bolt_rounded,
        'Recharges',
        sumOf(ExpenseSource.recharge),
        scheme.primary,
      ),
      (
        Icons.receipt_long_outlined,
        'Bill payments',
        sumOf(ExpenseSource.billPayment),
        scheme.tertiary,
      ),
      (
        Icons.payments_outlined,
        'Other payments',
        sumOf(ExpenseSource.otherPayment),
        scheme.secondary,
      ),
      (
        Icons.undo_rounded,
        'Refunds',
        sumOf(ExpenseSource.refund),
        AppTheme.success(scheme),
      ),
    ];
    final gross = parts.take(3).fold<int>(0, (s, p) => s + p.$3);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, c) {
          final columns = c.maxWidth >= 560 ? 4 : 2;
          final w = (c.maxWidth - (columns - 1) * 10) / columns;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final p in parts)
                SizedBox(
                  width: w,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(p.$1, size: 18, color: p.$4),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  p.$2,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${p.$2 == 'Refunds' && p.$3 > 0 ? '−' : ''}${Fmt.money(p.$3, currency)}',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          if (p.$2 != 'Refunds' && gross > 0) ...[
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: p.$3 / gross,
                                minHeight: 5,
                                color: p.$4,
                                backgroundColor: p.$4.withValues(alpha: 0.12),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(recentActivityProvider);
    return Scaffold(
      appBar: GAppBar(title: const Text('Recent activity')),
      body: events.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(e),
        data: (list) => list.isEmpty
            ? const EmptyState(
                icon: Icons.history,
                title: 'No activity yet',
                message: 'Changes you make appear here.',
              )
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) => TimelineTile(
                  list[i],
                  showConnection: true,
                  isLast: i == list.length - 1,
                  onTap: list[i].connectionId == null
                      ? null
                      : () =>
                            context.push('/connection/${list[i].connectionId}'),
                ),
              ),
      ),
    );
  }
}

class UpcomingScreen extends ConsumerWidget {
  const UpcomingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final views =
        ref.watch(connectionViewsProvider).value ?? const <ConnectionView>[];
    final today = ref.watch(todayProvider);
    final items = upcomingItems(views, today: today, withinDays: 120);
    final custom =
        (ref.watch(customRemindersProvider).value ?? const <CustomReminder>[])
            .where((c) => c.enabled && !c.date.isBefore(today))
            .toList();
    final byMonth = <LocalDate, List<UpcomingItem>>{};
    for (final i in items) {
      (byMonth[i.date.isBefore(today)
                  ? today.startOfMonth
                  : i.date.startOfMonth] ??=
              [])
          .add(i);
    }
    return Scaffold(
      appBar: GAppBar(title: const Text('Upcoming')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          if (items.isEmpty && custom.isEmpty)
            const EmptyState(
              icon: Icons.event_available,
              title: 'All clear',
              message: 'Nothing due in the next four months.',
            ),
          for (final m in byMonth.entries) ...[
            SectionHeader(Fmt.month(m.key)),
            SectionCard(
              children: [
                for (final u in m.value) UpcomingTile(u, today: today),
              ],
            ),
          ],
          if (custom.isNotEmpty) ...[
            const SectionHeader('Custom reminders'),
            SectionCard(
              children: [
                for (final c in custom)
                  ListTile(
                    leading: const Icon(Icons.alarm),
                    title: Text(c.title),
                    subtitle: Text('${Fmt.date(c.date)} · ${c.repeat.label}'),
                    onTap: () => context.push('/reminders/custom/${c.id}'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
