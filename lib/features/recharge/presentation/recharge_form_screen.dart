import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../attachments/presentation/attachments_section.dart';
import '../../connections/domain/connection_view.dart';
import '../../countries/data/country_catalogue.dart';
import '../../plans/domain/plan_pricing.dart';
import '../../plans/presentation/plan_screens.dart';
import '../domain/expiry_calculator.dart';

/// Values to pre-fill the form with (from an SMS import).
class RechargePrefill {
  const RechargePrefill({
    this.amountMinor,
    this.currency,
    this.date,
    this.validityDays,
    this.validityMonths,
    this.expiry,
    this.noExpiry = false,
    this.planName,
    this.data,
    this.calls,
    this.sms,
    this.transactionRef,
    this.fromSms = false,
    this.uncertain = const {},
  });

  final int? amountMinor;
  final String? currency;
  final LocalDate? date;
  final int? validityDays;
  final int? validityMonths;
  final LocalDate? expiry;
  final bool noExpiry;
  final String? planName;
  final String? data;
  final String? calls;
  final String? sms;
  final String? transactionRef;
  final bool fromSms;

  /// Field names to highlight for checking: amount, date, validity, expiry.
  final Set<String> uncertain;
}

class RechargeFormScreen extends ConsumerStatefulWidget {
  const RechargeFormScreen({
    super.key,
    this.connectionId,
    this.rechargeId,
    this.prefill,
    this.onSaved,
  });

  final String? connectionId;
  final String? rechargeId;
  final RechargePrefill? prefill;

  /// Called with the new recharge ID instead of popping (SMS import flow).
  final void Function(String rechargeId)? onSaved;

  @override
  ConsumerState<RechargeFormScreen> createState() => _RechargeFormScreenState();
}

class _RechargeFormScreenState extends ConsumerState<RechargeFormScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _validity = TextEditingController(text: '28');
  final _plan = TextEditingController();
  final _planDesc = TextEditingController();
  final _data = TextEditingController();
  final _calls = TextEditingController();
  final _sms = TextEditingController();
  final _txn = TextEditingController();
  final _notes = TextEditingController();
  late String _currency;
  LocalDate _date = LocalDate.today();
  ValidityKind _kind = ValidityKind.days;
  RechargePlanType _planType = RechargePlanType.combo;
  LocalDate? _manualExpiry;
  bool _override = false;
  LocalDate? _overrideDate;
  String? _payerId;
  String? _connectionId;
  bool _saving = false;
  bool _loaded = false;
  Recharge? _existing;
  Set<String> _uncertain = const {};

  /// Dates are entered by expiry date (the recharge date is worked out)
  /// instead of by recharge date.
  bool _byExpiry = false;
  LocalDate? _expiryInput;
  bool _autoRenew = false;
  bool _exactTime = false;
  int _expiryMinutes = 23 * 60 + 59;

  bool get _dated => _kind == ValidityKind.days || _kind == ValidityKind.months;

  bool get _isEdit => widget.rechargeId != null;

  @override
  void initState() {
    super.initState();
    _connectionId = widget.connectionId;
    final settings = ref.read(settingsProvider);
    _currency = settings.defaultCurrency;
    _byExpiry =
        settings.rememberRechargeEntry && settings.rechargeEntryByExpiry;
    _applyPrefill();
    if (_byExpiry && !_dated) _byExpiry = false;
  }

  /// Switches between entering the recharge date and the expiry date; the
  /// value already shown carries over so nothing has to be typed again.
  void _setEntryMode(bool byExpiry) {
    if (byExpiry == _byExpiry) return;
    final (expiry, _) = _preview();
    setState(() {
      if (byExpiry) {
        _expiryInput = expiry ?? _expiryInput;
        if (!_dated) _kind = ValidityKind.days;
        _override = false;
      } else {
        _date = _effectiveStart;
      }
      _byExpiry = byExpiry;
    });
    final settings = ref.read(settingsProvider);
    if (settings.rememberRechargeEntry) {
      ref
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(rechargeEntryByExpiry: byExpiry));
    }
  }

  /// The recharge date: as entered, or worked out from the expiry date.
  LocalDate get _effectiveStart {
    if (!_byExpiry) return _date;
    final n = int.tryParse(_validity.text);
    if (_expiryInput == null || n == null || n < 1 || !_dated) return _date;
    try {
      return _calc.startFor(expiry: _expiryInput!, kind: _kind, value: n);
    } on ArgumentError {
      return _date;
    }
  }

  void _applyPrefill() {
    final p = widget.prefill;
    if (p == null) return;
    _uncertain = p.uncertain;
    if (p.amountMinor != null) _amount.text = minorToText(p.amountMinor!);
    if (p.currency != null) _currency = p.currency!;
    if (p.date != null) _date = p.date!;
    if (p.noExpiry) {
      _kind = ValidityKind.unlimited;
    } else if (p.validityDays != null) {
      _kind = ValidityKind.days;
      _validity.text = '${p.validityDays}';
      if (p.expiry != null) {
        // Keep the SMS's stated expiry if it differs from the computed one.
        final computed = _calc.compute(
          rechargeDate: _date,
          kind: ValidityKind.days,
          value: p.validityDays,
        );
        if (computed != p.expiry) {
          _override = true;
          _overrideDate = p.expiry;
        }
      }
    } else if (p.validityMonths != null) {
      _kind = ValidityKind.months;
      _validity.text = '${p.validityMonths}';
    } else if (p.expiry != null) {
      _kind = ValidityKind.manualDate;
      _manualExpiry = p.expiry;
    }
    _expiryInput = p.expiry;
    _plan.text = p.planName ?? '';
    _data.text = p.data ?? '';
    _calls.text = p.calls ?? '';
    _sms.text = p.sms ?? '';
    _txn.text = p.transactionRef ?? '';
  }

  ExpiryCalculator get _calc => ExpiryCalculator(
    countRechargeDay: ref.read(settingsProvider).countRechargeDay,
  );

  void _load() {
    if (_loaded) return;
    if (_isEdit) {
      final db = ref.read(databaseProvider);
      (db.select(
        db.recharges,
      )..where((t) => t.id.equals(widget.rechargeId!))).getSingleOrNull().then((
        r,
      ) {
        if (r == null || !mounted) return;
        setState(() {
          _existing = r;
          _connectionId = r.connectionId;
          _amount.text = minorToText(r.amount);
          _currency = r.currency;
          _date = r.rechargeDate;
          _expiryInput = r.expiryDate;
          _autoRenew = r.autoRenew;
          _exactTime = r.expiryMinutes != null;
          _expiryMinutes = r.expiryMinutes ?? _expiryMinutes;
          _kind = r.validityKind;
          if (!_dated) _byExpiry = false;
          _planType = r.planType;
          _validity.text = '${r.validityValue ?? 28}';
          if (r.validityKind == ValidityKind.manualDate) {
            _manualExpiry = r.expiryDate;
          }
          _override =
              r.expiryOverridden && r.validityKind != ValidityKind.manualDate;
          _overrideDate = _override ? r.expiryDate : null;
          _plan.text = r.planName ?? '';
          _planDesc.text = r.planDescription ?? '';
          _data.text = r.dataAllowance ?? '';
          _calls.text = r.callingBenefits ?? '';
          _sms.text = r.smsBenefits ?? '';
          _txn.text = r.transactionRef ?? '';
          _notes.text = r.notes ?? '';
          _payerId = r.payerId;
          _loaded = true;
        });
      });
    } else {
      // New recharge: reuse the connection's last currency and plan values.
      final v = _connectionId == null
          ? null
          : ref.read(connectionViewProvider(_connectionId!));
      final last = v?.latestRecharge;
      _planType = last?.planType ?? _defaultPlanType(v);
      if (widget.prefill == null && last != null) {
        _currency = last.currency;
        _amount.text = minorToText(last.amount);
        if (last.validityKind == ValidityKind.days ||
            last.validityKind == ValidityKind.months) {
          _kind = last.validityKind;
          _validity.text = '${last.validityValue ?? 28}';
        }
        _plan.text = last.planName ?? '';
        _data.text = last.dataAllowance ?? '';
        _calls.text = last.callingBenefits ?? '';
        _sms.text = last.smsBenefits ?? '';
      } else if (v != null && widget.prefill?.currency == null) {
        _currency =
            CountryCatalogue.byIso(v.connection.countryIso)?.currency ??
            _currency;
      }
      _loaded = true;
    }
  }

  @override
  void dispose() {
    for (final c in [
      _amount,
      _validity,
      _plan,
      _planDesc,
      _data,
      _calls,
      _sms,
      _txn,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Computed expiry, or an error message.
  (LocalDate?, String?) _preview() {
    if (_byExpiry) {
      final n = int.tryParse(_validity.text);
      if (_expiryInput == null) return (null, 'Pick the expiry date');
      if (n == null || n < 1) return (null, 'Enter the validity');
      return (_expiryInput, null);
    }
    if (_override && _overrideDate != null) return (_overrideDate, null);
    try {
      return (
        _calc.compute(
          rechargeDate: _date,
          kind: _kind,
          value: int.tryParse(_validity.text),
          manualDate: _manualExpiry,
        ),
        null,
      );
    } on ArgumentError catch (e) {
      return (null, '${e.message}');
    }
  }

  /// Whether the validity from [start] lands exactly on [expiry].
  bool _expiryMatches(LocalDate start, LocalDate? expiry) {
    try {
      return _calc.compute(
            rechargeDate: start,
            kind: _kind,
            value: int.tryParse(_validity.text),
          ) ==
          expiry;
    } on ArgumentError {
      return false;
    }
  }

  String? _t(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _connectionId == null) return;
    final (expiry, error) = _preview();
    if (error != null) {
      showSnack(context, error, error: true);
      return;
    }
    final start = _effectiveStart;
    if (!_byExpiry &&
        _override &&
        _overrideDate != null &&
        _overrideDate!.isBefore(_date)) {
      showSnack(
        context,
        'Expiry cannot be before the recharge date',
        error: true,
      );
      return;
    }
    final repo = ref.read(rechargeRepositoryProvider);
    final amount = parseMinor(_amount.text);
    final dups = await repo.findDuplicates(
      connectionId: _connectionId!,
      rechargeDate: start,
      amount: amount,
      transactionRef: _t(_txn),
      excludeId: widget.rechargeId,
    );
    if (dups.isNotEmpty && mounted) {
      final d = dups.first;
      final go = await confirm(
        context,
        ref,
        title: 'Possible duplicate',
        message:
            'A recharge of ${Fmt.money(d.amount, d.currency)} on ${Fmt.date(d.rechargeDate)} '
            '${d.transactionRef != null ? '(ref ${d.transactionRef}) ' : ''}is already recorded. Save anyway?',
        confirmLabel: 'Save anyway',
      );
      if (!go) return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final companion = RechargesCompanion(
      connectionId: Value(_connectionId!),
      amount: Value(amount),
      currency: Value(_currency),
      rechargeDate: Value(start),
      validityKind: Value(_kind),
      planType: Value(_planType),
      validityValue: Value(
        _kind == ValidityKind.days || _kind == ValidityKind.months
            ? int.tryParse(_validity.text)
            : null,
      ),
      expiryDate: Value(expiry),
      expiryOverridden: Value(
        _kind == ValidityKind.manualDate ||
            (!_byExpiry && _override && _overrideDate != null) ||
            (_byExpiry && _expiryMatches(start, expiry) == false),
      ),
      autoRenew: Value(_autoRenew && _dated && expiry != null),
      expiryMinutes: Value(
        _exactTime && expiry != null ? _expiryMinutes : null,
      ),
      planName: Value(_t(_plan)),
      planDescription: Value(_t(_planDesc)),
      dataAllowance: Value(
        _planType == RechargePlanType.voiceOnly ||
                _planType == RechargePlanType.topUp
            ? null
            : _t(_data),
      ),
      callingBenefits: Value(
        _planType == RechargePlanType.dataOnly ? null : _t(_calls),
      ),
      smsBenefits: Value(
        _planType == RechargePlanType.dataOnly ? null : _t(_sms),
      ),
      transactionRef: Value(_t(_txn)),
      notes: Value(_t(_notes)),
      payerId: Value(_payerId),
      source: Value(
        widget.prefill?.fromSms ?? false
            ? RecordSource.sms
            : (_existing?.source ?? RecordSource.manual),
      ),
      createdAt: Value(now),
      updatedAt: Value(now),
    );
    try {
      String id;
      if (_isEdit) {
        id = widget.rechargeId!;
        await repo.update(id, companion);
      } else {
        id = await repo.add(companion);
      }
      await _confirmationNotice(expiry);
      if (!mounted) return;
      if (widget.onSaved != null) {
        widget.onSaved!(id);
      } else {
        context.pop();
      }
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmationNotice(LocalDate? expiry) async {
    final settings = ref.read(settingsProvider);
    final v = ref.read(connectionViewProvider(_connectionId!));
    final title = '${v?.title ?? 'Recharge'} ${_isEdit ? 'updated' : 'saved'}';
    final body = expiry == null
        ? 'No expiry. Reminders are off for this plan.'
        : 'Valid till ${Fmt.date(expiry)}. Reminders have been rescheduled.';
    if (mounted) showSnack(context, '$title · $body');
    if (settings.confirmationNotifications) {
      try {
        await ref
            .read(notificationServiceProvider)
            .showConfirmation(
              title,
              body,
              payload: 'connection:$_connectionId',
            );
      } catch (_) {
        // Notifications may be disabled; the snackbar already confirmed.
      }
    }
  }

  Future<void> _delete() async {
    if (!await confirm(
      context,
      ref,
      title: 'Delete this recharge?',
      message: 'It will be removed from history and totals. The timeline keeps a note.',
      confirmLabel: 'Delete',
      destructive: true,
    )) {
      return;
    }
    await ref.read(rechargeRepositoryProvider).delete(widget.rechargeId!);
    if (mounted) context.pop();
  }

  InputDecoration _flag(InputDecoration d, String key) =>
      _uncertain.contains(key)
      ? d.copyWith(
          helperText: 'Read from the SMS — please check',
          helperStyle: TextStyle(color: Theme.of(context).colorScheme.tertiary),
        )
      : d;

  @override
  Widget build(BuildContext context) {
    _load();
    final v = _connectionId == null
        ? null
        : ref.watch(connectionViewProvider(_connectionId!));
    final owners = ref.watch(ownersProvider).value ?? const <Owner>[];
    final payer = owners.where((o) => o.id == _payerId).firstOrNull;
    final (expiry, error) = _preview();
    final dated = _kind == ValidityKind.days || _kind == ValidityKind.months;
    final timeNote = _exactTime ? ', ${Fmt.minutes(_expiryMinutes)}' : '';
    final showData =
        _planType != RechargePlanType.voiceOnly &&
        _planType != RechargePlanType.topUp;
    final showVoice = _planType != RechargePlanType.dataOnly;

    return FormPage(
      title: _isEdit ? 'Edit recharge' : 'Record recharge',
      formKey: _form,
      loaded: _loaded,
      saving: _saving,
      canSave: _connectionId != null,
      onSave: _save,
      actions: [
        if (_isEdit)
          HeaderIconButton(
            icon: Icons.delete_outline,
            tooltip: 'Delete',
            onPressed: _delete,
          ),
      ],
      children: [
        PlanPresetNotice(
          model: ServiceModel.prepaid,
          providerId: v?.connection.providerId,
          onPicked: _applyPreset,
        ),
        FormSection(
          children: [
            if (v != null)
              Row(
                children: [
                  ProviderLogo(provider: v.provider, kind: v.kind, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          v.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(v.identifier),
                      ],
                    ),
                  ),
                ],
              )
            else
              PickerField(
                label: 'Connection',
                icon: Icons.sim_card_outlined,
                value: 'Choose…',
                onTap: () async {
                  final picked = await pickConnection(
                    context,
                    ref,
                    where: (x) => x.isPrepaid,
                  );
                  if (picked != null) {
                    setState(() {
                      _connectionId = picked.id;
                      _planType = _defaultPlanType(picked);
                    });
                  }
                },
              ),
            AmountField(
              controller: _amount,
              currency: _currency,
              onCurrencyTap: () async {
                final c = await pickCurrency(context, ref, _currency);
                if (c != null) setState(() => _currency = c);
              },
            ),
            if (_uncertain.contains('amount'))
              const FormNote(
                'Amount read from the SMS. Please check it.',
                icon: Icons.help_outline,
              ),
          ],
        ),

        FormSection(
          title: 'Dates and validity',
          children: [
            ChipChoice<bool>(
              label: 'Enter the',
              options: const [false, true],
              value: _byExpiry,
              optionLabel: (e) => e ? 'Expiry date' : 'Recharge date',
              optionIcon: (e) =>
                  e ? Icons.event_busy_rounded : Icons.event_available_rounded,
              helper: _byExpiry
                  ? 'The recharge date is worked out from the validity.'
                  : 'The expiry date is worked out from the validity.',
              onChanged: _setEntryMode,
            ),
            if (_byExpiry)
              DateField(
                label: 'Expiry date (last valid day)',
                value: _expiryInput,
                helper: _uncertain.contains('expiry')
                    ? 'Read from the SMS. Please check it.'
                    : null,
                onChanged: (d) =>
                    setState(() => _expiryInput = d ?? _expiryInput),
              )
            else
              DateField(
                label: 'Recharge date',
                value: _date,
                helper: _uncertain.contains('date')
                    ? 'Read from the SMS. Please check it.'
                    : null,
                onChanged: (d) => setState(() => _date = d ?? _date),
              ),
            ChipChoice<ValidityKind>(
              label: 'Valid for',
              // Working back from an expiry date needs a length of time.
              options: _byExpiry
                  ? const [ValidityKind.days, ValidityKind.months]
                  : ValidityKind.values,
              value: _kind,
              optionLabel: (k) => k.label,
              onChanged: (k) => setState(() {
                _kind = k;
                if (!_dated) {
                  _override = false;
                  _autoRenew = false;
                }
              }),
            ),
            if (dated) ...[
              TextFormField(
                controller: _validity,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _flag(
                  InputDecoration(
                    labelText: _kind == ValidityKind.days
                        ? 'Number of days'
                        : 'Number of months',
                    prefixIcon: const Icon(Icons.timelapse),
                  ),
                  'validity',
                ),
                onChanged: (_) => setState(() {
                  // A changed validity replaces an earlier manual override.
                  _override = false;
                  _overrideDate = null;
                }),
                validator: (s) {
                  final n = int.tryParse(s ?? '');
                  if (n == null || n < 1) {
                    return 'Enter a number of ${_kind == ValidityKind.days ? 'days' : 'months'}';
                  }
                  return null;
                },
              ),
              if (_kind == ValidityKind.days)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final d in const [1, 7, 28, 30, 56, 84, 90, 180, 365])
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text('$d'),
                        selected: _validity.text == '$d',
                        onSelected: (_) => setState(() {
                          _validity.text = '$d';
                          _override = false;
                          _overrideDate = null;
                        }),
                      ),
                  ],
                ),
            ],
            if (!_byExpiry && _kind == ValidityKind.manualDate)
              DateField(
                label: 'Last valid day',
                value: _manualExpiry,
                firstDate: _date,
                onChanged: (d) => setState(() => _manualExpiry = d),
              ),
            ResultBanner(
              icon: error != null
                  ? Icons.error_outline
                  : Icons.event_available_rounded,
              error: error != null,
              title:
                  error ??
                  (_byExpiry
                      ? 'Recharged on ${Fmt.date(_effectiveStart)}'
                      : expiry == null
                      ? 'No expiry'
                      : 'Valid till ${Fmt.date(expiry)}$timeNote'),
              subtitle: error != null
                  ? null
                  : _byExpiry
                  ? 'Valid till ${Fmt.date(expiry!)}$timeNote'
                  : expiry == null
                  ? 'No reminders are needed for this recharge.'
                  : _override
                  ? 'Using the date you set.'
                  : ref.read(settingsProvider).countRechargeDay
                  ? 'The recharge day counts as day 1 (change in Settings).'
                  : 'Counted from the day after the recharge (change in Settings).',
            ),
            if (dated && !_byExpiry) ...[
              ToggleRow(
                title: 'Operator shows a different date',
                subtitle: 'Use the exact date from your operator',
                value: _override,
                onChanged: (on) => setState(() {
                  _override = on;
                  if (on) {
                    _overrideDate ??= _calc.compute(
                      rechargeDate: _date,
                      kind: _kind,
                      value: int.tryParse(_validity.text) ?? 28,
                    );
                  }
                }),
              ),
              if (_override)
                DateField(
                  label: 'Last valid day',
                  value: _overrideDate,
                  firstDate: _date,
                  helper: _uncertain.contains('expiry')
                      ? 'Read from the SMS. Please check it.'
                      : null,
                  onChanged: (d) => setState(() => _overrideDate = d),
                ),
            ],
            if (expiry != null) ...[
              ToggleRow(
                title: 'Exact expiry time',
                subtitle: 'When your operator gives one, e.g. 11:35 or 18:56',
                icon: Icons.schedule_rounded,
                value: _exactTime,
                onChanged: (v) => setState(() => _exactTime = v),
              ),
              if (_exactTime)
                TimeField(
                  label: 'Expires at',
                  minutes: _expiryMinutes,
                  onChanged: (m) => setState(() => _expiryMinutes = m),
                ),
            ],
            if (dated)
              ToggleRow(
                title: 'Renews automatically',
                subtitle:
                    'The same plan starts again when this one ends, so you '
                    "don't have to record it each time.",
                icon: Icons.autorenew_rounded,
                value: _autoRenew,
                onChanged: (v) => setState(() => _autoRenew = v),
              ),
          ],
        ),

        FormSection(
          title: 'Plan',
          children: [
            ChipChoice<RechargePlanType>(
              label: 'Plan type',
              options: RechargePlanType.values,
              value: _planType,
              optionLabel: (t) => t.label,
              optionIcon: (t) => switch (t) {
                RechargePlanType.combo => Icons.swap_vert_circle_outlined,
                RechargePlanType.voiceOnly => Icons.call_outlined,
                RechargePlanType.dataOnly => Icons.public,
                RechargePlanType.topUp => Icons.account_balance_wallet_outlined,
              },
              onChanged: (t) => setState(() => _planType = t),
            ),
            TextFormField(
              controller: _plan,
              decoration: const InputDecoration(
                labelText: 'Plan name (optional)',
                hintText: '₹349 plan',
              ),
            ),
            if (showVoice)
              TextFormField(
                controller: _calls,
                decoration: const InputDecoration(
                  labelText: 'Calls',
                  hintText: 'Unlimited calls',
                ),
              ),
            if (showData)
              TextFormField(
                controller: _data,
                decoration: const InputDecoration(
                  labelText: 'Data',
                  hintText: '2 GB/day',
                ),
              ),
            if (showVoice)
              TextFormField(
                controller: _sms,
                decoration: const InputDecoration(
                  labelText: 'SMS',
                  hintText: '100 SMS/day',
                ),
              ),
          ],
        ),

        MoreDetails(
          summary: 'Who paid, transaction reference, notes',
          initiallyOpen: _payerId != null || _txn.text.isNotEmpty,
          children: [
            PickerField(
              label: 'Paid by',
              icon: Icons.account_balance_wallet_outlined,
              value: payer?.name ?? 'Connection default',
              onTap: () async {
                final p = await pickOwner(
                  context,
                  ref,
                  title: 'Who paid?',
                  noneLabel: 'Connection default',
                );
                if (p != null) setState(() => _payerId = p.value?.id);
              },
            ),
            TextFormField(
              controller: _txn,
              decoration: const InputDecoration(
                labelText: 'Transaction reference',
              ),
            ),
            TextFormField(
              controller: _planDesc,
              decoration: const InputDecoration(labelText: 'Plan description'),
            ),
            TextFormField(
              controller: _notes,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            if (_isEdit && _connectionId != null)
              OutlinedButton.icon(
                icon: const Icon(Icons.attach_file),
                label: const Text('Attach receipt'),
                onPressed: () => addAttachment(
                  context,
                  ref,
                  connectionId: _connectionId!,
                  targetType: AttachmentTarget.recharge,
                  targetId: widget.rechargeId,
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Fills everything except the dates from a saved plan.
  void _applyPreset(PlanPreset p) {
    setState(() {
      _amount.text = minorToText(PlanPricing.totalOf(p));
      _currency = p.currency;
      _planType = p.planType;
      _kind = p.validityKind;
      if (p.validityValue != null) _validity.text = '${p.validityValue}';
      // Working back from an expiry date needs days or months.
      if (!_dated) _byExpiry = false;
      _override = false;
      _overrideDate = null;
      _plan.text = p.name;
      _planDesc.text = p.description ?? '';
      _data.text = p.dataAllowance ?? '';
      _calls.text = p.callingBenefits ?? '';
      _sms.text = p.smsBenefits ?? '';
    });
    showSnack(context, 'Filled from ${p.name}. Check the dates and save.');
  }

  /// Voice-only and data-only SIMs default to the matching plan type.
  RechargePlanType _defaultPlanType(ConnectionView? v) =>
      switch (v?.sim?.usage) {
        SimUsage.voiceOnly => RechargePlanType.voiceOnly,
        SimUsage.dataOnly || SimUsage.iot => RechargePlanType.dataOnly,
        _ when v?.kind == ConnectionKind.dataConnection =>
          RechargePlanType.dataOnly,
        _ => RechargePlanType.combo,
      };
}
