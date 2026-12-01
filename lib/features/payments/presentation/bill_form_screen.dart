import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../attachments/presentation/attachments_section.dart';
import '../../plans/domain/plan_pricing.dart';
import '../../plans/presentation/plan_screens.dart';
import '../domain/billing_schedule.dart';

class BillFormScreen extends ConsumerStatefulWidget {
  const BillFormScreen({super.key, this.connectionId, this.billId});

  final String? connectionId;
  final String? billId;

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  String _currency = 'INR';
  LocalDate? _periodStart;
  LocalDate? _periodEnd;
  LocalDate? _billDate;
  LocalDate _due = LocalDate.today();
  bool _waived = false;
  bool _paidNow = false;
  String? _connectionId;
  bool _loaded = false;
  bool _saving = false;

  bool get _isEdit => widget.billId != null;

  @override
  void initState() {
    super.initState();
    _connectionId = widget.connectionId;
    if (_isEdit) {
      final db = ref.read(databaseProvider);
      (db.select(
        db.bills,
      )..where((t) => t.id.equals(widget.billId!))).getSingleOrNull().then((b) {
        if (b == null || !mounted) return;
        setState(() {
          _connectionId = b.connectionId;
          _amount.text = minorToText(b.amount);
          _currency = b.currency;
          _periodStart = b.periodStart;
          _periodEnd = b.periodEnd;
          _billDate = b.billDate;
          _due = b.dueDate;
          _waived = b.isWaived;
          _notes.text = b.notes ?? '';
          _loaded = true;
        });
      });
    }
  }

  void _defaults() {
    if (_loaded || _isEdit || _connectionId == null) return;
    final v = ref.read(connectionViewProvider(_connectionId!));
    final plan = v?.billing;
    if (plan != null) {
      final schedule = BillingSchedule(
        cycle: plan.cycle,
        cycleDays: plan.cycleDays,
        nextDueDate: plan.nextDueDate,
        billLeadDays: plan.billLeadDays,
      );
      _amount.text = minorToText(plan.amount);
      _currency = plan.currency;
      _due = plan.nextDueDate;
      _billDate = schedule.nextBillDate;
      // Period: the cycle that ends just before this due date.
      final prevDue = plan.cycle == BillingCycle.customDays
          ? plan.nextDueDate.addDays(-(plan.cycleDays ?? 30))
          : plan.nextDueDate.addMonths(-plan.cycle.months);
      _periodStart = prevDue;
      _periodEnd = plan.nextDueDate.addDays(-1);
    } else {
      _currency = ref.read(settingsProvider).defaultCurrency;
    }
    _loaded = true;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _connectionId == null) return;
    setState(() => _saving = true);
    final repo = ref.read(billingRepositoryProvider);
    final amount = parseMinor(_amount.text);
    final companion = BillsCompanion(
      connectionId: Value(_connectionId!),
      amount: Value(amount),
      currency: Value(_currency),
      periodStart: Value(_periodStart),
      periodEnd: Value(_periodEnd),
      billDate: Value(_billDate),
      dueDate: Value(_due),
      isWaived: Value(_waived),
      notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    );
    try {
      if (_isEdit) {
        await repo.updateBill(widget.billId!, companion);
      } else {
        final existing = await repo.billForDueDate(_connectionId!, _due);
        if (existing != null && mounted) {
          final go = await confirm(
            context,
            ref,
            title: 'Bill already recorded',
            message:
                'A bill due ${Fmt.date(_due)} for ${Fmt.money(existing.amount, existing.currency)} '
                'exists. Add another one?',
            confirmLabel: 'Add anyway',
          );
          if (!go) {
            setState(() => _saving = false);
            return;
          }
        }
        final id = await repo.addBill(companion);
        if (_paidNow && !_waived && amount > 0) {
          await repo.payBillInFull(
            id,
            outstanding: amount,
            on: LocalDate.today(),
          );
        }
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _defaults();
    final v = _connectionId == null
        ? null
        : ref.watch(connectionViewProvider(_connectionId!));
    final title = _isEdit ? 'Edit bill' : 'Record bill';
    if (!_loaded && _connectionId == null) {
      return Scaffold(
        appBar: GAppBar(title: Text(title)),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Which connection is this bill for?',
          message: 'Bills belong to postpaid and broadband connections.',
          action: FilledButton(
            onPressed: () async {
              final c = await pickConnection(
                context,
                ref,
                where: (x) => !x.isPrepaid,
              );
              if (c != null) setState(() => _connectionId = c.id);
            },
            child: const Text('Choose connection'),
          ),
        ),
      );
    }
    return FormPage(
      title: title,
      formKey: _form,
      loaded: _loaded,
      saving: _saving,
      onSave: _save,
      actions: [
        if (_isEdit)
          HeaderIconButton(
            icon: Icons.delete_outline,
            tooltip: 'Delete',
            onPressed: () async {
              if (await confirm(
                context,
                ref,
                title: 'Delete bill?',
                message:
                    'Payments made against it are kept as unlinked payments.',
                confirmLabel: 'Delete',
                destructive: true,
              )) {
                await ref
                    .read(billingRepositoryProvider)
                    .deleteBill(widget.billId!);
                if (context.mounted) context.pop();
              }
            },
          ),
      ],
      children: [
        // Postpaid presets fill the bill amount (price + GST).
        PlanPresetNotice(
          model: ServiceModel.billing,
          providerId: v?.connection.providerId,
          onPicked: (p) {
            setState(() {
              _amount.text = minorToText(PlanPricing.totalOf(p));
              _currency = p.currency;
            });
            showSnack(context, 'Amount filled from ${p.name}');
          },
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
              ),
            AmountField(
              controller: _amount,
              currency: _currency,
              label: 'Bill amount',
              onCurrencyTap: () async {
                final c = await pickCurrency(context, ref, _currency);
                if (c != null) setState(() => _currency = c);
              },
            ),
            DateField(
              label: 'Due date',
              value: _due,
              onChanged: (d) => setState(() => _due = d ?? _due),
            ),
            ToggleRow(
              title: 'Waived',
              subtitle: 'Nothing is owed and it does not count as spending',
              value: _waived,
              onChanged: (x) => setState(() => _waived = x),
            ),
            if (!_isEdit && !_waived)
              ToggleRow(
                title: 'Already paid in full today',
                value: _paidNow,
                onChanged: (x) => setState(() => _paidNow = x),
              ),
          ],
        ),
        MoreDetails(
          summary: 'Bill date, billing period and notes',
          children: [
            DateField(
              label: 'Bill date',
              value: _billDate,
              allowClear: true,
              onChanged: (d) => setState(() => _billDate = d),
            ),
            Row(
              children: [
                Expanded(
                  child: DateField(
                    label: 'Period from',
                    value: _periodStart,
                    allowClear: true,
                    onChanged: (d) => setState(() => _periodStart = d),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DateField(
                    label: 'Period to',
                    value: _periodEnd,
                    allowClear: true,
                    onChanged: (d) => setState(() => _periodEnd = d),
                  ),
                ),
              ],
            ),
            TextFormField(
              controller: _notes,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
        if (!_isEdit)
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 14, 6, 0),
            child: FormNote(
              'Recording the bill for the current due date moves the next due '
              'date forward by one cycle. Earlier bills are never changed.',
            ),
          ),
        if (_isEdit)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.attach_file),
                    label: const Text('Attach invoice'),
                    onPressed: () => addAttachment(
                      context,
                      ref,
                      connectionId: _connectionId!,
                      targetType: AttachmentTarget.bill,
                      targetId: widget.billId,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('Record payment'),
                    onPressed: () => context.push(
                      '/connection/$_connectionId/payment/new?bill=${widget.billId}',
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
