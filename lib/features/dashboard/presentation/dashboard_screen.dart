import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../activity/presentation/timeline_list.dart';
import '../../analytics/domain/expense_ledger.dart';
import '../../connections/domain/connection_filter.dart';
import '../../connections/domain/connection_view.dart';
import '../../connections/presentation/connections_screen.dart';
import '../../owners/presentation/owner_screens.dart' show OwnerPhoto;
import '../../reminders/domain/reminder_planner.dart';

/// Home: a calm overview. Attention items first, then the money picture,
/// what's coming up, and the household. No add buttons — adding happens in
/// the Connections, People and Devices tabs.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewsAsync = ref.watch(connectionViewsProvider);
    final today = ref.watch(todayProvider);
    final me = ref
        .watch(ownersProvider)
        .value
        ?.where((o) => o.isPrimary)
        .firstOrNull;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    return AppPage(
      title: me == null ? 'SIMKeeper' : 'Hi, ${me.name.split(' ').first}',
      subtitle: '$greeting · ${Fmt.date(today)}',
      actions: [
        HeaderIconButton(
          icon: Icons.sms_outlined,
          tooltip: 'Import recharge SMS',
          onPressed: () => context.push('/sms-import'),
        ),
        HeaderIconButton(
          icon: Icons.insights_rounded,
          tooltip: 'Expenses',
          onPressed: () => context.push('/analytics'),
        ),
      ],
      slivers: [
        ...viewsAsync.when(
          loading: () => [const SliverToBoxAdapter(child: LoadingView())],
          error: (e, _) => [SliverToBoxAdapter(child: ErrorView(e))],
          data: (views) => [
            SliverToBoxAdapter(
              child: views.isEmpty
                  ? _Welcome(
                      people: ref.watch(ownersProvider).value?.length ?? 0,
                      devices: ref.watch(devicesProvider).value?.length ?? 0,
                    )
                  : _HomeBody(views: views, today: today),
            ),
          ],
        ),
      ],
    );
  }
}

/// Lays sections out in one column on phones and two on wide screens.
class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.views, required this.today});

  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = _SpendHero(views: views, today: today);
    final attention = _Attention(views: views, today: today);
    final glance = _AtAGlance(views: views, today: today);
    final upcoming = _ComingUp(views: views, today: today);
    final household = _Household(views: views);
    final mix = _SpendingMix(views: views, today: today);
    final favourites = _Favourites(views: views);
    const activity = _RecentActivity();

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 720;
        Widget column(List<Widget> children) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
        final content = wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: column([hero, attention, upcoming, activity]),
                  ),
                  const SizedBox(width: 4),
                  Expanded(child: column([glance, household, mix, favourites])),
                ],
              )
            : column([
                hero,
                attention,
                glance,
                upcoming,
                household,
                mix,
                favourites,
                activity,
              ]);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: content,
          ),
        );
      },
    );
  }
}

/// Section wrapper: consistent spacing, optional title and trailing link.
class _Section extends StatelessWidget {
  const _Section({required this.child, this.title, this.action, this.onAction});

  final String? title;
  final String? action;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 0, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title!, style: theme.textTheme.titleMedium),
                    ),
                  ),
                  if (action != null)
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onAction,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              action!,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          child,
        ],
      ),
    );
  }
}

void _openConnections(
  BuildContext context,
  WidgetRef ref,
  ConnectionFilter preset,
) {
  ref.read(connectionFilterProvider.notifier).set(preset);
  context.go('/connections');
}

// ------------------------------------------------------------------ hero

/// Lists each connection's share of the estimated monthly cost and how it
/// was worked out.
Future<void> showEstimateBreakdown(
  BuildContext context,
  WidgetRef ref,
  List<ConnectionView> views,
) {
  final items =
      views
          .where(
            (v) =>
                v.estimatedMonthly != null && !v.connection.excludeFromExpenses,
          )
          .toList()
        ..sort((a, b) => b.estimatedMonthly!.compareTo(a.estimatedMonthly!));
  final total = estimatedMonthly(views);
  return showAppSheet<void>(
    context,
    ref,
    clearGlass: true,
    tall: items.length > 5,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final scheme = theme.colorScheme;
      return ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(
          16,
          sheetTopPadding(ctx),
          16,
          sheetBottomInset(ctx),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Estimated monthly cost',
              style: theme.textTheme.titleLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
            child: Text(
              '≈ ${Fmt.totals(total)} a month',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          for (final v in items)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: ProviderLogo(
                provider: v.provider,
                kind: v.kind,
                size: 36,
              ),
              title: Text(v.title),
              subtitle: Text(v.estimateBasis ?? v.identifier),
              trailing: Text(
                '≈ ${Fmt.money(v.estimatedMonthly!, v.estimateCurrency!)}',
                style: theme.textTheme.titleSmall,
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              "Based on each connection's latest recharge or bill, spread "
              'over an average month and rounded. Monthly plans count at '
              'their price. Day-based packs count a little higher than '
              'their price: a 28-day pack is bought about 13 times a year, '
              'not 12. Connections left out of expenses are not included.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _SpendHero extends ConsumerWidget {
  const _SpendHero({required this.views, required this.today});

  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final currency = ref.watch(
      settingsProvider.select((s) => s.defaultCurrency),
    );
    final ledger = ExpenseLedger.fromViews(views);
    final month = ledger.total(DateRange.thisMonth(today));
    final estimate = estimatedMonthly(views);
    final months = ledger.byMonth(DateRange.lastMonths(today, 6));
    final values = [
      for (final t in months.values) t.of(currency).clamp(0, 1 << 52),
    ];
    final max = values.fold<int>(0, (m, v) => v > m ? v : m);
    final others = month.sorted.where((e) => e.key != currency).toList();
    final glass = useGlass(context, ref);
    final onHero = glass ? Colors.white : scheme.onPrimaryContainer;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Semantics(
        button: true,
        label:
            'Spent this month ${Fmt.money(month.of(currency), currency)}. Open expenses',
        child: GestureDetector(
          onTap: () => context.push('/analytics'),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppTheme.heroGradient(scheme),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: HeroCard(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Spent this month',
                          style: TextStyle(
                            color: onHero.withValues(alpha: 0.85),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_outward_rounded,
                          size: 18,
                          color: onHero.withValues(alpha: 0.85),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        Fmt.money(month.of(currency), currency),
                        style: TextStyle(
                          color: onHero,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    if (others.isNotEmpty)
                      Text(
                        '+ ${others.map((e) => Fmt.money(e.value, e.key)).join(' + ')}',
                        style: TextStyle(color: onHero.withValues(alpha: 0.85)),
                      ),
                    const SizedBox(height: 6),
                    if (estimate.isEmpty)
                      Text(
                        'Record recharges and bills to see estimates',
                        style: TextStyle(
                          color: onHero.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      )
                    else
                      // Tap to see how the estimate is made up.
                      Semantics(
                        button: true,
                        hint: 'Shows how the estimate is worked out',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () =>
                              showEstimateBreakdown(context, ref, views),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  'Usually ≈ ${Fmt.totals(estimate)} a month',
                                  style: TextStyle(
                                    color: onHero.withValues(alpha: 0.85),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.info_outline_rounded,
                                size: 15,
                                color: onHero.withValues(alpha: 0.85),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 54,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < values.length; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      height: max == 0
                                          ? 3
                                          : 3 + 31 * values[i] / max,
                                      decoration: BoxDecoration(
                                        color: onHero.withValues(
                                          alpha: i == values.length - 1
                                              ? 0.95
                                              : 0.45,
                                        ),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(4),
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      Fmt.monthShort(months.keys.elementAt(i)),
                                      style: TextStyle(
                                        color: onHero.withValues(alpha: 0.8),
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- attention

class _Attention extends ConsumerWidget {
  const _Attention({required this.views, required this.today});

  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final items = views.where((v) => v.status.needsAttention).toList()
      ..sort((a, b) {
        int rank(ConnectionView v) => switch (v.status) {
          ConnectionStatus.overdue => 0,
          ConnectionStatus.expired => 1,
          _ => 2,
        };
        final r = rank(a) - rank(b);
        if (r != 0) return r;
        final da = a.nextDeadline?.date ?? today;
        final db = b.nextDeadline?.date ?? today;
        return da.compareTo(db);
      });

    if (items.isEmpty) {
      return _Section(
        child: Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.success(scheme).withValues(alpha: 0.15),
              child: Icon(Icons.check_rounded, color: AppTheme.success(scheme)),
            ),
            title: const Text('Everything is up to date'),
            subtitle: Text(
              '${views.length} connection${views.length == 1 ? '' : 's'} · nothing due this week',
            ),
          ),
        ),
      );
    }

    final shown = items.take(3).toList();
    return _Section(
      title: 'Needs attention',
      action: items.length > shown.length ? 'All ${items.length}' : null,
      onAction: () => _openConnections(
        context,
        ref,
        const ConnectionFilter(status: StatusTab.attention),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < shown.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 68),
              _AttentionRow(shown[i], today: today),
            ],
          ],
        ),
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow(this.v, {required this.today});

  final ConnectionView v;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (color, _) = StatusChip.styleOf(v.status, theme.colorScheme);
    final d = v.nextDeadline;
    final reason = switch (v.status) {
      ConnectionStatus.expired =>
        d == null
            ? 'Recharge expired'
            : 'Expired ${Fmt.relative(d.date, today).toLowerCase()}',
      ConnectionStatus.overdue => 'Bill overdue',
      ConnectionStatus.dueSoon =>
        d == null
            ? 'Bill due soon'
            : 'Bill due ${Fmt.relative(d.date, today).toLowerCase()}',
      _ =>
        d == null
            ? 'Expiring soon'
            : 'Expires ${Fmt.relative(d.date, today).toLowerCase()}',
    };
    final actionLabel = v.isPrepaid ? 'Recharge' : 'Pay';
    final route = v.isPrepaid
        ? '/connection/${v.id}/recharge/new'
        : '/connection/${v.id}/payment/new';
    return InkWell(
      onTap: () => context.push('/connection/${v.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            ProviderLogo(provider: v.provider, kind: v.kind, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    v.title,
                    style: theme.textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '$reason · ${v.ownerName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () => context.push(route),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- at a glance

class _AtAGlance extends ConsumerWidget {
  const _AtAGlance({required this.views, required this.today});

  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    int count(bool Function(ConnectionView) f) => views.where(f).length;
    final dueSoon = upcomingItems(
      views,
      today: today,
      withinDays: 30,
      includeOverdue: false,
    ).where((u) => u.kind == DeadlineKind.billDue).length;
    final tiles = [
      _Glance(
        'Active',
        count((v) => v.status.isWorking),
        Icons.check_circle_outline_rounded,
        AppTheme.success(scheme),
        const ConnectionFilter(status: StatusTab.active),
      ),
      _Glance(
        'Expiring soon',
        count((v) => v.status == ConnectionStatus.expiringSoon),
        Icons.schedule_rounded,
        AppTheme.warning(scheme),
        const ConnectionFilter(
          category: CategoryTab.sims,
          status: StatusTab.expiring,
        ),
      ),
      _Glance(
        'Bills in 30 days',
        dueSoon,
        Icons.receipt_long_outlined,
        scheme.primary,
        const ConnectionFilter(category: CategoryTab.broadband),
      ),
      _Glance(
        'Expired or overdue',
        count(
          (v) =>
              v.status == ConnectionStatus.expired ||
              v.status == ConnectionStatus.overdue,
        ),
        Icons.error_outline_rounded,
        scheme.error,
        const ConnectionFilter(status: StatusTab.attention),
      ),
    ];
    return _Section(
      title: 'At a glance',
      action: '${views.length} total',
      onAction: () => _openConnections(context, ref, const ConnectionFilter()),
      child: LayoutBuilder(
        builder: (context, c) {
          // Four across when there is room, otherwise a 2 × 2 grid.
          final columns = c.maxWidth >= 520 ? 4 : 2;
          final w = (c.maxWidth - (columns - 1) * 10) / columns;
          // Every tile is the same size whatever its label: tall enough for
          // the number plus a two-line label at the current text size.
          final h = MediaQuery.textScalerOf(context).scale(62) + 30;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final t in tiles)
                SizedBox(
                  width: w,
                  height: h,
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => _openConnections(context, ref, t.filter),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: t.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(t.icon, color: t.color, size: 21),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${t.value}',
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  Text(
                                    t.label,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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

class _Glance {
  const _Glance(this.label, this.value, this.icon, this.color, this.filter);
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final ConnectionFilter filter;
}

// ---------------------------------------------------------------- coming up

class _ComingUp extends ConsumerWidget {
  const _ComingUp({required this.views, required this.today});

  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = upcomingItems(
      views,
      today: today,
      withinDays: 30,
      includeOverdue: false,
    );
    final custom =
        (ref.watch(customRemindersProvider).value ?? const <CustomReminder>[])
            .where(
              (c) =>
                  c.enabled &&
                  !c.date.isBefore(today) &&
                  !c.date.isAfter(today.addDays(30)),
            )
            .length;
    return _Section(
      title: 'Coming up',
      action: 'See all',
      onAction: () => context.push('/upcoming'),
      child: items.isEmpty
          ? Card(
              child: ListTile(
                leading: const Icon(Icons.event_available_outlined),
                title: const Text('Nothing in the next 30 days'),
                subtitle: custom > 0
                    ? Text('$custom custom reminder(s) scheduled')
                    : null,
              ),
            )
          : Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < items.length && i < 5; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 72),
                    UpcomingTile(items[i], today: today),
                  ],
                ],
              ),
            ),
    );
  }
}

/// Timeline row with a date badge (used on Home and the Upcoming screen).
class UpcomingTile extends StatelessWidget {
  const UpcomingTile(this.u, {super.key, required this.today});

  final UpcomingItem u;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final v = u.view!;
    final days = today.daysUntil(u.date);
    final urgent = days <= 3;
    final what = switch (u.kind!) {
      DeadlineKind.validityExpiry =>
        days < 0 ? 'Recharge expired' : 'Recharge expires',
      DeadlineKind.billDue => days < 0 ? 'Bill overdue' : 'Bill due',
      DeadlineKind.planRenewal => 'Plan renews',
    };
    return InkWell(
      onTap: () => context.push('/connection/${v.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
        child: Row(
          children: [
            Container(
              width: 46,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: (urgent ? AppTheme.warning(scheme) : scheme.primary)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '${u.date.day}',
                    style: theme.textTheme.titleMedium?.copyWith(height: 1.1),
                  ),
                  Text(
                    Fmt.monthShort(u.date).toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    v.title,
                    style: theme.textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '$what · ${Fmt.relative(u.date, today).toLowerCase()}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: urgent
                          ? AppTheme.warning(scheme)
                          : scheme.onSurfaceVariant,
                      fontWeight: urgent ? FontWeight.w600 : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (u.amount != null)
              Text(
                '${u.isEstimate ? '≈ ' : ''}${Fmt.money(u.amount!, u.currency!)}',
                style: theme.textTheme.labelLarge,
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- household

class _Household extends ConsumerWidget {
  const _Household({required this.views});

  final List<ConnectionView> views;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owners = ref.watch(ownersProvider).value ?? const <Owner>[];
    if (owners.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _Section(
      title: 'Household',
      action: 'People',
      onAction: () => context.go('/people'),
      child: SizedBox(
        height: 118,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: owners.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final o = owners[i];
            final owned = views
                .where((v) => v.connection.ownerId == o.id)
                .toList();
            final attention = owned
                .where((v) => v.status.needsAttention)
                .length;
            final est = estimatedMonthly(owned);
            return SizedBox(
              width: 112,
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => context.push('/owner/${o.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Badge(
                          isLabelVisible: attention > 0,
                          label: Text('$attention'),
                          backgroundColor: AppTheme.warning(theme.colorScheme),
                          child: OwnerPhoto(o, size: 44),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          o.name.split(' ').first,
                          style: theme.textTheme.labelLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          est.isEmpty
                              ? '${owned.length} conn.'
                              : '≈ ${Fmt.totals(est)}/mo',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- spending mix

class _SpendingMix extends ConsumerWidget {
  const _SpendingMix({required this.views, required this.today});

  final List<ConnectionView> views;
  final LocalDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(
      settingsProvider.select((s) => s.defaultCurrency),
    );
    final ledger = ExpenseLedger.fromViews(views);
    final range = DateRange.lastMonths(today, 3);
    final groups = ledger.groupBy(ExpenseGroup.connectionKind, range);
    final entries = [
      for (final k in ConnectionKind.values)
        if ((groups[k.name]?.of(currency) ?? 0) > 0)
          (k, groups[k.name]!.of(currency)),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    final total = entries.fold<int>(0, (s, e) => s + e.$2);
    final colors = AppTheme.series(theme.brightness);
    return _Section(
      title: 'Where it goes · 3 months',
      action: 'Details',
      onAction: () => context.push('/analytics'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Fmt.money(total, currency),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 12,
                  child: Row(
                    children: [
                      for (var i = 0; i < entries.length; i++) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: entries[i].$2,
                          child: ColoredBox(color: colors[i % colors.length]),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < entries.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors[i % colors.length],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entries[i].$1.label,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        '${(entries[i].$2 * 100 / total).round()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        Fmt.money(entries[i].$2, currency),
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- favourites

class _Favourites extends StatelessWidget {
  const _Favourites({required this.views});

  final List<ConnectionView> views;

  @override
  Widget build(BuildContext context) {
    final favs = views.where((v) => v.connection.isFavourite).toList();
    if (favs.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _Section(
      title: 'Favourites',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in favs)
            ActionChip(
              avatar: ProviderLogo(
                provider: v.provider,
                kind: v.kind,
                size: 22,
              ),
              label: Text(
                '${v.title} · ${v.identifier}',
                overflow: TextOverflow.ellipsis,
              ),
              labelStyle: theme.textTheme.labelLarge,
              onPressed: () => context.push('/connection/${v.id}'),
            ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- activity

class _RecentActivity extends ConsumerWidget {
  const _RecentActivity();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events =
        (ref.watch(recentActivityProvider).value ?? const <TimelineEvent>[])
            .take(3)
            .toList();
    if (events.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: 'Recent activity',
      action: 'See all',
      onAction: () => context.push('/activity'),
      child: Card(
        child: Column(
          children: [
            const SizedBox(height: 4),
            for (var i = 0; i < events.length; i++)
              TimelineTile(
                events[i],
                showConnection: true,
                isLast: i == events.length - 1,
                onTap: events[i].connectionId == null
                    ? null
                    : () =>
                          context.push('/connection/${events[i].connectionId}'),
              ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ welcome

class _Welcome extends StatelessWidget {
  const _Welcome({required this.people, required this.devices});

  final int people;
  final int devices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget step(
      int n,
      IconData icon,
      String title,
      String text,
      String tab, {
      bool done = false,
    }) => Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
        leading: CircleAvatar(
          backgroundColor: done
              ? theme.colorScheme.primary
              : theme.colorScheme.primaryContainer,
          child: done
              ? Icon(
                  Icons.check_rounded,
                  color: theme.colorScheme.onPrimary,
                  semanticLabel: 'Done',
                )
              : Text(
                  '$n',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        title: Text(title),
        subtitle: Text(text),
        trailing: Icon(icon, color: theme.colorScheme.primary),
        onTap: () => GoRouter.of(context).go(tab),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EmptyState(
                icon: Icons.sim_card_outlined,
                title: 'Welcome to SIMKeeper',
                message:
                    'Your household telecom at a glance — who owns each SIM and broadband line, '
                    'which phone it is in, when it expires and what it costs. Everything stays on this phone.',
              ),
              step(
                1,
                Icons.people_outline,
                people > 1 ? 'People added' : 'Add family and friends',
                people == 0
                    ? 'You, family and friends'
                    : people == 1
                    ? "You're added. Add others any time"
                    : '$people people, including you',
                '/people',
                done: people > 0,
              ),
              const SizedBox(height: 8),
              step(
                2,
                Icons.devices_other_outlined,
                devices > 0 ? 'Devices added' : 'Add your devices',
                devices > 0
                    ? '$devices device${devices == 1 ? '' : 's'}'
                    : 'Phones, tablets and routers',
                '/devices',
                done: devices > 0,
              ),
              const SizedBox(height: 8),
              step(
                3,
                Icons.sim_card_outlined,
                'Add connections',
                'SIMs, broadband and more',
                '/connections',
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => GoRouter.of(context).push('/backup'),
                icon: const Icon(Icons.settings_backup_restore),
                label: const Text('Restore from a backup instead'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
