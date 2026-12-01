import '../../../core/database/app_database.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/utilities/money.dart';
import '../../../core/utilities/phone_utils.dart';
import '../../../shared/models/enums.dart';
import '../../payments/domain/billing_schedule.dart';
import '../../recharge/domain/expiry_calculator.dart';
import '../../reminders/domain/reminder_planner.dart';

/// A bill with its derived state and the payments made against it.
class BillView {
  const BillView(this.bill, this.state, this.payments);

  final Bill bill;
  final BillState state;
  final List<Payment> payments;

  BillStatus get status => state.status;
}

/// Read model for one connection with everything the UI needs, including
/// derived statuses. Built by [ConnectionViewBuilder]; never stored.
class ConnectionView {
  ConnectionView({
    required this.connection,
    required this.recharges,
    required this.bills,
    required this.payments,
    required this.coverage,
    required this.derivedStatus,
    required this.status,
    required this.deadlines,
    this.sim,
    this.line,
    this.billing,
    this.provider,
    this.owner,
    this.payer,
    this.device,
    this.estimatedMonthly,
    this.estimateCurrency,
    this.estimateBasis,
  });

  final Connection connection;
  final SimDetail? sim;
  final LineDetail? line;
  final BillingPlan? billing;
  final TelecomProvider? provider;
  final Owner? owner;

  /// Explicit payer; null means "the owner pays".
  final Owner? payer;
  final Device? device;

  /// Newest first.
  final List<Recharge> recharges;

  /// Newest due date first.
  final List<BillView> bills;

  /// All payments and refunds (with or without a bill), newest first.
  final List<Payment> payments;
  final SimCoverage coverage;

  /// Recharge / billing state from dates only, ignoring service status.
  final ConnectionStatus derivedStatus;

  /// What lists show: service status if not active, else [derivedStatus].
  final ConnectionStatus status;

  /// Upcoming / current deadlines, soonest first.
  final List<Deadline> deadlines;

  /// Estimated recurring cost per month in minor units (not actual spend).
  final int? estimatedMonthly;
  final String? estimateCurrency;

  /// How [estimatedMonthly] was worked out, e.g. "₹848 for 1 month" or
  /// "₹299 every 28 days (13 times a year)".
  final String? estimateBasis;

  String get id => connection.id;
  ConnectionKind get kind => connection.kind;
  bool get isPrepaid => connection.serviceModel == ServiceModel.prepaid;
  bool get isArchived => connection.isArchived;
  ServiceStatus get serviceStatus => connection.serviceStatus;

  /// Label, else provider, else kind: "Dad's SIM", "Jio", "Broadband".
  String get title {
    final label = connection.label?.trim();
    if (label != null && label.isNotEmpty) return label;
    return provider?.name ?? kind.label;
  }

  String get providerName => provider?.name ?? 'Unknown provider';

  /// Formatted phone number or account number.
  String get identifier {
    if (sim != null) return PhoneUtils.formatInternational(sim!.phoneNumber);
    final account = line?.accountNumber;
    if (account != null && account.isNotEmpty) return 'A/c $account';
    return kind.label;
  }

  /// Safe for lock-screen notifications.
  String get maskedIdentifier {
    if (sim != null) return PhoneUtils.mask(sim!.phoneNumber);
    final account = line?.accountNumber;
    if (account != null && account.length > 4) {
      return 'A/c ••••${account.substring(account.length - 4)}';
    }
    return identifier;
  }

  String get ownerName => owner?.name ?? 'No owner';

  /// The person who pays: explicit payer, else the owner.
  Owner? get effectivePayer => payer ?? owner;

  String get deviceName => device?.name ?? 'Unassigned device';

  Deadline? get nextDeadline => deadlines.isEmpty ? null : deadlines.first;

  Recharge? get latestRecharge => recharges.isEmpty ? null : recharges.first;

  Iterable<BillView> get outstandingBills =>
      bills.where((b) => b.status.isOutstanding);

  /// Lower-case text used by search.
  late final String searchText = [
    title,
    providerName,
    owner?.name,
    payer?.name,
    device?.name,
    sim?.phoneNumber,
    sim == null ? null : PhoneUtils.nsn(sim!.phoneNumber),
    line?.accountNumber,
    line?.registeredMobile,
    line?.planName,
    line?.serviceAddress,
    connection.notes,
    connection.description,
    connection.countryIso,
  ].whereType<String>().join(' ').toLowerCase();
}

/// Raw rows needed to build views; grouped so callers pass one object.
class ConnectionRows {
  const ConnectionRows({
    required this.connections,
    this.sims = const [],
    this.lines = const [],
    this.billing = const [],
    this.providers = const [],
    this.owners = const [],
    this.devices = const [],
    this.recharges = const [],
    this.bills = const [],
    this.payments = const [],
  });

  final List<Connection> connections;
  final List<SimDetail> sims;
  final List<LineDetail> lines;
  final List<BillingPlan> billing;
  final List<TelecomProvider> providers;
  final List<Owner> owners;
  final List<Device> devices;
  final List<Recharge> recharges;
  final List<Bill> bills;
  final List<Payment> payments;
}

/// Builds [ConnectionView]s from raw rows. Pure: no database access.
class ConnectionViewBuilder {
  const ConnectionViewBuilder({
    this.rules = const ValidityRules(),
    this.dueSoonDays = 7,
  });

  final ValidityRules rules;
  final int dueSoonDays;

  List<ConnectionView> build(ConnectionRows rows, LocalDate today) {
    final simBy = {for (final s in rows.sims) s.connectionId: s};
    final lineBy = {for (final l in rows.lines) l.connectionId: l};
    final billingBy = {for (final b in rows.billing) b.connectionId: b};
    final provBy = {for (final p in rows.providers) p.id: p};
    final ownerBy = {for (final o in rows.owners) o.id: o};
    final devBy = {for (final d in rows.devices) d.id: d};
    final rechBy = _group(rows.recharges, (r) => r.connectionId);
    final billBy = _group(rows.bills, (b) => b.connectionId);
    final payBy = _group(rows.payments, (p) => p.connectionId);

    return [
      for (final c in rows.connections)
        buildOne(
          connection: c,
          sim: simBy[c.id],
          line: lineBy[c.id],
          billing: billingBy[c.id],
          provider: provBy[c.providerId],
          owner: ownerBy[c.ownerId],
          payer: ownerBy[c.payerId],
          device: devBy[c.deviceId],
          recharges: rechBy[c.id] ?? const [],
          bills: billBy[c.id] ?? const [],
          payments: payBy[c.id] ?? const [],
          today: today,
        ),
    ];
  }

  static Map<String, List<T>> _group<T>(List<T> items, String Function(T) key) {
    final map = <String, List<T>>{};
    for (final item in items) {
      (map[key(item)] ??= []).add(item);
    }
    return map;
  }

  ConnectionView buildOne({
    required Connection connection,
    required LocalDate today,
    List<Recharge> recharges = const [],
    List<Bill> bills = const [],
    List<Payment> payments = const [],
    SimDetail? sim,
    LineDetail? line,
    BillingPlan? billing,
    TelecomProvider? provider,
    Owner? owner,
    Owner? payer,
    Device? device,
  }) {
    final sortedRecharges = [...recharges]
      ..sort((a, b) {
        final c = b.rechargeDate.compareTo(a.rechargeDate);
        return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      });
    final sortedPayments = [...payments]
      ..sort((a, b) {
        final c = b.paymentDate.compareTo(a.paymentDate);
        return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      });
    final paymentsByBill = <String, List<Payment>>{};
    for (final p in sortedPayments) {
      if (p.billId != null) (paymentsByBill[p.billId!] ??= []).add(p);
    }
    final billViews = [
      for (final b in bills)
        BillView(
          b,
          billState(
            amount: b.amount,
            dueDate: b.dueDate,
            isWaived: b.isWaived,
            payments: [
              for (final p in paymentsByBill[b.id] ?? const <Payment>[])
                (p.kind, p.amount),
            ],
            today: today,
          ),
          paymentsByBill[b.id] ?? const [],
        ),
    ]..sort((a, b) => b.bill.dueDate.compareTo(a.bill.dueDate));

    final prepaid = connection.serviceModel == ServiceModel.prepaid;
    final deadlines = <Deadline>[];
    SimCoverage coverage = SimCoverage.empty;
    ConnectionStatus derived;
    int? estimate;
    String? currency;
    String? basis;

    if (prepaid) {
      coverage = rules.coverage(
        sortedRecharges.map(
          (r) => ValidityWindow(
            id: r.id,
            start: r.rechargeDate,
            end: r.validityKind.hasExpiry ? r.expiryDate : null,
            recordedAt: r.createdAt,
          ),
        ),
        today,
      );
      derived = prepaidStatus(coverage.status);
      if (coverage.expiry != null) {
        deadlines.add(Deadline(DeadlineKind.validityExpiry, coverage.expiry!));
      }
      final latest = sortedRecharges.isEmpty ? null : sortedRecharges.first;
      if (latest != null && latest.expiryDate != null) {
        final price = Money.formatMinor(latest.amount, latest.currency);
        final months = latest.validityValue ?? 0;
        if (latest.validityKind == ValidityKind.months && months > 0) {
          // Month-based plans: exactly the price per month.
          estimate = roundToMajor(latest.amount / months);
          basis = months == 1
              ? '$price for 1 month'
              : '$price for $months months';
        } else {
          final days = latest.rechargeDate.daysUntil(latest.expiryDate!) + 1;
          estimate = monthlyEquivalent(latest.amount, days.toDouble());
          final perYear = 365.2425 / days;
          basis =
              '$price every $days day${days == 1 ? '' : 's'}'
              '${days < 365 ? ' (about ${perYear.round()} times a year)' : ''}';
        }
        currency = latest.currency;
      }
    } else {
      final outstandingDues =
          billViews
              .where((b) => b.status.isOutstanding)
              .map((b) => b.bill.dueDate)
              .toList()
            ..sort();
      derived = billingStatus(
        nextDueDate: billing?.nextDueDate,
        oldestOutstandingDue: outstandingDues.isEmpty
            ? null
            : outstandingDues.first,
        today: today,
        dueSoonDays: dueSoonDays,
      );
      for (final d in {?billing?.nextDueDate, ...outstandingDues}) {
        deadlines.add(Deadline(DeadlineKind.billDue, d));
      }
      final renewal = billing?.renewalDate;
      if (renewal != null && renewal.isSameOrAfter(today)) {
        deadlines.add(Deadline(DeadlineKind.planRenewal, renewal));
      }
      if (billing != null) {
        final schedule = BillingSchedule(
          cycle: billing.cycle,
          cycleDays: billing.cycleDays,
          nextDueDate: billing.nextDueDate,
        );
        estimate = monthlyEquivalent(billing.amount, schedule.averageCycleDays);
        currency = billing.currency;
        final every = switch (billing.cycle) {
          BillingCycle.monthly => 'every month',
          BillingCycle.yearly => 'every year',
          BillingCycle.customDays => 'every ${billing.cycleDays ?? 30} days',
          final c => 'every ${c.months} months',
        };
        basis =
            '${Money.formatMinor(billing.amount, billing.currency)} bill $every';
      }
    }
    deadlines.sort((a, b) => a.date.compareTo(b.date));

    final status = resolveStatus(
      service: connection.serviceStatus,
      derived: derived,
    );
    // Deactivated or archived connections have no live deadlines or costs.
    final dormant =
        connection.isArchived ||
        connection.serviceStatus == ServiceStatus.deactivated;

    return ConnectionView(
      connection: connection,
      sim: sim,
      line: line,
      billing: billing,
      provider: provider,
      owner: owner,
      payer: payer,
      device: device,
      recharges: sortedRecharges,
      bills: billViews,
      payments: sortedPayments,
      coverage: coverage,
      derivedStatus: derived,
      status: status,
      deadlines: dormant ? const [] : deadlines,
      estimatedMonthly: dormant ? null : estimate,
      estimateCurrency: currency,
      estimateBasis: dormant ? null : basis,
    );
  }
}
