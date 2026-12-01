import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/utilities/phone_utils.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../activity/presentation/timeline_list.dart';
import '../../analytics/domain/expense_ledger.dart';
import '../../attachments/presentation/attachments_section.dart';
import '../../countries/data/country_catalogue.dart';
import '../../devices/domain/slot_availability.dart';
import '../../payments/domain/billing_schedule.dart';
import '../../recharge/domain/expiry_calculator.dart';
import '../domain/connection_view.dart';
import '../data/connection_repository.dart';

class ConnectionDetailScreen extends ConsumerWidget {
  const ConnectionDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allConnectionViewsProvider);
    final v = ref.watch(connectionViewProvider(id));
    if (all.isLoading && v == null) {
      return const Scaffold(body: LoadingView());
    }
    if (v == null) {
      return Scaffold(
        appBar: GAppBar(),
        body: const EmptyState(
          icon: Icons.link_off,
          title: 'Connection not found',
          message: 'It may have been deleted.',
        ),
      );
    }
    final today = ref.watch(todayProvider);
    return Scaffold(
      appBar: GAppBar(
        title: Text(v.title),
        actions: [
          HeaderIconButton(
            icon: v.connection.isFavourite
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            tooltip: v.connection.isFavourite
                ? 'Remove from favourites'
                : 'Add to favourites',
            onPressed: () => ref
                .read(connectionRepositoryProvider)
                .setFavourite(id, !v.connection.isFavourite),
          ),
          HeaderIconButton(
            icon: Icons.edit_outlined,
            tooltip: 'Edit',
            onPressed: () => context.push('/connection/$id/edit'),
          ),
          _MoreMenu(v),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          if (v.isArchived)
            MaterialBanner(
              content: const Text(
                'This connection is archived. Its history and records are kept.',
              ),
              leading: const Icon(Icons.archive_outlined),
              actions: [
                TextButton(
                  onPressed: () =>
                      ref.read(connectionRepositoryProvider).unarchive(id),
                  child: const Text('Restore'),
                ),
              ],
            ),
          _Header(v),
          _QuickActions(v),
          if (v.isPrepaid) _ValidityCard(v, today) else _BillingCard(v, today),
          _DetailsCard(v),
          if (v.isPrepaid) _RechargesCard(v) else _BillsCard(v, today),
          _PaymentsCard(v),
          _ExpenseCard(v, today),
          _RemindersCard(v),
          AttachmentsSection(connectionId: id),
          _TimelineCard(id),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ header

class _Header extends ConsumerWidget {
  const _Header(this.v);
  final ConnectionView v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          ProviderLogo(provider: v.provider, kind: v.kind, size: 64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  v.identifier,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${v.providerName} · ${v.kind.label}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusChip(v.status, kind: v.kind),
                    if (v.serviceStatus != ServiceStatus.active &&
                        v.isPrepaid &&
                        v.coverage.status != ValidityStatus.none)
                      TagPill(
                        'Recharge: ${v.coverage.status.label}',
                        icon: Icons.bolt,
                      ),
                    if (v.sim != null && !v.sim!.isVerified)
                      const TagPill(
                        'Unverified number',
                        icon: Icons.help_outline,
                      ),
                    if (v.connection.isImportant) const ImportantPill(),
                    if (v.connection.excludeFromExpenses)
                      const TagPill(
                        'Excluded from totals',
                        icon: Icons.money_off,
                      ),
                    TagPill(v.connection.category.label),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions(this.v);
  final ConnectionView v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sim = v.sim;
    final actions = <Widget>[
      if (sim != null) ...[
        _Action(
          Icons.call,
          'Call',
          () => launchUrl(PhoneUtils.dialUri(sim.phoneNumber)),
        ),
        _Action(Icons.copy, 'Copy', () async {
          final choice = await showAppSheet<String>(
            context,
            ref,
            builder: (ctx) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SectionHeader('Copy number'),
                ListTile(
                  leading: const Icon(Icons.public),
                  title: Text(PhoneUtils.formatInternational(sim.phoneNumber)),
                  subtitle: const Text('International'),
                  onTap: () => Navigator.pop(
                    ctx,
                    PhoneUtils.formatInternational(sim.phoneNumber),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: Text(PhoneUtils.formatNational(sim.phoneNumber)),
                  subtitle: const Text('National format'),
                  onTap: () => Navigator.pop(
                    ctx,
                    PhoneUtils.formatNational(sim.phoneNumber),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: Text(sim.phoneNumber),
                  subtitle: const Text('E.164 (no spaces)'),
                  onTap: () => Navigator.pop(ctx, sim.phoneNumber),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
          if (choice != null) {
            await Clipboard.setData(ClipboardData(text: choice));
            if (context.mounted) showSnack(context, 'Copied $choice');
          }
        }),
      ],
      if (v.isPrepaid)
        _Action(
          Icons.bolt,
          'Recharge',
          () => context.push('/connection/${v.id}/recharge/new'),
        )
      else ...[
        _Action(
          Icons.receipt_long,
          'Add bill',
          () => context.push('/connection/${v.id}/bill/new'),
        ),
        _Action(
          Icons.payments_outlined,
          'Pay',
          () => context.push('/connection/${v.id}/payment/new'),
        ),
      ],
      _Action(Icons.swap_horiz, 'Owner', () => _transfer(context, ref, v)),
      _Action(Icons.smartphone, 'Device', () => _assign(context, ref, v)),
    ];
    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: actions,
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: scheme.onSecondaryContainer),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _transfer(
  BuildContext context,
  WidgetRef ref,
  ConnectionView v,
) async {
  final p = await pickOwner(context, ref, title: 'Transfer ownership to');
  if (p == null) return;
  await ref.read(connectionRepositoryProvider).transferOwner(v.id, p.value?.id);
  if (context.mounted) {
    showSnack(context, 'Owner updated — history kept in the timeline');
  }
}

Future<void> _assign(
  BuildContext context,
  WidgetRef ref,
  ConnectionView v,
) async {
  final sim = v.sim;
  final p = await pickDevice(
    context,
    ref,
    routersOnly: v.kind.hasLineDetails,
    simForm: sim?.simForm,
    exceptConnectionId: v.id,
  );
  if (p == null || !context.mounted) return;
  final device = p.value;
  SimSlot? slot;
  if (sim != null) {
    if (device == null) {
      slot = sim.simForm == SimForm.esim ? SimSlot.esim : SimSlot.unassigned;
    } else {
      slot = await pickSlot(
        context,
        ref,
        device: device,
        form: sim.simForm,
        exceptConnectionId: v.id,
        current: v.connection.deviceId == device.id ? sim.simSlot : null,
      );
      if (slot == null) return;
    }
  }
  try {
    await ref
        .read(connectionRepositoryProvider)
        .assignDevice(v.id, device?.id, slot: slot);
    if (context.mounted) {
      showSnack(
        context,
        device == null
            ? 'Removed from its device'
            : 'Moved to ${device.name}'
                  '${slot == null || sim == null ? '' : ' · ${simSlotLabel(slot, sim.simForm)}'}',
      );
    }
  } on SimSlotException catch (e) {
    if (context.mounted) showSnack(context, e.message, error: true);
  }
}

// ------------------------------------------------------------ status cards

class _ValidityCard extends StatelessWidget {
  const _ValidityCard(this.v, this.today);
  final ConnectionView v;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = v.coverage;
    final latest = v.latestRecharge;
    String headline;
    String? sub;
    double? progress;
    switch (c.status) {
      case ValidityStatus.none:
        headline = 'No recharge recorded';
        sub = 'Record a recharge to track validity and get reminders.';
      case ValidityStatus.unlimited:
        headline = 'No expiry';
        sub = 'Current plan has unlimited / no-expiry validity.';
      case ValidityStatus.upcoming:
        headline = 'Starts ${Fmt.relative(c.nextStart!, today).toLowerCase()}';
        sub = 'A recharge is queued from ${Fmt.date(c.nextStart!)}.';
      default:
        headline = describeDaysLeft(c.daysLeft!);
        // The exact time, when the recharge that sets this date has one.
        final time =
            latest != null &&
                latest.expiryDate == c.expiry &&
                latest.expiryMinutes != null
            ? ', ${Fmt.minutes(latest.expiryMinutes!)}'
            : '';
        sub =
            'Valid till ${Fmt.date(c.expiry!)}$time'
            '${c.nextStart != null ? ' · next pack from ${Fmt.date(c.nextStart!)}' : ''}'
            '${latest?.autoRenew ?? false ? ' · renews automatically' : ''}';
        if (latest != null && latest.expiryDate != null) {
          final total = latest.rechargeDate.daysUntil(c.expiry!) + 1;
          final used = latest.rechargeDate.daysUntil(today) + 1;
          progress = total <= 0 ? 1 : (used / total).clamp(0, 1).toDouble();
        }
    }
    final (color, icon) = StatusChip.styleOf(v.derivedStatus, scheme);
    return SectionCard(
      title: 'Recharge validity',
      children: [
        ListTile(
          leading: Icon(icon, color: color, size: 32),
          title: Text(headline, style: theme.textTheme.titleLarge),
          subtitle: Text(sub),
        ),
        if (progress != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Semantics(
              label: '${(progress * 100).round()} percent of validity used',
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: color,
              ),
            ),
          ),
        if (latest != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Text(
              'Last recharge ${Fmt.money(latest.amount, latest.currency)} on ${Fmt.date(latest.rechargeDate)}'
              '${latest.planName != null ? ' · ${latest.planName}' : ''}'
              '${latest.planType != RechargePlanType.combo ? ' · ${latest.planType.label}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _BillingCard extends StatelessWidget {
  const _BillingCard(this.v, this.today);
  final ConnectionView v;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final b = v.billing;
    final theme = Theme.of(context);
    if (b == null) {
      return const SectionCard(
        title: 'Billing',
        children: [
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('No billing plan'),
            subtitle: Text(
              'Edit this connection to add a billing cycle and due date.',
            ),
          ),
        ],
      );
    }
    final schedule = BillingSchedule(
      cycle: b.cycle,
      cycleDays: b.cycleDays,
      nextDueDate: b.nextDueDate,
      billLeadDays: b.billLeadDays,
    );
    final outstanding = v.outstandingBills.fold<int>(
      0,
      (s, x) => s + x.state.outstanding,
    );
    final (color, icon) = StatusChip.styleOf(
      v.derivedStatus,
      theme.colorScheme,
    );
    return SectionCard(
      title: 'Billing',
      children: [
        ListTile(
          leading: Icon(icon, color: color, size: 32),
          title: Text(
            'Next due ${Fmt.relative(b.nextDueDate, today).toLowerCase()}',
            style: theme.textTheme.titleLarge,
          ),
          subtitle: Text(
            '${Fmt.date(b.nextDueDate)} · about ${Fmt.money(b.amount, b.currency)} '
            '(estimate) · bill around ${Fmt.date(schedule.nextBillDate)}',
          ),
        ),
        if (outstanding > 0)
          ListTile(
            leading: Icon(
              Icons.warning_amber,
              color: AppTheme.warning(theme.colorScheme),
            ),
            title: Text('Outstanding: ${Fmt.money(outstanding, b.currency)}'),
            subtitle: Text('${v.outstandingBills.length} unpaid bill(s)'),
          ),
        InfoRow(
          'Cycle',
          b.cycle == BillingCycle.customDays
              ? 'Every ${b.cycleDays} days'
              : b.cycle.label,
          icon: Icons.autorenew,
        ),
        if (b.renewalDate != null)
          InfoRow(
            'Plan renewal',
            Fmt.date(b.renewalDate!),
            icon: Icons.event_repeat,
          ),
        if (b.autoPay)
          const InfoRow(
            'Payment',
            'Auto-pay is set up',
            icon: Icons.credit_score,
          ),
      ],
    );
  }
}

class _DetailsCard extends ConsumerWidget {
  const _DetailsCard(this.v);
  final ConnectionView v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = v.connection;
    final country = CountryCatalogue.byIso(c.countryIso);
    final sim = v.sim;
    final line = v.line;
    return SectionCard(
      title: 'Details',
      children: [
        ListTile(
          leading: OwnerAvatar(owner: v.owner, size: 36),
          title: Text(v.ownerName),
          subtitle: Text(
            v.owner == null
                ? 'Owner'
                : v.owner!.relationship == Relationship.self
                ? 'Owner · You'
                : 'Owner · ${v.owner!.customRelationship ?? v.owner!.relationship.label}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: v.owner == null
              ? () => _transfer(context, ref, v)
              : () => context.push('/owner/${v.owner!.id}'),
        ),
        ListTile(
          leading: v.payer == null && v.owner == null
              ? const Icon(Icons.account_balance_wallet_outlined)
              : OwnerAvatar(owner: v.payer ?? v.owner, size: 36),
          title: Text(v.payer?.name ?? '${v.ownerName} (owner)'),
          subtitle: const Text('Paid by'),
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () async {
            final p = await pickOwner(
              context,
              ref,
              title: 'Who pays?',
              noneLabel: 'The owner pays',
            );
            if (p != null) {
              await ref
                  .read(connectionRepositoryProvider)
                  .setPayer(v.id, p.value?.id);
            }
          },
        ),
        ListTile(
          leading: v.device == null
              ? const Icon(Icons.smartphone)
              : DeviceIcon.of(v.device!, size: 36),
          title: Text(v.deviceName),
          subtitle: Text(
            sim == null
                ? 'Device'
                : 'Device · ${simSlotLabel(sim.simSlot, sim.simForm)}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: v.device == null
              ? () => _assign(context, ref, v)
              : () => context.push('/device/${v.device!.id}'),
        ),
        InfoRow(
          'Country',
          country == null ? c.countryIso : '${country.flag} ${country.name}',
          icon: Icons.public,
        ),
        if (sim != null) ...[
          InfoRow(
            'SIM type',
            '${sim.simForm.label} · ${sim.usage.label}',
            icon: Icons.sim_card_outlined,
          ),
          InfoRow(
            'National format',
            PhoneUtils.formatNational(sim.phoneNumber),
            icon: Icons.dialpad,
          ),
          if (sim.registrationDate != null)
            InfoRow(
              'Registered',
              Fmt.date(sim.registrationDate!),
              icon: Icons.how_to_reg_outlined,
            ),
          if (sim.iccidSuffix != null)
            InfoRow(
              'ICCID ends with',
              sim.iccidSuffix!,
              icon: Icons.pin_outlined,
            ),
        ],
        if (line != null) ...[
          InfoRow('Technology', line.technology.label, icon: Icons.cable),
          if (line.accountNumber != null)
            InfoRow('Account', line.accountNumber!, icon: Icons.badge_outlined),
          if (line.registeredMobile != null)
            InfoRow(
              'Registered mobile',
              line.registeredMobile!,
              icon: Icons.phone_android,
            ),
          if (line.planName != null)
            InfoRow(
              'Plan',
              line.planName!,
              icon: Icons.workspace_premium_outlined,
            ),
          if (line.downloadSpeed != null || line.uploadSpeed != null)
            InfoRow(
              'Speed',
              '↓ ${line.downloadSpeed ?? '—'}   ↑ ${line.uploadSpeed ?? '—'}',
              icon: Icons.speed,
            ),
          InfoRow(
            'Data',
            line.unlimitedData ? 'Unlimited' : (line.dataAllowance ?? '—'),
            icon: Icons.data_usage,
          ),
          if (line.serviceAddress != null)
            InfoRow('Address', line.serviceAddress!, icon: Icons.home_outlined),
          if (line.routerDetails != null)
            InfoRow('Router', line.routerDetails!, icon: Icons.router_outlined),
          if (line.installationDate != null)
            InfoRow(
              'Installed',
              Fmt.date(line.installationDate!),
              icon: Icons.construction,
            ),
        ],
        if (c.description != null)
          InfoRow('Description', c.description!, icon: Icons.short_text),
        if (c.notes != null) InfoRow('Notes', c.notes!, icon: Icons.notes),
        if (c.portabilityNotes != null)
          InfoRow(
            'Number portability',
            c.portabilityNotes!,
            icon: Icons.compare_arrows,
          ),
      ],
    );
  }
}

// ----------------------------------------------------------- money cards

class _RechargesCard extends ConsumerWidget {
  const _RechargesCard(this.v);
  final ConnectionView v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final rules = ValidityRules(
      expiringSoonDays: ref.watch(settingsProvider).expiringSoonDays,
    );
    return SectionCard(
      title: 'Recharges (${v.recharges.length})',
      trailing: IconButton(
        tooltip: 'Record recharge',
        icon: const Icon(Icons.add),
        onPressed: () => context.push('/connection/${v.id}/recharge/new'),
      ),
      children: v.recharges.isEmpty
          ? [const ListTile(title: Text('No recharges yet'))]
          : [
              for (final r in v.recharges.take(20))
                ListTile(
                  title: Text(
                    '${Fmt.money(r.amount, r.currency)}${r.planName != null ? ' · ${r.planName}' : ''}',
                  ),
                  subtitle: Text(
                    [
                      Fmt.date(r.rechargeDate),
                      if (r.expiryDate != null)
                        'till ${Fmt.date(r.expiryDate!)}'
                            '${r.expiryMinutes == null ? '' : ', ${Fmt.minutes(r.expiryMinutes!)}'}'
                      else
                        r.validityKind.label,
                      if (r.planType != RechargePlanType.combo)
                        r.planType.label,
                      if (r.source == RecordSource.sms) 'from SMS',
                      if (r.source == RecordSource.autoRenew) 'auto-renewed',
                      if (r.expiryOverridden) 'expiry set manually',
                    ].join(' · '),
                  ),
                  trailing: StatusChip(
                    prepaidStatusOf(
                      rules.statusOf(
                        ValidityWindow(
                          start: r.rechargeDate,
                          end: r.validityKind.hasExpiry ? r.expiryDate : null,
                        ),
                        today,
                      ),
                    ),
                    dense: true,
                  ),
                  onTap: () => context.push('/recharge/${r.id}/edit'),
                ),
              if (v.recharges.length > 20)
                ListTile(
                  title: Text('${v.recharges.length - 20} older recharges'),
                  subtitle: const Text('See them all in Expenses'),
                  onTap: () => context.push('/analytics?connection=${v.id}'),
                ),
            ],
    );
  }

  static ConnectionStatus prepaidStatusOf(ValidityStatus s) =>
      s == ValidityStatus.upcoming
      ? ConnectionStatus.pendingActivation
      : prepaidStatus(s);
}

class _BillsCard extends StatelessWidget {
  const _BillsCard(this.v, this.today);
  final ConnectionView v;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SectionCard(
      title: 'Bills (${v.bills.length})',
      trailing: IconButton(
        tooltip: 'Record bill',
        icon: const Icon(Icons.add),
        onPressed: () => context.push('/connection/${v.id}/bill/new'),
      ),
      children: v.bills.isEmpty
          ? [
              const ListTile(
                title: Text('No bills recorded'),
                subtitle: Text('Record each bill to track payments.'),
              ),
            ]
          : [
              for (final b in v.bills.take(24))
                ListTile(
                  title: Text(
                    '${Fmt.money(b.bill.amount, b.bill.currency)} · due ${Fmt.date(b.bill.dueDate)}',
                  ),
                  subtitle: Text(
                    [
                      if (b.bill.periodStart != null &&
                          b.bill.periodEnd != null)
                        '${Fmt.dateShort(b.bill.periodStart!)} – ${Fmt.dateShort(b.bill.periodEnd!)}',
                      if (b.status == BillStatus.partiallyPaid ||
                          (b.status == BillStatus.overdue && b.state.paid > 0))
                        'Paid ${Fmt.money(b.state.paid, b.bill.currency)}, '
                            'owes ${Fmt.money(b.state.outstanding, b.bill.currency)}',
                    ].join(' · '),
                  ),
                  trailing: _BillStatusText(b.status),
                  onTap: () => context.push('/bill/${b.bill.id}/edit'),
                ),
              if (v.outstandingBills.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('Pay outstanding bill'),
                    style: FilledButton.styleFrom(
                      foregroundColor: scheme.onSecondaryContainer,
                    ),
                    onPressed: () => context.push(
                      '/connection/${v.id}/payment/new?bill=${v.outstandingBills.last.bill.id}',
                    ),
                  ),
                ),
            ],
    );
  }
}

class _BillStatusText extends StatelessWidget {
  const _BillStatusText(this.status);
  final BillStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, icon) = switch (status) {
      BillStatus.paid => (AppTheme.success(scheme), Icons.check_circle),
      BillStatus.partiallyPaid => (AppTheme.warning(scheme), Icons.timelapse),
      BillStatus.pending => (scheme.onSurfaceVariant, Icons.schedule),
      BillStatus.overdue => (scheme.error, Icons.error),
      BillStatus.waived => (scheme.outline, Icons.do_not_disturb_on_outlined),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          status.label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}

class _PaymentsCard extends StatelessWidget {
  const _PaymentsCard(this.v);
  final ConnectionView v;

  @override
  Widget build(BuildContext context) {
    if (v.isPrepaid && v.payments.isEmpty) return const SizedBox.shrink();
    return SectionCard(
      title: 'Payments (${v.payments.length})',
      trailing: IconButton(
        tooltip: 'Record payment or refund',
        icon: const Icon(Icons.add),
        onPressed: () => context.push('/connection/${v.id}/payment/new'),
      ),
      children: v.payments.isEmpty
          ? [const ListTile(title: Text('No payments recorded'))]
          : [
              for (final p in v.payments.take(24))
                ListTile(
                  leading: Icon(
                    p.kind == PaymentKind.refund
                        ? Icons.undo
                        : Icons.north_east,
                    color: p.kind == PaymentKind.refund
                        ? AppTheme.success(Theme.of(context).colorScheme)
                        : null,
                  ),
                  title: Text(
                    '${p.kind == PaymentKind.refund ? '−' : ''}${Fmt.money(p.amount, p.currency)}',
                  ),
                  subtitle: Text(
                    [
                      Fmt.date(p.paymentDate),
                      if (p.billId != null)
                        'against a bill'
                      else
                        'not linked to a bill',
                      ?p.method,
                      if (p.reference != null) 'Ref ${p.reference}',
                    ].join(' · '),
                  ),
                  onTap: () => context.push('/payment/${p.id}/edit'),
                ),
            ],
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard(this.v, this.today);
  final ConnectionView v;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final ledger = ExpenseLedger.fromViews([v], includeExcluded: true);
    final year = DateRange.thisYear(today);
    return SectionCard(
      title: 'Spending',
      children: [
        InfoRow(
          'This year (recorded)',
          Fmt.totals(ledger.total(year)),
          icon: Icons.calendar_month,
        ),
        InfoRow(
          'All time (recorded)',
          Fmt.totals(ledger.total(DateRange.allTime)),
          icon: Icons.history,
        ),
        if (v.estimatedMonthly != null)
          InfoRow(
            'Estimated per month',
            '≈ ${Fmt.money(v.estimatedMonthly!, v.estimateCurrency!)}'
                '${v.estimateBasis == null ? '' : '\nfrom ${v.estimateBasis}'}',
            icon: Icons.trending_flat,
          ),
      ],
    );
  }
}

class _RemindersCard extends ConsumerWidget {
  const _RemindersCard(this.v);
  final ConnectionView v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules =
        ref.watch(remindersForConnectionProvider(v.id)).value ??
        const <Reminder>[];
    final enabled = rules.where((r) => r.enabled).toList()
      ..sort((a, b) => b.daysBefore.compareTo(a.daysBefore));
    final summary = !v.connection.remindersEnabled
        ? 'Off'
        : enabled.isEmpty
        ? 'No reminder days set'
        : '${enabled.map((r) => r.daysBefore == 0 ? 'on the day' : '${r.daysBefore}d').join(', ')} · '
              '${Fmt.minutes(enabled.first.notificationTime)}';
    return SectionCard(
      title: 'Reminders',
      children: [
        ListTile(
          leading: Icon(
            v.connection.remindersEnabled
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
          ),
          title: Text(summary),
          subtitle: Text(
            v.isPrepaid
                ? 'Before the recharge expires'
                : 'Before each bill is due and the plan renews',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/connection/${v.id}/reminders'),
        ),
      ],
    );
  }
}

class _TimelineCard extends ConsumerWidget {
  const _TimelineCard(this.id);
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events =
        ref.watch(timelineForConnectionProvider(id)).value ??
        const <TimelineEvent>[];
    final shown = events.take(8).toList();
    return SectionCard(
      title: 'Timeline',
      trailing: events.length > shown.length
          ? TextButton(
              onPressed: () => showAppSheet<void>(
                context,
                ref,
                tall: true,
                builder: (ctx) => ListView(
                  children: [
                    const SectionHeader('Full timeline'),
                    for (var i = 0; i < events.length; i++)
                      TimelineTile(events[i], isLast: i == events.length - 1),
                  ],
                ),
              ),
              child: Text('All ${events.length}'),
            )
          : null,
      children: [
        for (var i = 0; i < shown.length; i++)
          TimelineTile(shown[i], isLast: i == shown.length - 1),
        const SizedBox(height: 8),
      ],
    );
  }
}

// --------------------------------------------------------------- overflow

class _MoreMenu extends ConsumerWidget {
  const _MoreMenu(this.v);
  final ConnectionView v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(connectionRepositoryProvider);
    return HeaderMenu(
      actions: [
        MenuAction(
          'Set service status',
          Icons.power_settings_new_rounded,
          () async {
            final s = await pickOption<ServiceStatus>(
              context,
              ref,
              title: 'Service status',
              options: ServiceStatus.values,
              label: (s) => s.labelFor(v.kind),
              selected: v.serviceStatus,
            );
            if (s != null) await repo.setServiceStatus(v.id, s);
          },
        ),
        MenuAction('Port provider', Icons.compare_arrows_rounded, () async {
          if (context.mounted) await _recordPort(context, ref, v);
        }),
        MenuAction('Add custom reminder', Icons.alarm_add_outlined, () {
          context.push('/reminders/custom/new?connection=${v.id}');
        }),
        if (!v.isArchived)
          MenuAction('Archive', Icons.archive_outlined, () async {
            if (await confirm(
              context,
              ref,
              title: 'Archive this connection?',
              message:
                  'It will be hidden from lists and reminders. All records and history are kept, '
                  'and you can restore it from Settings → Archived.',
              confirmLabel: 'Archive',
            )) {
              await repo.archive(v.id);
              if (context.mounted) context.pop();
            }
          }),
        if (v.isArchived)
          MenuAction(
            'Restore from archive',
            Icons.unarchive_outlined,
            () => repo.unarchive(v.id),
          ),
        if (v.isArchived)
          MenuAction('Delete permanently', Icons.delete_forever_outlined, () async {
            if (await confirm(
              context,
              ref,
              title: 'Delete permanently?',
              message:
                  'This deletes the connection with ${v.recharges.length} recharge(s), '
                  '${v.bills.length} bill(s), ${v.payments.length} payment(s) and its documents. '
                  'This cannot be undone. Timeline entries are kept as text.',
              confirmLabel: 'Delete forever',
              destructive: true,
            )) {
              final files = await repo.deletePermanently(v.id);
              final storage = ref.read(fileStorageProvider);
              for (final f in files) {
                await storage.delete(f);
              }
              if (context.mounted) context.pop();
            }
          }, destructive: true),
      ],
    );
  }

  Future<void> _recordPort(
    BuildContext context,
    WidgetRef ref,
    ConnectionView v,
  ) async {
    final p = await pickProvider(
      context,
      ref,
      kind: v.kind,
      countryIso: v.connection.countryIso,
    );
    if (p == null || !context.mounted) return;
    final note = await promptText(
      context,
      title: 'Ported to ${p.value?.name ?? 'unknown provider'}',
      label: 'Note (optional)',
      hint: 'e.g. UPC code, reason',
    );
    if (note != null) {
      await ref
          .read(connectionRepositoryProvider)
          .recordPort(v.id, p.value?.id, note: note);
    }
  }
}
