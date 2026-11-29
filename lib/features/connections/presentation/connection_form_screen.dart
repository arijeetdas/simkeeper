import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/utilities/phone_utils.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../countries/data/country_catalogue.dart';
import '../../devices/domain/slot_availability.dart';
import '../../owners/presentation/owner_screens.dart';
import '../../providers/presentation/provider_actions.dart';
import '../data/connection_repository.dart';

/// Add / edit form for every connection kind. The essentials come first
/// (number, operator, owner, device); everything optional sits under
/// "More details".
class ConnectionFormScreen extends ConsumerStatefulWidget {
  const ConnectionFormScreen({
    super.key,
    this.editId,
    this.kind,
    this.ownerId,
    this.deviceId,
  });

  final String? editId;
  final ConnectionKind? kind;
  final String? ownerId;
  final String? deviceId;

  @override
  ConsumerState<ConnectionFormScreen> createState() =>
      _ConnectionFormScreenState();
}

class _ConnectionFormScreenState extends ConsumerState<ConnectionFormScreen> {
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  bool _loaded = false;

  // Common
  late ConnectionKind _kind;
  late ServiceModel _model;
  final _label = TextEditingController();
  final _description = TextEditingController();
  final _notes = TextEditingController();
  String? _ownerId;
  String? _payerId;
  String? _deviceId;
  String? _providerId;
  late String _countryIso;
  ServiceStatus _service = ServiceStatus.active;
  ConnectionCategory _category = ConnectionCategory.personal;
  bool _favourite = false;
  bool _important = false;
  bool _exclude = false;
  int? _color;
  String? _ownerError;

  // SIM
  final _phone = TextEditingController();
  bool _esim = false;

  /// Card size for physical SIMs; kept as saved, Nano by default.
  SimForm _physicalForm = SimForm.nano;
  SimUsage _usage = SimUsage.voiceData;
  SimSlot _slot = SimSlot.unassigned;
  LocalDate? _registration;
  final _iccid = TextEditingController();
  bool _allowUnverified = false;
  String? _phoneError;

  // Line
  LineTechnology _tech = LineTechnology.fiber;
  final _account = TextEditingController();
  final _rmn = TextEditingController();
  final _address = TextEditingController();
  final _plan = TextEditingController();
  final _down = TextEditingController();
  final _up = TextEditingController();
  final _dataAllowance = TextEditingController();
  bool _unlimitedData = true;
  final _router = TextEditingController();
  LocalDate? _installed;

  // Billing
  final _billAmount = TextEditingController();
  late String _currency;
  BillingCycle _cycle = BillingCycle.monthly;
  final _cycleDays = TextEditingController(text: '30');
  LocalDate? _nextDue;
  int _leadDays = 7;
  LocalDate? _renewal;
  bool _autoPay = false;

  bool get _isEdit => widget.editId != null;
  SimForm get _simForm => _esim ? SimForm.esim : _physicalForm;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _kind = widget.kind ?? ConnectionKind.mobileSim;
    _model = _kind.defaultModel;
    _countryIso = settings.defaultCountryIso;
    _currency = settings.defaultCurrency;
    _ownerId = widget.ownerId;
    if (!_isEdit) {
      // Default owner: you (Self).
      _ownerId ??= ref
          .read(ownersProvider)
          .value
          ?.where((o) => o.relationship == Relationship.self)
          .firstOrNull
          ?.id;
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Opened from a device: place the SIM in its first free slot.
        if (widget.deviceId != null && mounted) {
          setState(() => _setDevice(widget.deviceId));
        }
        // Every connection needs an owner, so make sure "you" exist first.
        _requireSelf();
      });
    }
  }

  Future<void> _requireSelf() async {
    if (!mounted) return;
    final ok = await ensureSelf(context, ref);
    if (!mounted) return;
    if (!ok) {
      context.pop();
      return;
    }
    if (_ownerId == null) {
      final self = await ref.read(ownerRepositoryProvider).self();
      if (mounted) setState(() => _ownerId = self?.id);
    }
  }

  void _load() {
    if (_loaded || !_isEdit) return;
    final v = ref.read(connectionViewProvider(widget.editId!));
    if (v == null) return;
    final c = v.connection;
    _kind = c.kind;
    _model = c.serviceModel;
    _label.text = c.label ?? '';
    _description.text = c.description ?? '';
    _notes.text = c.notes ?? '';
    _ownerId = c.ownerId;
    _payerId = c.payerId;
    _deviceId = c.deviceId;
    _providerId = c.providerId;
    _countryIso = c.countryIso;
    _service = c.serviceStatus;
    _category = c.category;
    _favourite = c.isFavourite;
    _important = c.isImportant;
    _exclude = c.excludeFromExpenses;
    _color = c.colorValue;
    final s = v.sim;
    if (s != null) {
      _phone.text = PhoneUtils.nsn(s.phoneNumber);
      _esim = s.simForm == SimForm.esim || s.simSlot == SimSlot.esim;
      if (!_esim) _physicalForm = s.simForm;
      _usage = s.usage;
      _slot = s.simSlot;
      _registration = s.registrationDate;
      _iccid.text = s.iccidSuffix ?? '';
      _allowUnverified = !s.isVerified;
    }
    final l = v.line;
    if (l != null) {
      _tech = l.technology;
      _account.text = l.accountNumber ?? '';
      _rmn.text = l.registeredMobile ?? '';
      _address.text = l.serviceAddress ?? '';
      _plan.text = l.planName ?? '';
      _down.text = l.downloadSpeed ?? '';
      _up.text = l.uploadSpeed ?? '';
      _dataAllowance.text = l.dataAllowance ?? '';
      _unlimitedData = l.unlimitedData;
      _router.text = l.routerDetails ?? '';
      _installed = l.installationDate;
    }
    final b = v.billing;
    if (b != null) {
      _billAmount.text = minorToText(b.amount);
      _currency = b.currency;
      _cycle = b.cycle;
      _cycleDays.text = '${b.cycleDays ?? 30}';
      _nextDue = b.nextDueDate;
      _leadDays = b.billLeadDays;
      _renewal = b.renewalDate;
      _autoPay = b.autoPay;
    }
    _loaded = true;
  }

  @override
  void dispose() {
    for (final c in [
      _label,
      _description,
      _notes,
      _phone,
      _iccid,
      _account,
      _rmn,
      _address,
      _plan,
      _down,
      _up,
      _dataAllowance,
      _router,
      _billAmount,
      _cycleDays,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ----------------------------------------------------- device and slot

  DeviceSlots? _slotsOf(String? deviceId) {
    if (deviceId == null) return null;
    final devices = ref.read(devicesProvider).value ?? const <Device>[];
    final d = devices.where((x) => x.id == deviceId).firstOrNull;
    if (d == null) return null;
    return DeviceSlots(d, ref.read(placedSimsProvider), except: widget.editId);
  }

  /// Picks the slot after a device or SIM type change: keeps the current
  /// one if it is still free, else the first free one.
  void _fitSlot() {
    final slots = _slotsOf(_deviceId);
    if (!_kind.hasSim) return;
    if (slots == null) {
      _slot = _esim ? SimSlot.esim : SimSlot.unassigned;
      return;
    }
    final options = slots.slotsFor(_simForm);
    if (options.isEmpty) {
      // The device can't take this SIM; leave it out of the device.
      _deviceId = null;
      _slot = _esim ? SimSlot.esim : SimSlot.unassigned;
      showSnack(context, slots.explain(_simForm)!, error: true);
      return;
    }
    if (!options.contains(_slot)) _slot = options.first;
  }

  void _setDevice(String? id) {
    _deviceId = id;
    if (_kind.hasSim) _fitSlot();
  }

  // ----------------------------------------------------------------- save

  String? _t(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  /// Validates the phone; returns E.164 (verified or best-effort) or null.
  ({String e164, bool verified, String callingCode})? _resolvePhone() {
    final raw = _phone.text.trim();
    if (raw.isEmpty) return null;
    final v = PhoneUtils.validate(raw, _countryIso);
    if (v.isValid) {
      return (
        e164: v.e164!,
        verified: true,
        callingCode: v.number!.countryCode,
      );
    }
    if (!_allowUnverified) return null;
    final cc = CountryCatalogue.byIso(_countryIso)?.callingCode ?? '';
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (raw.startsWith('+')) {
      return (e164: '+$digits', verified: false, callingCode: cc);
    }
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    return (e164: '+$cc$digits', verified: false, callingCode: cc);
  }

  Future<void> _save({bool replaceImportant = false}) async {
    setState(() {
      _phoneError = null;
      _ownerError = _ownerId == null ? 'Choose who owns this connection' : null;
    });
    final formOk = _form.currentState!.validate();
    if (!formOk || _ownerError != null) return;
    final needsSim =
        _kind == ConnectionKind.mobileSim ||
        (_kind == ConnectionKind.dataConnection &&
            _phone.text.trim().isNotEmpty);
    final phone = needsSim ? _resolvePhone() : null;
    if (needsSim && phone == null) {
      final v = PhoneUtils.validate(_phone.text, _countryIso);
      setState(
        () => _phoneError = _phone.text.trim().isEmpty
            ? 'Enter the phone number'
            : v.error ?? 'Not a valid number',
      );
      return;
    }
    if (_model == ServiceModel.billing && _nextDue == null) {
      showSnack(context, 'Set the next due date for billing', error: true);
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(connectionRepositoryProvider);
    final now = DateTime.now();
    final slot = _deviceId == null
        ? (_esim ? SimSlot.esim : SimSlot.unassigned)
        : _slot;
    final input = ConnectionInput(
      connection: ConnectionsCompanion(
        id: Value(widget.editId ?? ''),
        kind: Value(_kind),
        serviceModel: Value(_model),
        label: Value(_t(_label)),
        description: Value(_t(_description)),
        notes: Value(_t(_notes)),
        ownerId: Value(_ownerId),
        payerId: Value(_payerId == _ownerId ? null : _payerId),
        deviceId: Value(_deviceId),
        providerId: Value(_providerId),
        countryIso: Value(_countryIso),
        serviceStatus: Value(_service),
        category: Value(_category),
        isFavourite: Value(_favourite),
        isImportant: Value(_important),
        excludeFromExpenses: Value(_exclude),
        colorValue: Value(_color),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
      sim: phone == null
          ? null
          : SimDetailsCompanion(
              connectionId: const Value(''),
              phoneNumber: Value(phone.e164),
              callingCode: Value(phone.callingCode),
              simForm: Value(_simForm),
              usage: Value(_usage),
              simSlot: Value(slot),
              registrationDate: Value(_registration),
              iccidSuffix: Value(_t(_iccid)),
              isVerified: Value(phone.verified),
            ),
      line: _kind.hasLineDetails
          ? LineDetailsCompanion(
              connectionId: const Value(''),
              technology: Value(_tech),
              accountNumber: Value(_t(_account)),
              registeredMobile: Value(_t(_rmn)),
              serviceAddress: Value(_t(_address)),
              planName: Value(_t(_plan)),
              downloadSpeed: Value(_t(_down)),
              uploadSpeed: Value(_t(_up)),
              dataAllowance: Value(_unlimitedData ? null : _t(_dataAllowance)),
              unlimitedData: Value(_unlimitedData),
              routerDetails: Value(_t(_router)),
              installationDate: Value(_installed),
            )
          : null,
      billing: _model == ServiceModel.billing
          ? BillingPlansCompanion(
              connectionId: const Value(''),
              amount: Value(parseMinor(_billAmount.text)),
              currency: Value(_currency),
              cycle: Value(_cycle),
              cycleDays: Value(
                _cycle == BillingCycle.customDays
                    ? int.tryParse(_cycleDays.text)
                    : null,
              ),
              nextDueDate: Value(_nextDue!),
              billLeadDays: Value(_leadDays),
              renewalDate: Value(_renewal),
              autoPay: Value(_autoPay),
            )
          : null,
    );
    try {
      if (_isEdit) {
        await repo.update(
          widget.editId!,
          input,
          replaceImportant: replaceImportant,
        );
        if (mounted) context.pop();
      } else {
        final settings = ref.read(settingsProvider);
        final id = await repo.create(
          input,
          reminderMinutes: settings.defaultReminderMinutes,
          replaceImportant: replaceImportant,
        );
        if (mounted) context.pushReplacement('/connection/$id');
      }
    } on ImportantNumberException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final other = ref.read(connectionViewProvider(e.existingConnectionId));
      final owner = ref
          .read(ownersProvider)
          .value
          ?.where((o) => o.id == _ownerId)
          .firstOrNull;
      final replace = await confirm(
        context,
        ref,
        title: 'Replace the important number?',
        message:
            '${owner?.name ?? 'This person'} already has an important number'
            '${other == null ? '' : ': ${other.title} · ${other.identifier}'}. '
            'Only one is allowed, as banking, ID and OTP services use a '
            'single number. Make this one the important number instead?',
        confirmLabel: 'Replace',
      );
      if (replace && mounted) await _save(replaceImportant: true);
      return;
    } on DuplicateNumberException catch (e) {
      if (!mounted) return;
      setState(() => _phoneError = 'This number is already saved');
      showSnack(
        context,
        'This number is already in SIMKeeper.',
        error: true,
        actionLabel: 'Open',
        onAction: () => context.push('/connection/${e.existingConnectionId}'),
      );
    } on SimSlotException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    // Edit: wait until the views are loaded, then copy them into the form once.
    if (_isEdit) {
      ref.watch(connectionViewProvider(widget.editId!));
      _load();
    }
    final owners = ref.watch(ownersProvider).value ?? const <Owner>[];
    final devices = ref.watch(devicesProvider).value ?? const <Device>[];
    final providers =
        ref.watch(providersListProvider).value ?? const <TelecomProvider>[];
    ref.watch(placedSimsProvider);
    final owner = owners.where((o) => o.id == _ownerId).firstOrNull;
    // This person's important number, if another connection has it.
    final currentImportant = _ownerId == null
        ? null
        : (ref.watch(connectionViewsProvider).value ?? const [])
              .where(
                (v) =>
                    v.connection.ownerId == _ownerId &&
                    v.connection.isImportant &&
                    v.id != widget.editId,
              )
              .firstOrNull;
    final payer = owners.where((o) => o.id == _payerId).firstOrNull;
    final device = devices.where((d) => d.id == _deviceId).firstOrNull;
    final provider = providers.where((p) => p.id == _providerId).firstOrNull;
    final country = CountryCatalogue.byIso(_countryIso);

    return FormPage(
      title: _isEdit ? 'Edit ${_kind.label}' : 'Add ${_kind.label}',
      formKey: _form,
      loaded: _loaded,
      saving: _saving,
      onSave: _save,
      children: [
        // ------------------------------------------------ the essentials
        FormSection(
          title: _kind.hasSim ? 'Number and operator' : 'Service',
          children: [
            if (_kind.hasSim) ...[
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.telephoneNumber],
                // Digits only, the country's maximum length, and a typed or
                // pasted country code / leading 0 is dropped.
                inputFormatters: [
                  PhoneInputFormatter(
                    _countryIso,
                    anyType: _kind == ConnectionKind.dataConnection,
                  ),
                ],
                decoration: InputDecoration(
                  labelText: _kind == ConnectionKind.mobileSim
                      ? 'Phone number'
                      : 'Number (optional)',
                  prefixIcon: DialCodePrefix(
                    countryIso: _countryIso,
                    onTap: _pickCountry,
                  ),
                  errorText: _phoneError,
                  errorMaxLines: 2,
                ),
                onChanged: (_) {
                  if (_phoneError != null) {
                    setState(() => _phoneError = null);
                  }
                },
              ),
              if (_phoneError != null && _phone.text.trim().isNotEmpty)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: _allowUnverified,
                  onChanged: (v) =>
                      setState(() => _allowUnverified = v ?? false),
                  title: const Text('Save as an unverified number'),
                  subtitle: const Text(
                    'For new number ranges the offline data does not know yet.',
                  ),
                ),
            ] else
              PickerField(
                label: 'Country',
                icon: Icons.public,
                value: country == null
                    ? _countryIso
                    : '${country.flag}  ${country.name}',
                onTap: _pickCountry,
              ),
            PickerField(
              label: _kind.hasSim ? 'Operator' : 'Provider',
              icon: provider == null ? Icons.cell_tower : null,
              leading: provider == null
                  ? null
                  : ProviderLogo(provider: provider, kind: _kind, size: 28),
              value: provider?.name ?? 'Choose…',
              helper: _kind.hasSim
                  ? 'Numbers can be ported, so the operator is never guessed.'
                  : null,
              onTap: () async {
                final p = await pickProvider(
                  context,
                  ref,
                  kind: _kind,
                  countryIso: _countryIso,
                );
                if (p != null) setState(() => _providerId = p.value?.id);
              },
            ),
            if (provider != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => showProviderLogoSheet(
                    context,
                    ref,
                    provider,
                    kind: _kind,
                  ),
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: Text(
                    provider.customLogoPath == null
                        ? 'Use the real ${provider.name} logo'
                        : 'Change logo',
                  ),
                ),
              ),
            if (_kind.hasSim)
              ChipChoice<ServiceModel>(
                label: 'Plan',
                options: const [ServiceModel.prepaid, ServiceModel.billing],
                value: _model,
                optionLabel: (m) =>
                    m == ServiceModel.prepaid ? 'Prepaid' : 'Postpaid',
                optionIcon: (m) => m == ServiceModel.prepaid
                    ? Icons.bolt_rounded
                    : Icons.receipt_long_rounded,
                onChanged: (m) => setState(() => _model = m),
              ),
            if (_kind.hasSim)
              ChipChoice<SimUsage>(
                label: 'Used for',
                options: SimUsage.values,
                value: _usage,
                optionLabel: (u) => u.label,
                optionIcon: (u) => switch (u) {
                  SimUsage.voiceData => Icons.swap_vert_circle_outlined,
                  SimUsage.voiceOnly => Icons.call_outlined,
                  SimUsage.dataOnly => Icons.public,
                  SimUsage.iot => Icons.sensors,
                  SimUsage.other => Icons.more_horiz,
                },
                onChanged: (u) => setState(() => _usage = u),
              ),
            if (_kind.hasLineDetails) ...[
              TextFormField(
                controller: _plan,
                decoration: const InputDecoration(
                  labelText: 'Plan name (optional)',
                  hintText: 'Fiber 300 Mbps',
                ),
              ),
              TextFormField(
                controller: _account,
                decoration: const InputDecoration(
                  labelText: 'Account / connection ID (optional)',
                ),
              ),
            ],
            TextFormField(
              controller: _label,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nickname (optional)',
                hintText: _kind.hasSim ? "Dad's work SIM" : 'Home fibre',
              ),
            ),
          ],
        ),

        // ------------------------------------------------- who pays
        FormSection(
          title: 'Owner',
          children: [
            PickerField(
              label: 'Registered to',
              icon: owner == null ? Icons.person_outline : null,
              leading: owner == null
                  ? null
                  : OwnerAvatar(owner: owner, size: 28),
              value: owner == null
                  ? 'Choose…'
                  : owner.relationship == Relationship.self
                  ? '${owner.name} (you)'
                  : owner.name,
              helper: _ownerError,
              onTap: () async {
                final p = await pickOwner(
                  context,
                  ref,
                  title: 'Registered to',
                  noneLabel: null,
                );
                if (p?.value != null) {
                  setState(() {
                    _ownerId = p!.value!.id;
                    _ownerError = null;
                  });
                }
              },
            ),
            PickerField(
              label: 'Paid by',
              icon: payer == null
                  ? Icons.account_balance_wallet_outlined
                  : null,
              leading: payer == null
                  ? null
                  : OwnerAvatar(owner: payer, size: 28),
              value: payer?.name ?? 'The owner',
              onTap: () async {
                final p = await pickOwner(
                  context,
                  ref,
                  title: 'Who pays?',
                  noneLabel: 'The owner pays',
                );
                if (p != null) setState(() => _payerId = p.value?.id);
              },
            ),
            ToggleRow(
              title: 'Important number',
              subtitle: currentImportant == null
                  ? 'For banking, ID and OTP services. One per person.'
                  : 'Now ${currentImportant.title} · ${currentImportant.identifier}. '
                        'Turning this on makes this number the important one instead.',
              icon: Icons.verified_user_outlined,
              value: _important,
              onChanged: (v) => setState(() => _important = v),
            ),
          ],
        ),

        // ---------------------------------------------- device and slot
        if (_kind.hasSim)
          _simSection(device)
        else
          FormSection(
            title: _kind.hasLineDetails ? 'Router' : 'Device',
            children: [
              PickerField(
                label: _kind.hasLineDetails ? 'Router / ONT' : 'Device',
                icon: device == null ? Icons.router_outlined : null,
                leading: device == null
                    ? null
                    : DeviceIcon.of(device, size: 28),
                value: device?.name ?? 'Not set',
                onTap: () async {
                  final p = await pickDevice(
                    context,
                    ref,
                    routersOnly: _kind.hasLineDetails,
                    noneLabel: 'Not set',
                  );
                  if (p != null) setState(() => _deviceId = p.value?.id);
                },
              ),
            ],
          ),

        if (_model == ServiceModel.billing) _billingSection(),

        MoreDetails(
          summary: _kind.hasSim
              ? 'Status, activation date, favourite, colour and notes'
              : 'Status, speeds, address, favourite, colour and notes',
          children: [
            SelectField<ServiceStatus>(
              label: 'Service status',
              icon: Icons.power_settings_new,
              helper: 'Set by you. An expired recharge does not change this.',
              value: _service,
              options: ServiceStatus.values,
              optionLabel: (s) => s.labelFor(_kind),
              onChanged: (v) => setState(() => _service = v),
            ),
            ChipChoice<ConnectionCategory>(
              label: 'Category',
              options: ConnectionCategory.values,
              value: _category,
              optionLabel: (c) => c.label,
              onChanged: (c) => setState(() => _category = c),
            ),
            if (_kind.hasSim) ...[
              DateField(
                label: 'Activation date',
                value: _registration,
                allowClear: true,
                lastDate: LocalDate.today(),
                onChanged: (d) => setState(() => _registration = d),
              ),
              if (!_esim)
                SelectField<SimForm>(
                  label: 'SIM card size',
                  icon: Icons.sim_card_outlined,
                  value: _physicalForm,
                  options: const [
                    SimForm.nano,
                    SimForm.micro,
                    SimForm.standard,
                    SimForm.other,
                  ],
                  optionLabel: (f) => f.label,
                  onChanged: (v) => setState(() => _physicalForm = v),
                ),
              TextFormField(
                controller: _iccid,
                keyboardType: TextInputType.number,
                maxLength: 8,
                decoration: const InputDecoration(
                  labelText: 'Last digits of ICCID',
                  helperText: 'Printed on the SIM card; helps tell cards apart',
                ),
              ),
            ],
            if (_kind.hasLineDetails) ..._lineDetails(),
            ToggleRow(
              title: 'Favourite',
              icon: Icons.star_outline,
              value: _favourite,
              onChanged: (v) => setState(() => _favourite = v),
            ),
            ToggleRow(
              title: 'Leave out of expenses',
              subtitle: 'Records are kept; totals ignore it',
              icon: Icons.money_off_outlined,
              value: _exclude,
              onChanged: (v) => setState(() => _exclude = v),
            ),
            ColorChoice(
              colors: AppTheme.accentChoices,
              value: _color,
              allowNone: true,
              onChanged: (c) => setState(() => _color = c),
            ),
            TextFormField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(6, 16, 6, 0),
          child: FormNote(
            'Everything stays on this device.',
            icon: Icons.lock_outline,
          ),
        ),
      ],
    );
  }

  Future<void> _pickCountry() async {
    final c = await pickCountry(context, ref);
    if (c != null) {
      setState(() {
        _countryIso = c.iso;
        if (!_isEdit) _currency = c.currency;
        _phone.text = PhoneUtils.cleanNational(
          _phone.text,
          c.iso,
          anyType: _kind == ConnectionKind.dataConnection,
        );
        _rmn.text = PhoneUtils.cleanNational(_rmn.text, c.iso);
      });
    }
  }

  Widget _simSection(Device? device) {
    final slots = _slotsOf(device?.id);
    return FormSection(
      title: 'SIM and device',
      children: [
        ChipChoice<bool>(
          label: 'SIM type',
          options: const [false, true],
          value: _esim,
          optionLabel: (e) => e ? 'eSIM' : 'Physical SIM',
          optionIcon: (e) => e ? Icons.qr_code_2 : Icons.sim_card_outlined,
          disabledReason: (e) =>
              slots?.explain(e ? SimForm.esim : _physicalForm),
          onChanged: (e) => setState(() {
            _esim = e;
            _fitSlot();
          }),
        ),
        PickerField(
          label: 'In device',
          icon: device == null ? Icons.smartphone : null,
          leading: device == null ? null : DeviceIcon.of(device, size: 28),
          value: device?.name ?? 'Not in a device',
          helper: slots?.summary(),
          onTap: () async {
            final p = await pickDevice(
              context,
              ref,
              simForm: _simForm,
              exceptConnectionId: widget.editId,
            );
            if (p != null) setState(() => _setDevice(p.value?.id));
          },
        ),
        // Dual SIM standby: every slot takes a physical SIM or an eSIM.
        // Only free slots are offered, named after what goes in them.
        if (slots != null && slots.slotsFor(_simForm).isNotEmpty)
          ChipChoice<SimSlot>(
            label: 'Slot',
            options: slots.slotsFor(_simForm),
            value: _slot,
            optionLabel: (s) => simSlotLabel(s, _simForm),
            optionIcon: (_) =>
                _esim ? Icons.qr_code_2 : Icons.sim_card_outlined,
            onChanged: (s) => setState(() => _slot = s),
          ),
        if (slots != null && slots.inUse > 0)
          FormNote(
            [
              for (final e in slots.taken.entries)
                '${simSlotLabel(e.key, e.value.form)}: ${e.value.label}',
              for (final u in slots.unnumbered)
                '${simSlotLabel(u.slot, u.form)}: ${u.label}',
            ].join('\n'),
            icon: Icons.sim_card_outlined,
          ),
      ],
    );
  }

  Widget _billingSection() => FormSection(
    title: 'Billing',
    hint: 'Used for bill reminders and monthly estimates',
    children: [
      AmountField(
        controller: _billAmount,
        currency: _currency,
        label: 'Usual bill amount',
        onCurrencyTap: () async {
          final c = await pickCurrency(context, ref, _currency);
          if (c != null) setState(() => _currency = c);
        },
      ),
      SelectField<BillingCycle>(
        label: 'Billing cycle',
        icon: Icons.autorenew,
        value: _cycle,
        options: BillingCycle.values,
        optionLabel: (c) => c.label,
        onChanged: (v) => setState(() => _cycle = v),
      ),
      if (_cycle == BillingCycle.customDays)
        TextFormField(
          controller: _cycleDays,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Cycle length (days)'),
          validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null || n < 1 || n > 730 ? 'Enter 1–730 days' : null;
          },
        ),
      DateField(
        label: 'Next due date',
        value: _nextDue,
        onChanged: (d) => setState(() => _nextDue = d),
        helper: 'Moves forward automatically as you record bills',
      ),
      SelectField<int>(
        label: 'Bill arrives',
        icon: Icons.description_outlined,
        value: _leadDays,
        options: const [0, 3, 5, 7, 10, 14, 15, 20, 21, 30],
        optionLabel: (d) =>
            d == 0 ? 'On the due date' : '$d days before it is due',
        onChanged: (v) => setState(() => _leadDays = v),
      ),
      ToggleRow(
        title: 'Auto-pay is set up',
        icon: Icons.autorenew_rounded,
        value: _autoPay,
        onChanged: (v) => setState(() => _autoPay = v),
      ),
      DateField(
        label: 'Plan renewal date (optional)',
        value: _renewal,
        allowClear: true,
        helper: 'End of a fixed-term plan, e.g. a 12-month package',
        onChanged: (d) => setState(() => _renewal = d),
      ),
    ],
  );

  List<Widget> _lineDetails() => [
    SelectField<LineTechnology>(
      label: 'Technology',
      icon: Icons.cable,
      value: _tech,
      options: LineTechnology.values,
      optionLabel: (t) => t.label,
      onChanged: (v) => setState(() => _tech = v),
    ),
    Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _down,
            decoration: const InputDecoration(
              labelText: 'Download',
              hintText: '300 Mbps',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _up,
            decoration: const InputDecoration(
              labelText: 'Upload',
              hintText: '300 Mbps',
            ),
          ),
        ),
      ],
    ),
    ToggleRow(
      title: 'Unlimited data',
      value: _unlimitedData,
      onChanged: (v) => setState(() => _unlimitedData = v),
    ),
    if (!_unlimitedData)
      TextFormField(
        controller: _dataAllowance,
        decoration: const InputDecoration(
          labelText: 'Data allowance',
          hintText: '3.3 TB / month',
        ),
      ),
    TextFormField(
      controller: _rmn,
      keyboardType: TextInputType.number,
      inputFormatters: [PhoneInputFormatter(_countryIso)],
      decoration: InputDecoration(
        labelText: 'Registered mobile number',
        prefixIcon: DialCodePrefix(countryIso: _countryIso),
      ),
    ),
    TextFormField(
      controller: _address,
      minLines: 1,
      maxLines: 3,
      decoration: const InputDecoration(labelText: 'Service address'),
    ),
    TextFormField(
      controller: _router,
      decoration: const InputDecoration(
        labelText: 'Router details (if not added as a device)',
        helperText: 'Wi-Fi passwords are never stored',
      ),
    ),
    DateField(
      label: 'Installation date',
      value: _installed,
      allowClear: true,
      onChanged: (d) => setState(() => _installed = d),
    ),
  ];
}
