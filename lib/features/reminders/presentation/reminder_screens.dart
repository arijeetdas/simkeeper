import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/local_date.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../data/reminder_repository.dart';

/// Per-connection reminder settings.
class ConnectionRemindersScreen extends ConsumerStatefulWidget {
  const ConnectionRemindersScreen({super.key, required this.connectionId});

  final String connectionId;

  @override
  ConsumerState<ConnectionRemindersScreen> createState() =>
      _ConnectionRemindersScreenState();
}

class _ConnectionRemindersScreenState
    extends ConsumerState<ConnectionRemindersScreen> {
  List<ReminderSetting>? _rules;
  bool _enabled = true;
  int _repeat = 0;
  int _minutes = 540;

  void _load(List<Reminder> rows, Connection c) {
    if (_rules != null) return;
    _enabled = c.remindersEnabled;
    _repeat = c.repeatAfterDays;
    _rules = [
      for (final r in rows)
        ReminderSetting(
          daysBefore: r.daysBefore,
          minutes: r.notificationTime,
          enabled: r.enabled,
        ),
    ]..sort((a, b) => b.daysBefore.compareTo(a.daysBefore));
    _minutes = _rules!.isEmpty
        ? ref.read(settingsProvider).defaultReminderMinutes
        : _rules!.first.minutes;
  }

  Future<void> _save() async {
    final repo = ref.read(reminderRepositoryProvider);
    await repo.replaceFor(widget.connectionId, [
      for (final r in _rules!)
        ReminderSetting(
          daysBefore: r.daysBefore,
          minutes: _minutes,
          enabled: r.enabled,
        ),
    ]);
    await repo.setConnectionOptions(
      widget.connectionId,
      enabled: _enabled,
      repeatAfterDays: _repeat,
    );
    if (mounted) {
      showSnack(context, 'Reminders updated');
      context.pop();
    }
  }

  Future<void> _addOffset() async {
    final text = await promptText(
      context,
      title: 'Remind how many days before?',
      hint: 'e.g. 14',
      label: 'Days',
      confirmLabel: 'Add',
      keyboardType: TextInputType.number,
    );
    final days = int.tryParse(text?.trim() ?? '');
    if (days == null || days < 0 || days > 365) return;
    setState(() {
      _rules = [
        ..._rules!.where((r) => r.daysBefore != days),
        ReminderSetting(daysBefore: days, minutes: _minutes),
      ]..sort((a, b) => b.daysBefore.compareTo(a.daysBefore));
    });
  }

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(connectionViewProvider(widget.connectionId));
    final rows = ref.watch(remindersForConnectionProvider(widget.connectionId));
    if (v == null || !rows.hasValue) return const Scaffold(body: LoadingView());
    _load(rows.value!, v.connection);
    final what = v.isPrepaid ? 'the recharge expires' : 'each bill is due';
    return Scaffold(
      appBar: GAppBar(
        title: const Text('Reminders'),
        actions: [
          HeaderTextButton(label: 'Save', onPressed: _save, busy: false),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(v.title),
            subtitle: Text(v.identifier),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reminders for this connection'),
            value: _enabled,
            onChanged: (x) => setState(() => _enabled = x),
          ),
          if (_enabled) ...[
            SectionHeader(
              'Remind me before $what',
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
            ),
            for (final r in _rules!)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: r.enabled,
                title: Text(
                  r.daysBefore == 0
                      ? 'On the day'
                      : '${r.daysBefore} day${r.daysBefore == 1 ? '' : 's'} before',
                ),
                secondary: IconButton(
                  tooltip: 'Remove',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => setState(
                    () => _rules = _rules!.where((x) => x != r).toList(),
                  ),
                ),
                onChanged: (x) => setState(() {
                  _rules = [
                    for (final y in _rules!)
                      y == r
                          ? ReminderSetting(
                              daysBefore: y.daysBefore,
                              minutes: y.minutes,
                              enabled: x ?? true,
                            )
                          : y,
                  ];
                }),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addOffset,
                icon: const Icon(Icons.add),
                label: const Text('Add a day'),
              ),
            ),
            const SizedBox(height: 8),
            TimeField(
              label: 'Time of day',
              minutes: _minutes,
              onChanged: (m) => setState(() => _minutes = m),
            ),
            const SizedBox(height: 16),
            SelectField<int>(
              label: v.isPrepaid ? 'After it expires' : 'If a bill is overdue',
              icon: Icons.repeat,
              value: _repeat,
              options: const [0, 1, 2, 3, 5, 7, 14],
              optionLabel: (d) => d == 0
                  ? 'Don\'t repeat'
                  : 'Remind daily for $d day${d == 1 ? '' : 's'}',
              onChanged: (d) => setState(() => _repeat = d),
            ),
          ],
          const SizedBox(height: 24),
          const _DeliveryNote(),
        ],
      ),
    );
  }
}

class _DeliveryNote extends StatelessWidget {
  const _DeliveryNote();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Text(
        'Reminders are scheduled on this device and work offline. Android may delay them a little '
        'to save battery (turn on precise timing in Settings → Notifications), and some phone makers '
        'stop background apps — if reminders go missing, allow SIMKeeper to run in the background. '
        'iPhone keeps up to 64 upcoming notifications per app; SIMKeeper schedules the soonest and '
        'tops up whenever you open it.',
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12.5,
        ),
      ),
    ),
  );
}

/// All custom reminders.
class CustomRemindersScreen extends ConsumerWidget {
  const CustomRemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(customRemindersProvider);
    final views = ref.watch(allConnectionViewsProvider).value ?? const [];
    return Scaffold(
      appBar: GAppBar(
        title: const Text('Custom reminders'),
        actions: [
          HeaderIconButton(
            icon: Icons.add_rounded,
            tooltip: 'New reminder',
            prominent: true,
            onPressed: () => context.push('/reminders/custom/new'),
          ),
        ],
      ),
      body: list.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(e),
        data: (items) => items.isEmpty
            ? const EmptyState(
                icon: Icons.alarm_add_outlined,
                title: 'No custom reminders',
                message:
                    'Use these for non-standard plans: an annual DTH renewal, a deposit refund, '
                    'a plan that needs manual renewal…',
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final r in items)
                    ListTile(
                      leading: Icon(
                        r.enabled ? Icons.alarm_on : Icons.alarm_off,
                      ),
                      title: Text(r.title),
                      subtitle: Text(
                        [
                          '${Fmt.date(r.date)} at ${Fmt.minutes(r.notificationTime)}',
                          r.repeat.label,
                          if (r.connectionId != null)
                            views
                                    .where((v) => v.id == r.connectionId)
                                    .firstOrNull
                                    ?.title ??
                                '',
                        ].where((s) => s.isNotEmpty).join(' · '),
                      ),
                      onTap: () => context.push('/reminders/custom/${r.id}'),
                    ),
                ],
              ),
      ),
    );
  }
}

class CustomReminderFormScreen extends ConsumerStatefulWidget {
  const CustomReminderFormScreen({
    super.key,
    this.reminderId,
    this.connectionId,
  });

  final String? reminderId;
  final String? connectionId;

  @override
  ConsumerState<CustomReminderFormScreen> createState() =>
      _CustomReminderFormScreenState();
}

class _CustomReminderFormScreenState
    extends ConsumerState<CustomReminderFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _notes = TextEditingController();
  LocalDate _date = LocalDate.today().addDays(7);
  int _minutes = 540;
  CustomReminderRepeat _repeat = CustomReminderRepeat.none;
  bool _enabled = true;
  String? _connectionId;
  DateTime? _createdAt;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _connectionId = widget.connectionId;
    _minutes = ref.read(settingsProvider).defaultReminderMinutes;
    if (widget.reminderId == null) {
      _loaded = true;
    } else {
      final db = ref.read(databaseProvider);
      (db.select(db.customReminders)
            ..where((t) => t.id.equals(widget.reminderId!)))
          .getSingleOrNull()
          .then((r) {
            if (r == null || !mounted) return;
            setState(() {
              _title.text = r.title;
              _notes.text = r.notes ?? '';
              _date = r.date;
              _minutes = r.notificationTime;
              _repeat = r.repeat;
              _enabled = r.enabled;
              _connectionId = r.connectionId;
              _createdAt = r.createdAt;
              _loaded = true;
            });
          });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(reminderRepositoryProvider)
        .saveCustom(
          CustomRemindersCompanion(
            id: Value(widget.reminderId ?? ''),
            title: Value(_title.text.trim()),
            notes: Value(
              _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            ),
            date: Value(_date),
            notificationTime: Value(_minutes),
            repeat: Value(_repeat),
            enabled: Value(_enabled),
            connectionId: Value(_connectionId),
            createdAt: _createdAt == null
                ? const Value.absent()
                : Value(_createdAt!),
          ),
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final v = _connectionId == null
        ? null
        : ref.watch(connectionViewProvider(_connectionId!));
    return Scaffold(
      appBar: GAppBar(
        title: Text(
          widget.reminderId == null ? 'New reminder' : 'Edit reminder',
        ),
        actions: [
          if (widget.reminderId != null)
            HeaderIconButton(
              icon: Icons.delete_outline,
              tooltip: 'Delete',
              onPressed: () async {
                if (await confirm(
                  context,
                  ref,
                  title: 'Delete reminder?',
                  message: _title.text,
                  confirmLabel: 'Delete',
                  destructive: true,
                )) {
                  await ref
                      .read(reminderRepositoryProvider)
                      .deleteCustom(widget.reminderId!);
                  if (context.mounted) context.pop();
                }
              },
            ),
          HeaderTextButton(
            label: 'Save',
            onPressed: _loaded ? _save : null,
            busy: false,
          ),
        ],
      ),
      body: !_loaded
          ? const LoadingView()
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                children: [
                  TextFormField(
                    controller: _title,
                    autofocus: widget.reminderId == null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'What to remind',
                      hintText: 'Renew JioAirFiber plan',
                    ),
                    validator: (s) =>
                        (s ?? '').trim().isEmpty ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 12),
                  DateField(
                    label: 'Date',
                    value: _date,
                    onChanged: (d) => setState(() => _date = d ?? _date),
                  ),
                  const SizedBox(height: 12),
                  TimeField(
                    label: 'Time',
                    minutes: _minutes,
                    onChanged: (m) => setState(() => _minutes = m),
                  ),
                  const SizedBox(height: 12),
                  SelectField<CustomReminderRepeat>(
                    label: 'Repeat',
                    icon: Icons.repeat,
                    value: _repeat,
                    options: CustomReminderRepeat.values,
                    optionLabel: (r) => r.label,
                    onChanged: (r) => setState(() => _repeat = r),
                  ),
                  const SizedBox(height: 12),
                  PickerField(
                    label: 'Connection (optional)',
                    icon: Icons.link,
                    value: v?.title ?? 'None',
                    onClear: _connectionId == null
                        ? null
                        : () => setState(() => _connectionId = null),
                    onTap: () async {
                      final c = await pickConnection(context, ref);
                      if (c != null) setState(() => _connectionId = c.id);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notes,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Notification text (optional)',
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enabled'),
                    value: _enabled,
                    onChanged: (x) => setState(() => _enabled = x),
                  ),
                ],
              ),
            ),
    );
  }
}
