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
import '../../connections/domain/connection_view.dart';

const kPaymentMethods = [
  'UPI',
  'Card',
  'Net banking',
  'Wallet',
  'Auto-debit',
  'Cash',
  'Other',
];

class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({
    super.key,
    this.connectionId,
    this.paymentId,
    this.billId,
  });

  final String? connectionId;
  final String? paymentId;
  final String? billId;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _ref = TextEditingController();
  final _notes = TextEditingController();
  PaymentKind _kind = PaymentKind.payment;
  String _currency = 'INR';
  LocalDate _date = LocalDate.today();
  String? _method = 'UPI';
  String? _billId;
  String? _payerId;
  String? _connectionId;
  bool _loaded = false;
  bool _saving = false;

  bool get _isEdit => widget.paymentId != null;

  @override
  void initState() {
    super.initState();
    _connectionId = widget.connectionId;
    _billId = widget.billId;
    if (_isEdit) {
      final db = ref.read(databaseProvider);
      (db.select(db.payments)..where((t) => t.id.equals(widget.paymentId!)))
          .getSingleOrNull()
          .then((p) {
            if (p == null || !mounted) return;
            setState(() {
              _connectionId = p.connectionId;
              _kind = p.kind;
              _amount.text = minorToText(p.amount);
              _currency = p.currency;
              _date = p.paymentDate;
              _method = p.method;
              _billId = p.billId;
              _payerId = p.payerId;
              _ref.text = p.reference ?? '';
              _notes.text = p.notes ?? '';
              _loaded = true;
            });
          });
    }
  }

  void _defaults(ConnectionView? v) {
    if (_loaded || _isEdit || v == null) return;
    _currency =
        v.billing?.currency ??
        v.latestRecharge?.currency ??
        ref.read(settingsProvider).defaultCurrency;
    final bill =
        v.bills.where((b) => b.bill.id == _billId).firstOrNull ??
        (v.outstandingBills.isEmpty ? null : v.outstandingBills.last);
    if (bill != null && bill.status.isOutstanding) {
      _billId = bill.bill.id;
      _amount.text = minorToText(bill.state.outstanding);
      _currency = bill.bill.currency;
    } else if (v.billing != null) {
      _amount.text = minorToText(v.billing!.amount);
    }
    _loaded = true;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _connectionId == null) return;
    final repo = ref.read(billingRepositoryProvider);
    final amount = parseMinor(_amount.text);
    final reference = _ref.text.trim().isEmpty ? null : _ref.text.trim();
    final dups = await repo.findDuplicatePayments(
      connectionId: _connectionId!,
      date: _date,
      amount: amount,
      reference: reference,
      excludeId: widget.paymentId,
    );
    if (dups.isNotEmpty && mounted) {
      final go = await confirm(
        context,
        ref,
        title: 'Possible duplicate',
        message:
            'A payment of ${Fmt.money(dups.first.amount, dups.first.currency)} on '
            '${Fmt.date(dups.first.paymentDate)} is already recorded. Save anyway?',
        confirmLabel: 'Save anyway',
      );
      if (!go) return;
    }
    setState(() => _saving = true);
    final companion = PaymentsCompanion(
      connectionId: Value(_connectionId!),
      billId: Value(_billId),
      payerId: Value(_payerId),
      kind: Value(_kind),
      amount: Value(amount),
      currency: Value(_currency),
      paymentDate: Value(_date),
      method: Value(_method),
      reference: Value(reference),
      notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    );
    try {
      if (_isEdit) {
        await repo.updatePayment(widget.paymentId!, companion);
      } else {
        await repo.addPayment(companion);
        if (ref.read(settingsProvider).confirmationNotifications) {
          final v = ref.read(connectionViewProvider(_connectionId!));
          try {
            await ref
                .read(notificationServiceProvider)
                .showConfirmation(
                  '${_kind == PaymentKind.refund ? 'Refund' : 'Payment'} recorded',
                  '${v?.title ?? ''} · ${Fmt.money(amount, _currency)} on ${Fmt.date(_date)}',
                  payload: 'connection:$_connectionId',
                );
          } catch (_) {}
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
    final v = _connectionId == null
        ? null
        : ref.watch(connectionViewProvider(_connectionId!));
    _defaults(v);
    final owners = ref.watch(ownersProvider).value ?? const <Owner>[];
    final payer = owners.where((o) => o.id == _payerId).firstOrNull;
    final bills = v?.bills ?? const <BillView>[];
    final selectedBill = bills.where((b) => b.bill.id == _billId).firstOrNull;
    final title = _isEdit ? 'Edit payment' : 'Record payment';

    if (_connectionId == null) {
      return Scaffold(
        appBar: GAppBar(title: Text(title)),
        body: EmptyState(
          icon: Icons.payments_outlined,
          title: 'Which connection is this payment for?',
          message: 'Choose the connection, then the bill it pays.',
          action: FilledButton(
            onPressed: () async {
              final c = await pickConnection(context, ref);
              if (c != null) setState(() => _connectionId = c.id);
            },
            child: const Text('Choose connection'),
          ),
        ),
      );
    }

    Future<void> pickBill() async {
      final picked = await showAppSheet<Picked<BillView>>(
        context,
        ref,
        tall: true,
        builder: (ctx) => ListView(
          children: [
            const SectionHeader('Link to bill'),
            ListTile(
              leading: const Icon(Icons.link_off),
              title: const Text('Not linked to a bill'),
              subtitle: const Text('e.g. installation charge, deposit'),
              onTap: () => Navigator.pop(ctx, const Picked<BillView>(null)),
            ),
            for (final b in bills)
              ListTile(
                title: Text(
                  '${Fmt.money(b.bill.amount, b.bill.currency)} due ${Fmt.date(b.bill.dueDate)}',
                ),
                subtitle: Text(
                  b.status.isOutstanding
                      ? '${b.status.label} · owes ${Fmt.money(b.state.outstanding, b.bill.currency)}'
                      : b.status.label,
                ),
                onTap: () => Navigator.pop(ctx, Picked(b)),
              ),
          ],
        ),
      );
      if (picked != null) {
        setState(() {
          _billId = picked.value?.bill.id;
          if (picked.value != null && picked.value!.status.isOutstanding) {
            _amount.text = minorToText(picked.value!.state.outstanding);
            _currency = picked.value!.bill.currency;
          }
        });
      }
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
                title: 'Delete payment?',
                message: 'Totals and the bill status will update.',
                confirmLabel: 'Delete',
                destructive: true,
              )) {
                await ref
                    .read(billingRepositoryProvider)
                    .deletePayment(widget.paymentId!);
                if (context.mounted) context.pop();
              }
            },
          ),
      ],
      children: [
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
            ChipChoice<PaymentKind>(
              label: 'This is a',
              options: const [PaymentKind.payment, PaymentKind.refund],
              value: _kind,
              optionLabel: (k) =>
                  k == PaymentKind.payment ? 'Payment' : 'Refund',
              optionIcon: (k) =>
                  k == PaymentKind.payment ? Icons.north_east : Icons.undo,
              onChanged: (k) => setState(() => _kind = k),
            ),
            PickerField(
              label: 'For bill',
              icon: Icons.receipt_long_outlined,
              value: selectedBill == null
                  ? 'Not linked to a bill'
                  : '${Fmt.money(selectedBill.bill.amount, selectedBill.bill.currency)} due '
                        '${Fmt.date(selectedBill.bill.dueDate)} · ${selectedBill.status.label}',
              onTap: pickBill,
            ),
            AmountField(
              controller: _amount,
              currency: _currency,
              allowZero: false,
              onCurrencyTap: () async {
                final c = await pickCurrency(context, ref, _currency);
                if (c != null) setState(() => _currency = c);
              },
            ),
            if (selectedBill != null && selectedBill.status.isOutstanding)
              FormNote(
                'Paying less than ${Fmt.money(selectedBill.state.outstanding, selectedBill.bill.currency)} '
                'records a partial payment.',
              ),
            DateField(
              label: _kind == PaymentKind.refund
                  ? 'Refund date'
                  : 'Payment date',
              value: _date,
              onChanged: (d) => setState(() => _date = d ?? _date),
            ),
            SelectField<String>(
              label: 'Method',
              icon: Icons.credit_card,
              value: kPaymentMethods.contains(_method) ? _method! : 'Other',
              options: kPaymentMethods,
              optionLabel: (m) => m,
              onChanged: (m) => setState(() => _method = m),
            ),
          ],
        ),
        MoreDetails(
          summary: 'Who paid, transaction reference, notes',
          initiallyOpen: _payerId != null || _ref.text.isNotEmpty,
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
              controller: _ref,
              decoration: const InputDecoration(
                labelText: 'Transaction reference',
              ),
            ),
            TextFormField(
              controller: _notes,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            if (_isEdit)
              OutlinedButton.icon(
                icon: const Icon(Icons.attach_file),
                label: const Text('Attach receipt'),
                onPressed: () => addAttachment(
                  context,
                  ref,
                  connectionId: _connectionId!,
                  targetType: AttachmentTarget.payment,
                  targetId: widget.paymentId,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
