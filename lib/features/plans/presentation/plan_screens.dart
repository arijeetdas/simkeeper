import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../domain/plan_pricing.dart';

/// "₹349 · 28 days · 2 GB/day" style summary of a preset.
String planSummary(PlanPreset p) {
  final price = Fmt.money(PlanPricing.totalOf(p), p.currency);
  final period = p.serviceModel == ServiceModel.billing
      ? p.billingCycle.label.toLowerCase()
      : switch (p.validityKind) {
          ValidityKind.days =>
            '${p.validityValue ?? 0} day${p.validityValue == 1 ? '' : 's'}',
          ValidityKind.months =>
            '${p.validityValue ?? 0} month${p.validityValue == 1 ? '' : 's'}',
          final k => k.label.toLowerCase(),
        };
  return [
    price,
    period,
    if (p.addGst) 'incl. ${p.gstPercent}% GST',
    ?p.dataAllowance,
    ?p.callingBenefits,
  ].join(' · ');
}

// ------------------------------------------------------------ list screen

class PlanPresetsScreen extends ConsumerWidget {
  const PlanPresetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = ref.watch(planPresetsProvider);
    final providers = {
      for (final p
          in ref.watch(providersListProvider).value ??
              const <TelecomProvider>[])
        p.id: p,
    };
    return Scaffold(
      appBar: GAppBar(
        title: const Text('Plan presets'),
        actions: [
          HeaderIconButton(
            icon: Icons.add_rounded,
            tooltip: 'Add plan',
            prominent: true,
            onPressed: () => context.push('/plans/new'),
          ),
        ],
      ),
      body: presets.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(e),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.bookmark_add_outlined,
              title: 'Save the plans you buy often',
              message:
                  'A plan preset remembers the price, GST, validity and '
                  'benefits, so a recharge or bill is filled in with one tap.',
              action: FilledButton.icon(
                onPressed: () => context.push('/plans/new'),
                icon: const Icon(Icons.add),
                label: const Text('Add a plan'),
              ),
            );
          }
          Widget section(String title, ServiceModel model) {
            final items = list.where((p) => p.serviceModel == model).toList();
            if (items.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader('$title · ${items.length}'),
                for (final p in items)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Card(
                      child: ListTile(
                        leading: providers[p.providerId] == null
                            ? CircleAvatar(
                                child: Icon(
                                  model == ServiceModel.prepaid
                                      ? Icons.bolt_rounded
                                      : Icons.receipt_long_rounded,
                                ),
                              )
                            : ProviderLogo(
                                provider: providers[p.providerId],
                                kind: ConnectionKind.mobileSim,
                                size: 40,
                              ),
                        title: Text(p.name),
                        subtitle: Text(planSummary(p)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/plans/${p.id}/edit'),
                      ),
                    ),
                  ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              section('Prepaid', ServiceModel.prepaid),
              section('Postpaid', ServiceModel.billing),
            ],
          );
        },
      ),
    );
  }
}

// ------------------------------------------------------------ picker + notice

/// Lets the user choose a [model] preset, the connection's operator first.
/// "New plan" opens the preset form and returns the plan just saved.
Future<PlanPreset?> pickPlanPreset(
  BuildContext context,
  WidgetRef ref, {
  required ServiceModel model,
  String? providerId,
}) async {
  final all = (ref.read(planPresetsProvider).value ?? const <PlanPreset>[])
      .where((p) => p.serviceModel == model)
      .toList();
  int rank(PlanPreset p) => p.providerId == providerId
      ? 0
      : p.providerId == null
      ? 1
      : 2;
  all.sort((a, b) {
    final r = rank(a) - rank(b);
    return r != 0 ? r : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  var addNew = false;
  final picked = await showAppSheet<PlanPreset>(
    context,
    ref,
    clearGlass: true,
    tall: all.length > 5,
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        16,
        sheetTopPadding(ctx),
        16,
        sheetBottomInset(ctx),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Text('Saved plans', style: Theme.of(ctx).textTheme.titleLarge),
        ),
        for (final p in all)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            leading: const Icon(Icons.bookmark_rounded),
            title: Text(p.name),
            subtitle: Text(planSummary(p)),
            onTap: () => Navigator.pop(ctx, p),
          ),
        const SizedBox(height: 8),
        GlassWideButton(
          label: 'New plan',
          icon: Icons.add_rounded,
          prominent: false,
          height: 46,
          onPressed: () {
            addNew = true;
            Navigator.pop(ctx);
          },
        ),
      ],
    ),
  );
  if (!addNew || !context.mounted) return picked;
  final query = [
    'model=${model.name}',
    if (providerId != null) 'provider=$providerId',
  ].join('&');
  final id = await context.push<String>('/plans/new?$query');
  if (id == null) return null;
  return ref.read(planPresetRepositoryProvider).byId(id);
}

/// Notice at the top of the recharge and bill forms: fill the form from a
/// saved plan, or save one.
class PlanPresetNotice extends ConsumerWidget {
  const PlanPresetNotice({
    super.key,
    required this.model,
    required this.onPicked,
    this.providerId,
  });

  final ServiceModel model;
  final String? providerId;
  final ValueChanged<PlanPreset> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = (ref.watch(planPresetsProvider).value ?? const [])
        .where((p) => p.serviceModel == model)
        .length;
    Future<void> choose() async {
      final p = await pickPlanPreset(
        context,
        ref,
        model: model,
        providerId: providerId,
      );
      if (p != null) onPicked(p);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: choose,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                Icon(Icons.bookmarks_rounded, color: scheme.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        count == 0
                            ? 'Save this plan for next time'
                            : 'Use a saved plan',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        count == 0
                            ? 'Add a plan preset and fill this form in one tap.'
                            : 'Fills everything except the dates · $count saved',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  count == 0 ? Icons.add_rounded : Icons.chevron_right_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ form

class PlanPresetFormScreen extends ConsumerStatefulWidget {
  const PlanPresetFormScreen({
    super.key,
    this.editId,
    this.model,
    this.providerId,
  });

  final String? editId;
  final ServiceModel? model;
  final String? providerId;

  @override
  ConsumerState<PlanPresetFormScreen> createState() =>
      _PlanPresetFormScreenState();
}

class _PlanPresetFormScreenState extends ConsumerState<PlanPresetFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _validity = TextEditingController(text: '28');
  final _data = TextEditingController();
  final _calls = TextEditingController();
  final _sms = TextEditingController();
  final _desc = TextEditingController();
  ServiceModel _model = ServiceModel.prepaid;
  String? _providerId;
  late String _currency;
  bool _addGst = false;

  /// GST follows prepaid/postpaid until the user sets it themselves.
  bool _gstTouched = false;
  RechargePlanType _planType = RechargePlanType.combo;
  ValidityKind _kind = ValidityKind.days;
  BillingCycle _cycle = BillingCycle.monthly;
  bool _loaded = false;
  bool _saving = false;

  bool get _isEdit => widget.editId != null;

  @override
  void initState() {
    super.initState();
    // Keeps the "You pay" total in step with the price as it is typed.
    _price.addListener(() => setState(() {}));
    _currency = ref.read(settingsProvider).defaultCurrency;
    if (!_isEdit) {
      _model = widget.model ?? ServiceModel.prepaid;
      _addGst = _model == ServiceModel.billing;
      _providerId = widget.providerId;
      _loaded = true;
      return;
    }
    ref.read(planPresetRepositoryProvider).byId(widget.editId!).then((p) {
      if (p == null || !mounted) return;
      setState(() {
        _name.text = p.name;
        _model = p.serviceModel;
        _providerId = p.providerId;
        _price.text = minorToText(p.basePrice);
        _currency = p.currency;
        _addGst = p.addGst;
        _gstTouched = true;
        _planType = p.planType;
        _kind = p.validityKind;
        _validity.text = '${p.validityValue ?? 28}';
        _cycle = p.billingCycle;
        _data.text = p.dataAllowance ?? '';
        _calls.text = p.callingBenefits ?? '';
        _sms.text = p.smsBenefits ?? '';
        _desc.text = p.description ?? '';
        _loaded = true;
      });
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _price, _validity, _data, _calls, _sms, _desc]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _t(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  bool get _dated => _kind == ValidityKind.days || _kind == ValidityKind.months;
  bool get _showData =>
      _planType != RechargePlanType.voiceOnly &&
      _planType != RechargePlanType.topUp;
  bool get _showVoice => _planType != RechargePlanType.dataOnly;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final prepaid = _model == ServiceModel.prepaid;
    final id = await ref
        .read(planPresetRepositoryProvider)
        .save(
          PlanPresetsCompanion(
            id: Value(widget.editId ?? ''),
            name: Value(_name.text.trim()),
            serviceModel: Value(_model),
            providerId: Value(_providerId),
            basePrice: Value(parseMinor(_price.text)),
            currency: Value(_currency),
            addGst: Value(_addGst),
            gstPercent: const Value(18),
            planType: Value(_planType),
            validityKind: Value(prepaid ? _kind : ValidityKind.days),
            validityValue: Value(
              prepaid && _dated ? int.tryParse(_validity.text) : null,
            ),
            billingCycle: Value(_cycle),
            dataAllowance: Value(_showData ? _t(_data) : null),
            callingBenefits: Value(_showVoice ? _t(_calls) : null),
            smsBenefits: Value(_showVoice ? _t(_sms) : null),
            description: Value(_t(_desc)),
            createdAt: Value(DateTime.now()),
            updatedAt: Value(DateTime.now()),
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    context.pop(id);
  }

  Future<void> _delete() async {
    if (!await confirm(
      context,
      ref,
      title: 'Delete this plan?',
      message: 'Recharges and bills already recorded are not changed.',
      confirmLabel: 'Delete',
      destructive: true,
    )) {
      return;
    }
    await ref.read(planPresetRepositoryProvider).delete(widget.editId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final providers =
        ref.watch(providersListProvider).value ?? const <TelecomProvider>[];
    final provider = providers.where((p) => p.id == _providerId).firstOrNull;
    final base = parseMinor(_price.text);
    final gst = _addGst ? PlanPricing.gst(base, 18) : 0;
    final prepaid = _model == ServiceModel.prepaid;

    return FormPage(
      title: _isEdit ? 'Edit plan' : 'New plan',
      formKey: _form,
      loaded: _loaded,
      saving: _saving,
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
        FormSection(
          children: [
            TextFormField(
              controller: _name,
              autofocus: !_isEdit,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Plan name',
                hintText: 'Jio ₹349 · 2 GB/day',
              ),
              validator: (s) =>
                  (s ?? '').trim().isEmpty ? 'Give the plan a name' : null,
            ),
            ChipChoice<ServiceModel>(
              label: 'For',
              options: const [ServiceModel.prepaid, ServiceModel.billing],
              value: _model,
              optionLabel: (m) =>
                  m == ServiceModel.prepaid ? 'Prepaid' : 'Postpaid',
              optionIcon: (m) => m == ServiceModel.prepaid
                  ? Icons.bolt_rounded
                  : Icons.receipt_long_rounded,
              onChanged: (m) => setState(() {
                _model = m;
                if (!_gstTouched) _addGst = m == ServiceModel.billing;
              }),
            ),
            PickerField(
              label: 'Operator (optional)',
              icon: provider == null ? Icons.cell_tower : null,
              leading: provider == null
                  ? null
                  : ProviderLogo(
                      provider: provider,
                      kind: ConnectionKind.mobileSim,
                      size: 28,
                    ),
              value: provider?.name ?? 'Any operator',
              helper: 'Plans for this operator are suggested first.',
              onClear: provider == null
                  ? null
                  : () => setState(() => _providerId = null),
              onTap: () async {
                final p = await pickProvider(
                  context,
                  ref,
                  kind: ConnectionKind.mobileSim,
                  countryIso: ref.read(settingsProvider).defaultCountryIso,
                );
                if (p != null) setState(() => _providerId = p.value?.id);
              },
            ),
          ],
        ),
        FormSection(
          title: 'Price',
          children: [
            AmountField(
              controller: _price,
              currency: _currency,
              label: 'Base price',
              onCurrencyTap: () async {
                final c = await pickCurrency(context, ref, _currency);
                if (c != null) setState(() => _currency = c);
              },
              validator: (v) =>
                  parseMinor(v ?? '') <= 0 ? 'Enter the price' : null,
            ),
            ToggleRow(
              title: 'Add 18% GST on top',
              subtitle: prepaid
                  ? 'Prepaid prices usually include GST already'
                  : 'Postpaid bills usually add GST to the plan price',
              icon: Icons.percent_rounded,
              value: _addGst,
              onChanged: (v) => setState(() {
                _addGst = v;
                _gstTouched = true;
              }),
            ),
            ResultBanner(
              icon: Icons.payments_rounded,
              title: 'You pay ${Fmt.money(base + gst, _currency)}',
              subtitle: _addGst
                  ? '${Fmt.money(base, _currency)} + '
                        '${Fmt.money(gst, _currency)} GST (18%)'
                  : 'No GST added',
            ),
          ],
        ),
        FormSection(
          title: prepaid ? 'Validity' : 'Billing',
          children: [
            if (prepaid) ...[
              ChipChoice<ValidityKind>(
                label: 'Valid for',
                options: const [
                  ValidityKind.days,
                  ValidityKind.months,
                  ValidityKind.unlimited,
                ],
                value: _kind,
                optionLabel: (k) => k.label,
                onChanged: (k) => setState(() => _kind = k),
              ),
              if (_dated)
                TextFormField(
                  controller: _validity,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: _kind == ValidityKind.days
                        ? 'Number of days'
                        : 'Number of months',
                    prefixIcon: const Icon(Icons.timelapse),
                  ),
                  validator: (s) {
                    final n = int.tryParse(s ?? '');
                    return n == null || n < 1 ? 'Enter the validity' : null;
                  },
                ),
            ] else
              SelectField<BillingCycle>(
                label: 'Billing cycle',
                icon: Icons.autorenew,
                value: _cycle,
                options: BillingCycle.values
                    .where((c) => c != BillingCycle.customDays)
                    .toList(),
                optionLabel: (c) => c.label,
                onChanged: (c) => setState(() => _cycle = c),
              ),
          ],
        ),
        FormSection(
          title: 'Benefits',
          children: [
            ChipChoice<RechargePlanType>(
              label: 'Plan type',
              options: RechargePlanType.values,
              value: _planType,
              optionLabel: (t) => t.label,
              onChanged: (t) => setState(() => _planType = t),
            ),
            if (_showVoice)
              TextFormField(
                controller: _calls,
                decoration: const InputDecoration(
                  labelText: 'Calls',
                  hintText: 'Unlimited calls',
                ),
              ),
            if (_showData)
              TextFormField(
                controller: _data,
                decoration: const InputDecoration(
                  labelText: 'Data',
                  hintText: '2 GB/day',
                ),
              ),
            if (_showVoice)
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
          summary: 'Description',
          initiallyOpen: _desc.text.isNotEmpty,
          children: [
            TextFormField(
              controller: _desc,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'OTT benefits, notes…',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
