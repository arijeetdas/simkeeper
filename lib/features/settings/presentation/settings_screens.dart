import 'dart:io';

import 'package:flutter/foundation.dart'
    show LicenseEntry, LicenseParagraph, LicenseRegistry;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/glass_ui.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/visuals.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/providers/providers.dart';
import '../../connections/domain/connection_view.dart';
import '../../countries/data/country_catalogue.dart';
import '../../providers/data/provider_repository.dart';
import '../../providers/presentation/provider_actions.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier).update;
    final country = CountryCatalogue.byIso(s.defaultCountryIso);
    return AppPage(
      title: 'Settings',
      slivers: [
        SliverList.list(
          children: [
            SectionCard(
              title: 'Appearance',
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode),
                      ),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (v) =>
                        set((x) => x.copyWith(themeMode: v.first)),
                  ),
                ),
                if (Platform.isAndroid)
                  SwitchListTile(
                    title: const Text('Use wallpaper colours'),
                    subtitle: const Text('Android 12 and newer'),
                    value: s.useDynamicColor,
                    onChanged: (v) =>
                        set((x) => x.copyWith(useDynamicColor: v)),
                  ),
                ListTile(
                  title: const Text('Accent colour'),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final c in AppTheme.accentChoices)
                          Semantics(
                            button: true,
                            selected: s.accentColor == c,
                            label: 'Accent colour',
                            child: InkResponse(
                              onTap: () => set(
                                (x) => x.copyWith(
                                  accentColor: c,
                                  useDynamicColor: false,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: Color(c),
                                child:
                                    s.accentColor == c &&
                                        !(s.useDynamicColor &&
                                            Platform.isAndroid)
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 18,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Reduce transparency'),
                  subtitle: const Text(
                    'Use solid surfaces instead of Liquid Glass',
                  ),
                  value: s.reduceTransparency,
                  onChanged: (v) =>
                      set((x) => x.copyWith(reduceTransparency: v)),
                ),
              ],
            ),
            SectionCard(
              title: 'Defaults',
              children: [
                ListTile(
                  leading: const Icon(Icons.public),
                  title: const Text('Default country'),
                  subtitle: Text(
                    country == null
                        ? s.defaultCountryIso
                        : '${country.flag} ${country.name}',
                  ),
                  onTap: () async {
                    final c = await pickCountry(context, ref);
                    if (c != null) {
                      set(
                        (x) => x.copyWith(
                          defaultCountryIso: c.iso,
                          defaultCurrency: c.currency,
                        ),
                      );
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Default currency'),
                  subtitle: Text(
                    '${s.defaultCurrency} · used for charts and new records',
                  ),
                  onTap: () async {
                    final c = await pickCurrency(
                      context,
                      ref,
                      s.defaultCurrency,
                    );
                    if (c != null) set((x) => x.copyWith(defaultCurrency: c));
                  },
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.event),
                  title: const Text('Count the recharge day as day 1'),
                  subtitle: Text(
                    s.countRechargeDay
                        ? 'A 28-day pack bought on 1 Jan is valid till 28 Jan (Jio, Airtel, Vi, BSNL)'
                        : 'A 28-day pack bought on 1 Jan is valid till 29 Jan',
                  ),
                  value: s.countRechargeDay,
                  onChanged: (v) => set((x) => x.copyWith(countRechargeDay: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.swap_horiz_rounded),
                  title: const Text('Remember how I enter recharges'),
                  subtitle: Text(
                    s.rememberRechargeEntry
                        ? 'The recharge form opens with the date you used last '
                              '(recharge date or expiry date)'
                        : 'The recharge form always starts with the recharge date',
                  ),
                  value: s.rememberRechargeEntry,
                  onChanged: (v) =>
                      set((x) => x.copyWith(rememberRechargeEntry: v)),
                ),
                ListTile(
                  leading: const Icon(Icons.hourglass_bottom),
                  title: Text(
                    '"Expiring soon" within ${s.expiringSoonDays} days',
                  ),
                  subtitle: Slider(
                    value: s.expiringSoonDays.toDouble(),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    label: '${s.expiringSoonDays}',
                    onChanged: (v) =>
                        set((x) => x.copyWith(expiringSoonDays: v.round())),
                  ),
                ),
              ],
            ),
            SectionCard(
              title: 'Reminders',
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notifications'),
                  subtitle: const Text('Permission, timing, privacy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/notifications'),
                ),
                ListTile(
                  leading: const Icon(Icons.alarm_add_outlined),
                  title: const Text('Custom reminders'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/reminders/custom'),
                ),
              ],
            ),
            SectionCard(
              title: 'Data',
              children: [
                ListTile(
                  leading: const Icon(Icons.settings_backup_restore),
                  title: const Text('Backup and restore'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/backup'),
                ),
                ListTile(
                  leading: const Icon(Icons.bookmarks_outlined),
                  title: const Text('Plan presets'),
                  subtitle: const Text(
                    'Saved plans that fill recharges and bills in one tap',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/plans'),
                ),
                ListTile(
                  leading: const Icon(Icons.cell_tower),
                  title: const Text('Providers and operators'),
                  subtitle: const Text('Add your own, hide unused ones'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/providers'),
                ),
                ListTile(
                  leading: const Icon(Icons.archive_outlined),
                  title: const Text('Archived connections'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/archived'),
                ),
                ListTile(
                  leading: const Icon(Icons.sms_outlined),
                  title: const Text('Import recharge SMS'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/sms-import'),
                ),
              ],
            ),
            SectionCard(
              title: 'About',
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/privacy'),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About SIMKeeper'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/about'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------- notifications

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen>
    with WidgetsBindingObserver {
  NotificationPermission? _permission;
  bool? _exact;
  int? _pending;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Returning from the system settings page.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final n = ref.read(notificationServiceProvider);
    final p = await n.permission();
    final e = await n.canScheduleExact();
    final c = await n.pendingReminderCount();
    if (mounted) {
      setState(() {
        _permission = p;
        _exact = e;
        _pending = c;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier).update;
    final last = ref.watch(reminderSyncProvider);
    final n = ref.read(notificationServiceProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: GAppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          SectionCard(
            children: [
              ListTile(
                leading: Icon(
                  _permission == NotificationPermission.granted
                      ? Icons.notifications_active
                      : Icons.notifications_off,
                  color: _permission == NotificationPermission.granted
                      ? AppTheme.success(scheme)
                      : scheme.error,
                ),
                title: Text(switch (_permission) {
                  NotificationPermission.granted => 'Notifications are allowed',
                  NotificationPermission.denied => 'Notifications are blocked',
                  _ => 'Checking…',
                }),
                subtitle: _permission == NotificationPermission.denied
                    ? const Text(
                        'Allow them so SIMKeeper can remind you. If the prompt does not appear, '
                        'enable notifications for SIMKeeper in the system settings.',
                      )
                    : null,
                trailing: _permission == NotificationPermission.granted
                    ? null
                    : FilledButton(
                        onPressed: () async {
                          await n.requestPermission();
                          await _refresh();
                          ref.read(reminderSyncProvider.notifier).schedule();
                        },
                        child: const Text('Allow'),
                      ),
              ),
              if (Platform.isAndroid)
                SwitchListTile(
                  secondary: const Icon(Icons.timer_outlined),
                  title: const Text('Precise reminder timing'),
                  subtitle: Text(
                    s.preciseReminders && _exact == false
                        ? 'Permission not granted — reminders may arrive a little late'
                        : 'Uses exact alarms. Otherwise Android may delay reminders to save battery.',
                  ),
                  value: s.preciseReminders,
                  onChanged: (v) async {
                    if (v && !(await n.canScheduleExact())) {
                      await n.requestExact();
                    }
                    await set((x) => x.copyWith(preciseReminders: v));
                    await _refresh();
                  },
                ),
            ],
          ),
          SectionCard(
            title: 'Defaults',
            children: [
              ListTile(
                leading: const Icon(Icons.schedule),
                title: const Text('Default reminder time'),
                subtitle: Text(
                  '${Fmt.minutes(s.defaultReminderMinutes)} · for new connections',
                ),
                onTap: () async {
                  final t = await pickMinutes(
                    context,
                    initial: s.defaultReminderMinutes,
                    title: 'Default reminder time',
                  );
                  if (t != null) {
                    await set((x) => x.copyWith(defaultReminderMinutes: t));
                  }
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.visibility_off_outlined),
                title: const Text('Hide numbers on the lock screen'),
                subtitle: const Text(
                  'Shows +91 ••••••3210 instead of the full number',
                ),
                value: s.maskNumbersInNotifications,
                onChanged: (v) =>
                    set((x) => x.copyWith(maskNumbersInNotifications: v)),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.task_alt),
                title: const Text('Confirm saved recharges and payments'),
                value: s.confirmationNotifications,
                onChanged: (v) =>
                    set((x) => x.copyWith(confirmationNotifications: v)),
              ),
            ],
          ),
          SectionCard(
            title: 'Schedule',
            children: [
              ListTile(
                leading: const Icon(Icons.event_note),
                title: Text(
                  _pending == null
                      ? 'Checking…'
                      : '$_pending reminder(s) scheduled',
                ),
                subtitle: Text(
                  last == null
                      ? 'Updated automatically whenever your data changes'
                      : 'Last updated ${Fmt.dateTime(last.at)} · ${last.exact ? 'precise' : 'battery-friendly'} timing',
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.sync),
                        label: const Text('Reschedule now'),
                        onPressed: () async {
                          final r = await ref
                              .read(reminderSyncProvider.notifier)
                              .runNow();
                          await _refresh();
                          if (context.mounted && r != null) {
                            showSnack(
                              context,
                              '${r.scheduled} scheduled, ${r.cancelled} obsolete removed',
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.notification_add_outlined),
                        label: const Text('Send test'),
                        onPressed: () => n.showTest(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'How reminders work: they are scheduled locally and need no internet. '
              '${Platform.isAndroid ? 'They survive restarts. Android may batch them in battery-saving mode, and some '
                        'manufacturers (e.g. Xiaomi, Huawei, Samsung) stop background apps — allow SIMKeeper to run in the '
                        'background if reminders go missing. SIMKeeper also refreshes the schedule twice a day.' : 'iOS keeps the '
                        'soonest 64 notifications per app, so SIMKeeper schedules the nearest reminders and tops them up each '
                        'time you open the app.'}',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- providers

class ProvidersScreen extends ConsumerWidget {
  const ProvidersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list =
        ref.watch(providersListProvider).value ?? const <TelecomProvider>[];
    final repo = ref.read(providerRepositoryProvider);
    final custom = list.where((p) => p.isCustom).toList();
    final byCountry = <String, List<TelecomProvider>>{};
    for (final p in list.where((p) => !p.isCustom)) {
      (byCountry[p.countryIso] ??= []).add(p);
    }
    final countries = byCountry.keys.toList()
      ..sort(
        (a, b) => a == 'IN'
            ? -1
            : b == 'IN'
            ? 1
            : (CountryCatalogue.byIso(a)?.name ?? a).compareTo(
                CountryCatalogue.byIso(b)?.name ?? b,
              ),
      );
    return Scaffold(
      appBar: GAppBar(
        title: const Text('Providers'),
        actions: [
          HeaderIconButton(
            icon: Icons.add_rounded,
            tooltip: 'Add provider',
            prominent: true,
            onPressed: () => editProviderSheet(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              'Bundled providers work offline. Their badges are simple monograms, not official '
              'logos: tap a provider to use its real logo from an image on your phone. '
              'Hidden providers stay on connections that use them.',
            ),
          ),
          if (custom.isNotEmpty) ...[
            const SectionHeader('Your providers'),
            for (final p in custom)
              ListTile(
                leading: ProviderLogo(
                  provider: p,
                  kind: ConnectionKind.mobileSim,
                  size: 36,
                ),
                title: Text(p.name + (p.isArchived ? ' (hidden)' : '')),
                subtitle: Text(
                  '${Country.flagEmoji(p.countryIso)} ${ProviderRepository.kindsOf(p).map((k) => k.tabLabel).join(', ')}',
                ),
                onTap: () => editProviderSheet(context, ref, existing: p),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Logo',
                      icon: const Icon(Icons.image_outlined),
                      onPressed: () => showProviderLogoSheet(context, ref, p),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final logo = p.customLogoPath;
                        final deleted = await repo.deleteCustom(p.id);
                        if (deleted) {
                          await ref.read(fileStorageProvider).delete(logo);
                        }
                        if (context.mounted) {
                          showSnack(
                            context,
                            deleted
                                ? 'Deleted'
                                : 'In use, so it was hidden instead of deleted',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
          ],
          for (final iso in countries) ...[
            SectionHeader(
              '${Country.flagEmoji(iso)} ${CountryCatalogue.byIso(iso)?.name ?? iso}',
            ),
            for (final p in byCountry[iso]!)
              ListTile(
                leading: ProviderLogo(
                  provider: p,
                  kind: ConnectionKind.mobileSim,
                  size: 34,
                ),
                title: Text(p.name),
                subtitle: Text(
                  [
                    ProviderRepository.kindsOf(p)
                        .map((k) => k.tabLabel)
                        .join(', '),
                    if (p.customLogoPath != null) 'Your logo',
                  ].join(' · '),
                ),
                onTap: () => showProviderLogoSheet(context, ref, p),
                trailing: Switch(
                  value: !p.isArchived,
                  onChanged: (v) => repo.setArchived(p.id, !v),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- archived

class ArchivedScreen extends ConsumerWidget {
  const ArchivedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all =
        ref.watch(allConnectionViewsProvider).value ?? const <ConnectionView>[];
    final archived = all.where((v) => v.isArchived).toList();
    return Scaffold(
      appBar: GAppBar(title: const Text('Archived connections')),
      body: archived.isEmpty
          ? const EmptyState(
              icon: Icons.archive_outlined,
              title: 'Nothing archived',
              message: 'Archived connections keep their history but are hidden from lists, totals and reminders.',
            )
          : ListView(
              children: [
                for (final v in archived)
                  ListTile(
                    leading: ProviderLogo(
                      provider: v.provider,
                      kind: v.kind,
                      size: 38,
                    ),
                    title: Text(v.title),
                    subtitle: Text(
                      '${v.identifier} · archived ${v.connection.archivedAt == null ? '' : Fmt.dateTime(v.connection.archivedAt!)}',
                    ),
                    trailing: TextButton(
                      onPressed: () => ref
                          .read(connectionRepositoryProvider)
                          .unarchive(v.id),
                      child: const Text('Restore'),
                    ),
                    onTap: () => context.push('/connection/${v.id}'),
                  ),
              ],
            ),
    );
  }
}

// ------------------------------------------------------------- privacy

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final scheme = Theme.of(context).colorScheme;
    Widget point(IconData i, String t, String d) => ListTile(
      leading: Icon(i, color: scheme.primary),
      title: Text(t),
      subtitle: Text(d),
    );
    return Scaffold(
      appBar: GAppBar(title: const Text('Privacy')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          SectionCard(
            title: 'How SIMKeeper handles your data',
            children: [
              point(
                Icons.phone_android,
                'Stays on this phone',
                'Everything is stored in a private database on this device. There is no account, login, server or cloud sync.',
              ),
              point(
                Icons.wifi_off,
                'Works offline',
                'SIMKeeper does not use the internet. The Android release has no internet permission at all.',
              ),
              point(
                Icons.block,
                'No ads, no analytics',
                'There are no advertising or tracking SDKs.',
              ),
              point(
                Icons.cloud_off,
                'No automatic backup upload',
                'Android cloud backup is turned off for SIMKeeper. Backups are files you create and keep yourself.',
              ),
              point(
                Icons.sms_outlined,
                'No SMS access',
                'SIMKeeper never asks for SMS permission or reads your inbox. You choose which message to share or paste.',
              ),
              point(
                Icons.key_off,
                'No passwords stored',
                'Wi-Fi and account passwords are never requested or stored.',
              ),
            ],
          ),
          SectionCard(
            title: 'SMS import',
            children: [
              SwitchListTile(
                title: const Text('Allow SMS-assisted import'),
                subtitle: const Text(
                  'Turn off to hide the import screen entirely',
                ),
                value: s.smsImportEnabled,
                onChanged: (v) => ref
                    .read(settingsProvider.notifier)
                    .update((x) => x.copyWith(smsImportEnabled: v)),
              ),
              ListTile(
                leading: const Icon(Icons.cleaning_services_outlined),
                title: const Text('Clear SMS import log'),
                subtitle: const Text(
                  'Removes the record of which messages were imported (used to catch duplicates)',
                ),
                onTap: () async {
                  final n = await ref
                      .read(smsImportRepositoryProvider)
                      .clearLog();
                  if (context.mounted) showSnack(context, 'Cleared $n entries');
                },
              ),
            ],
          ),
          SectionCard(
            title: 'Erase',
            children: [
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: scheme.error,
                ),
                title: Text(
                  'Erase all data',
                  style: TextStyle(color: scheme.error),
                ),
                subtitle: const Text(
                  'Deletes every person, device, connection, record and document on this phone',
                ),
                onTap: () async {
                  if (!await confirm(
                    context,
                    ref,
                    title: 'Erase everything?',
                    message:
                        'All SIMKeeper data on this phone will be deleted. Make a backup first if you may need it. '
                        'This cannot be undone.',
                    confirmLabel: 'Erase all',
                    destructive: true,
                  )) {
                    return;
                  }
                  await ref.read(backupServiceProvider).eraseAll();
                  await ref
                      .read(notificationServiceProvider)
                      .cancelAllReminders();
                  if (context.mounted) {
                    showSnack(context, 'All data erased');
                    context.go('/home');
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- about

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget highlight(IconData icon, String title, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: scheme.onPrimaryContainer, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: const GAppBar(),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snap) {
          final info = snap.data;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                children: [
                  // ------------------------------------------------ hero
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.heroGradient(scheme),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: HeroCard(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(26),
                                child: Image.asset(
                                  'assets/icons/app/app_icon.png',
                                  width: 96,
                                  height: 96,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'SIMKeeper',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: useGlass(context, ref)
                                    ? Colors.white
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text('Personal Telecom Management'),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                info == null
                                    ? 'Version …'
                                    : 'Version ${info.version}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Every SIM, broadband line and telecom bill in your household, in one place: who owns it, '
                    'which device it lives in, when it expires or is due, and what it costs.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (icon, label) in const [
                        (Icons.sim_card_outlined, 'SIMs & eSIMs'),
                        (Icons.router_outlined, 'Broadband'),
                        (Icons.people_outline, 'Family'),
                        (Icons.notifications_active_outlined, 'Reminders'),
                        (Icons.insights_rounded, 'Expenses'),
                        (Icons.settings_backup_restore, 'Backups'),
                      ])
                        Chip(avatar: Icon(icon, size: 18), label: Text(label)),
                    ],
                  ),

                  // ------------------------------------------ principles
                  const SectionHeader(
                    'Built around a few promises',
                    padding: EdgeInsets.fromLTRB(4, 24, 4, 8),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          highlight(
                            Icons.wifi_off_rounded,
                            'Works offline',
                            'No account, no server, no internet permission. Everything stays on this phone.',
                          ),
                          highlight(
                            Icons.shield_outlined,
                            'Private by design',
                            'No ads, no analytics, no tracking. The SMS inbox is never read.',
                          ),
                          highlight(
                            Icons.lock_outline_rounded,
                            'Your data, your files',
                            'Backups are files you keep, optionally encrypted with AES-256-GCM.',
                          ),
                          highlight(
                            Icons.blur_on_rounded,
                            'Liquid Glass design',
                            'Glass navigation and controls, with solid surfaces when you turn on Reduce transparency.',
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ----------------------------------------------- links
                  const SectionHeader(
                    'More',
                    padding: EdgeInsets.fromLTRB(4, 24, 4, 8),
                  ),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined),
                          title: const Text('Privacy'),
                          subtitle: const Text('What is stored and where'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/settings/privacy'),
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: const Icon(Icons.description_outlined),
                          title: const Text('Open-source licences'),
                          subtitle: const Text(
                            'Packages SIMKeeper is built with',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/settings/licenses'),
                        ),
                      ],
                    ),
                  ),

                  // ------------------------------------------- notes
                  const SectionHeader(
                    'Notes',
                    padding: EdgeInsets.fromLTRB(4, 24, 4, 8),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Artwork', style: theme.textTheme.titleSmall),
                          const SizedBox(height: 4),
                          Text(
                            'The app icon, device illustrations and provider badges were drawn for SIMKeeper. '
                            'Operator names identify the service only; they are trademarks of their owners and '
                            'SIMKeeper is not affiliated with any operator.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Phone numbers',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Formatting and validation use libphonenumber metadata bundled with the app. '
                            'The operator is never guessed from a number, because numbers can be ported.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Made for Android and iOS',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Licences of every package bundled into the app, grouped per package and
/// searchable. Reads Flutter's [LicenseRegistry] (works offline).
class LicensesScreen extends ConsumerStatefulWidget {
  const LicensesScreen({super.key});

  @override
  ConsumerState<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends ConsumerState<LicensesScreen> {
  late final Future<Map<String, List<LicenseEntry>>> _licenses = _load();
  String _query = '';

  static Future<Map<String, List<LicenseEntry>>> _load() async {
    final out = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final p in entry.packages) {
        (out[p] ??= []).add(entry);
      }
    }
    final sorted = out.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return {for (final k in sorted) k: out[k]!};
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: const GAppBar(title: Text('Open-source licences')),
      body: FutureBuilder<Map<String, List<LicenseEntry>>>(
        future: _licenses,
        builder: (context, snap) {
          if (!snap.hasData) return const LoadingView();
          final all = snap.data!;
          final q = _query.trim().toLowerCase();
          final names = all.keys
              .where((k) => q.isEmpty || k.toLowerCase().contains(q))
              .toList();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: Text(
                        'SIMKeeper is built with Flutter and ${all.length} open-source packages. '
                        'Thank you to everyone who maintains them.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: AppSearchField(
                        hint: 'Search packages',
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    sliver: SliverList.builder(
                      itemCount: names.length,
                      itemBuilder: (context, i) {
                        final name = names[i];
                        final entries = all[name]!;
                        final first = entries.first.paragraphs
                            .map((p) => p.text.trim())
                            .firstWhere((t) => t.isNotEmpty, orElse: () => '');
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  theme.colorScheme.secondaryContainer,
                              child: Text(
                                name.isEmpty ? '?' : name[0].toUpperCase(),
                                style: TextStyle(
                                  color: theme.colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(name),
                            subtitle: Text(
                              '${entries.length} licence${entries.length == 1 ? '' : 's'}'
                              '${first.isEmpty ? '' : ' · ${first.split('\n').first}'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => _LicenseDetail(
                                  name: name,
                                  entries: entries,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LicenseDetail extends StatelessWidget {
  const _LicenseDetail({required this.name, required this.entries});

  final String name;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: GAppBar(title: Text(name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (entries.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Licence ${i + 1} of ${entries.length}',
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    for (final p in entries[i].paragraphs)
                      Padding(
                        padding: EdgeInsets.only(
                          left: p.indent > 0 ? 16.0 * p.indent : 0,
                          bottom: 8,
                        ),
                        child: SelectableText(
                          p.text,
                          textAlign: p.indent == LicenseParagraph.centeredIndent
                              ? TextAlign.center
                              : TextAlign.start,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.45,
                          ),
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
