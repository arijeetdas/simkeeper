import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/utilities/phone_utils.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../connections/domain/connection_view.dart';
import '../../recharge/presentation/recharge_form_screen.dart';
import '../domain/sms_parser.dart';

/// A SIM that might be the one the SMS is about, with a reason.
class SmsCandidate {
  const SmsCandidate(this.view, this.score, this.reasons);
  final ConnectionView view;
  final int score;
  final List<String> reasons;
}

/// Ranks prepaid SIMs against the parsed SMS: number hints are strong
/// evidence, operator name weaker (numbers can be ported).
List<SmsCandidate> rankCandidates(
  ParsedSms parsed,
  Iterable<ConnectionView> views,
) {
  final out = <SmsCandidate>[];
  for (final v in views) {
    if (v.sim == null) continue;
    var score = 0;
    final reasons = <String>[];
    final nsn = PhoneUtils.nsn(v.sim!.phoneNumber);
    if (parsed.numberHints.any((h) => h.matches(nsn))) {
      score += 10;
      reasons.add('Number matches');
    }
    if (parsed.operatorId != null &&
        v.connection.providerId == parsed.operatorId!.value) {
      score += 3;
      reasons.add('Same operator');
    }
    if (v.isPrepaid) score += 1;
    out.add(SmsCandidate(v, score, reasons));
  }
  out.sort((a, b) => b.score.compareTo(a.score));
  return out;
}

class SmsImportScreen extends ConsumerStatefulWidget {
  const SmsImportScreen({super.key, this.initialText});
  final String? initialText;

  @override
  ConsumerState<SmsImportScreen> createState() => _SmsImportScreenState();
}

class _SmsImportScreenState extends ConsumerState<SmsImportScreen> {
  final _text = TextEditingController();
  ParsedSms? _parsed;
  SmsImport? _previous;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null && widget.initialText!.trim().isNotEmpty) {
      _text.text = widget.initialText!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _analyse());
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      if (mounted) showSnack(context, 'The clipboard has no text');
      return;
    }
    setState(() => _text.text = text);
    await _analyse();
  }

  Future<void> _analyse() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final parsed = SmsParser().parse(text, receivedOn: LocalDate.today());
    final previous = await ref
        .read(smsImportRepositoryProvider)
        .previousImport(text);
    final views =
        ref.read(connectionViewsProvider).value ?? const <ConnectionView>[];
    final ranked = rankCandidates(parsed, views);
    setState(() {
      _parsed = parsed;
      _previous = previous;
      _selectedId = ranked.isNotEmpty && ranked.first.score >= 10
          ? ranked.first.view.id
          : null;
    });
  }

  Future<void> _continue() async {
    final p = _parsed!;
    final id = _selectedId!;
    final text = _text.text.trim();
    final uncertain = <String>{
      if (p.amountMinor?.needsReview ?? false) 'amount',
      if (p.rechargeDate == null || p.rechargeDate!.needsReview) 'date',
      if (p.validityDays?.needsReview ?? false) 'validity',
      if (p.expiryDate?.needsReview ?? false) 'expiry',
    };
    final repo = ref.read(smsImportRepositoryProvider);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RechargeFormScreen(
          connectionId: id,
          prefill: RechargePrefill(
            amountMinor: p.amountMinor?.value,
            currency: p.currency,
            date: p.rechargeDate?.value ?? LocalDate.today(),
            validityDays: p.validityDays?.value,
            validityMonths: p.validityMonths?.value,
            expiry: p.expiryDate?.value,
            noExpiry: p.noExpiry,
            planName: p.planName?.value,
            data: p.dataAllowance,
            calls: p.callingBenefits,
            sms: p.smsBenefits,
            transactionRef: p.transactionRef,
            fromSms: true,
            uncertain: uncertain,
          ),
          onSaved: (rechargeId) async {
            await repo.record(
              message: text,
              parsed: p,
              status: SmsImportStatus.confirmed,
              connectionId: id,
              rechargeId: rechargeId,
            );
            if (!mounted) return;
            Navigator.of(context).pop();
            context.pushReplacement('/connection/$id');
          },
        ),
      ),
    );
  }

  Future<void> _discard() async {
    final p = _parsed;
    if (p != null) {
      await ref
          .read(smsImportRepositoryProvider)
          .record(
            message: _text.text.trim(),
            parsed: p,
            status: SmsImportStatus.rejected,
          );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(
      settingsProvider.select((s) => s.smsImportEnabled),
    );
    final theme = Theme.of(context);
    if (!enabled) {
      return Scaffold(
        appBar: const GAppBar(title: Text('Import SMS')),
        body: EmptyState(
          icon: Icons.sms_failed_outlined,
          title: 'SMS import is turned off',
          message: 'You can turn it on in Settings → Privacy.',
          action: FilledButton(
            onPressed: () => context.push('/settings/privacy'),
            child: const Text('Open settings'),
          ),
        ),
      );
    }
    final p = _parsed;
    final views =
        ref.watch(connectionViewsProvider).value ?? const <ConnectionView>[];
    // Full catalogue, so a detected operator shows its name even if no saved
    // connection uses it yet.
    final providers =
        ref.watch(providersListProvider).value ?? const <TelecomProvider>[];
    final candidates = p == null
        ? const <SmsCandidate>[]
        : rankCandidates(p, views);
    final operator = p?.operatorId == null
        ? null
        : providers.where((x) => x.id == p!.operatorId!.value).firstOrNull;

    return Scaffold(
      appBar: const GAppBar(title: Text('Import SMS')),
      bottomNavigationBar: p == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _discard,
                        child: const Text('Discard'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _selectedId == null || !p.hasAnyField
                            ? null
                            : _continue,
                        icon: const Icon(Icons.fact_check_outlined),
                        label: const Text('Review and save'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _PrivacyNote(android: Platform.isAndroid),
              _Step(
                number: 1,
                title: 'Message',
                done: p != null,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _text,
                          minLines: 4,
                          maxLines: 9,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'SMS text',
                            hintText: 'Recharge of Rs 299 successful… valid till 25-Dec-2026',
                            alignLabelWithHint: true,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: _paste,
                              icon: const Icon(
                                Icons.content_paste_rounded,
                                size: 18,
                              ),
                              label: const Text('Paste'),
                            ),
                            if (_text.text.isNotEmpty)
                              TextButton(
                                onPressed: () => setState(() {
                                  _text.clear();
                                  _parsed = null;
                                  _previous = null;
                                  _selectedId = null;
                                }),
                                child: const Text('Clear'),
                              ),
                            const Spacer(),
                            FilledButton.tonalIcon(
                              onPressed: _text.text.trim().isEmpty
                                  ? null
                                  : _analyse,
                              icon: const Icon(
                                Icons.auto_awesome_rounded,
                                size: 18,
                              ),
                              label: const Text('Read message'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (p != null) ...[
                if (_previous != null &&
                    _previous!.confirmationStatus == SmsImportStatus.confirmed)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: _Notice(
                      icon: Icons.content_copy_rounded,
                      color: theme.colorScheme.error,
                      text:
                          'Already imported on ${Fmt.dateTime(_previous!.createdAt)}. '
                          'Saving again would duplicate the recharge.',
                    ),
                  ),
                _Step(
                  number: 2,
                  title: 'What we found',
                  done: p.hasAnyField,
                  child: p.hasAnyField
                      ? _Findings(parsed: p, operator: operator)
                      : const _Notice(
                          icon: Icons.help_outline_rounded,
                          text: 'No recharge details found. Check that you copied the whole message.',
                        ),
                ),
                for (final w in p.warnings)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _Notice(
                      icon: Icons.warning_amber_rounded,
                      color: AppTheme.warning(theme.colorScheme),
                      text: w,
                    ),
                  ),
                _Step(
                  number: 3,
                  title: 'Which SIM is this for?',
                  done: _selectedId != null,
                  child: candidates.isEmpty
                      ? Card(
                          child: ListTile(
                            leading: const Icon(Icons.sim_card_outlined),
                            title: const Text('No SIMs yet'),
                            subtitle: const Text(
                              'Add the SIM first, then import this message.',
                            ),
                            trailing: TextButton(
                              onPressed: () => context.push(
                                '/connection/new?kind=mobileSim',
                              ),
                              child: const Text('Add SIM'),
                            ),
                          ),
                        )
                      : RadioGroup<String>(
                          groupValue: _selectedId,
                          onChanged: (v) => setState(() => _selectedId = v),
                          child: Column(
                            children: [
                              for (final c in candidates.take(8))
                                _CandidateCard(
                                  c,
                                  selected: c.view.id == _selectedId,
                                ),
                            ],
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'Nothing is saved until you review the recharge and tap Save. '
                    'Existing recharges are never changed.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.android});
  final bool android;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              android
                  ? 'Your inbox is never read. Share a recharge SMS to SIMKeeper, select its text and '
                        'choose "SIMKeeper", or paste it here. It is read on this phone only.'
                  : 'Copy the recharge SMS in Messages and paste it here. It is read on this phone only.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Numbered step with a title; turns into a check once done.
class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.child,
    this.done = false,
  });

  final int number;
  final String title;
  final bool done;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: done
                    ? AppTheme.success(scheme)
                    : scheme.primaryContainer,
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : Text(
                        '$number',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// Summary of the parsed message: operator and amount up top, then each
/// field with a confidence marker.
class _Findings extends StatelessWidget {
  const _Findings({required this.parsed, required this.operator});

  final ParsedSms parsed;
  final TelecomProvider? operator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = parsed;
    final fields = <_FieldData>[
      _FieldData(
        'Recharge date',
        p.rechargeDate == null
            ? 'Today (not in message)'
            : Fmt.date(p.rechargeDate!.value),
        p.rechargeDate?.confidence ?? Confidence.low,
        p.rechargeDate?.note,
      ),
      _FieldData(
        'Validity',
        p.noExpiry
            ? 'Unlimited / no expiry'
            : p.validityDays != null
            ? '${p.validityDays!.value} days'
            : p.validityMonths != null
            ? '${p.validityMonths!.value} months'
            : null,
        p.noExpiry
            ? Confidence.medium
            : (p.validityDays ?? p.validityMonths)?.confidence,
        p.validityDays?.note,
      ),
      _FieldData(
        'Valid till',
        p.expiryDate == null ? null : Fmt.date(p.expiryDate!.value),
        p.expiryDate?.confidence,
        p.expiryDate?.note,
      ),
      if (p.dataAllowance != null)
        _FieldData('Data', p.dataAllowance, Confidence.high, null),
      if (p.callingBenefits != null)
        _FieldData('Calls', p.callingBenefits, Confidence.high, null),
      if (p.smsBenefits != null)
        _FieldData('SMS', p.smsBenefits, Confidence.high, null),
      if (p.transactionRef != null)
        _FieldData('Transaction', p.transactionRef, Confidence.high, null),
      if (p.numberHints.isNotEmpty)
        _FieldData('Number', p.numberHints.join(', '), Confidence.high, null),
    ];
    final toCheck = [
      if (p.amountMinor?.needsReview ?? false) 1,
      for (final f in fields)
        if (f.value != null && f.confidence != Confidence.high) 1,
    ].length;
    final okColor = toCheck == 0
        ? AppTheme.success(scheme)
        : AppTheme.warning(scheme);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ProviderLogo(
                  provider: operator,
                  kind: ConnectionKind.mobileSim,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        operator?.name ?? 'Operator not detected',
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        p.amountMinor == null
                            ? 'Amount not found'
                            : Fmt.money(
                                p.amountMinor!.value,
                                p.currency ?? 'INR',
                              ),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: okColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    toCheck == 0 ? 'All clear' : '$toCheck to check',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: okColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            LayoutBuilder(
              builder: (context, c) {
                final columns = c.maxWidth >= 360 ? 2 : 1;
                final w = (c.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 14,
                  children: [
                    for (final f in fields)
                      SizedBox(width: w, child: _FieldTile(f)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldData {
  const _FieldData(this.label, this.value, this.confidence, this.note);
  final String label;
  final String? value;
  final Confidence? confidence;
  final String? note;
}

class _FieldTile extends StatelessWidget {
  const _FieldTile(this.f);
  final _FieldData f;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, color, hint) = f.value == null
        ? (Icons.remove_circle_outline, scheme.outline, 'Not found')
        : switch (f.confidence ?? Confidence.low) {
            Confidence.high => (
              Icons.check_circle_rounded,
              AppTheme.success(scheme),
              'Clear',
            ),
            Confidence.medium => (
              Icons.help_rounded,
              AppTheme.warning(scheme),
              'Please check',
            ),
            Confidence.low => (
              Icons.help_rounded,
              AppTheme.warning(scheme),
              'Guess — please check',
            ),
          };
    return Semantics(
      label: '${f.label}: ${f.value ?? 'not found'}. $hint',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(f.value ?? '—', style: theme.textTheme.bodyMedium),
                if (f.note != null && f.value != null)
                  Text(
                    f.note!,
                    style: theme.textTheme.labelSmall?.copyWith(color: color),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard(this.c, {required this.selected});

  final SmsCandidate c;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final v = c.view;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: RadioListTile<String>(
        value: v.id,
        controlAffinity: ListTileControlAffinity.trailing,
        secondary: ProviderLogo(provider: v.provider, kind: v.kind, size: 36),
        title: Text(
          '${v.title} · ${v.identifier}',
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text([v.ownerName, ...c.reasons].join(' · ')),
      ),
    );
  }
}
