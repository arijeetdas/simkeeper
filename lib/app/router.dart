import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/analytics/presentation/analytics_screens.dart';
import '../features/backup/presentation/backup_screen.dart';
import '../features/connections/presentation/connection_detail_screen.dart';
import '../features/connections/presentation/connection_form_screen.dart';
import '../features/connections/presentation/connections_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/devices/presentation/device_screens.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/owners/presentation/owner_screens.dart';
import '../features/payments/presentation/bill_form_screen.dart';
import '../features/payments/presentation/payment_form_screen.dart';
import '../features/plans/presentation/plan_screens.dart';
import '../features/recharge/presentation/recharge_form_screen.dart';
import '../features/reminders/presentation/reminder_screens.dart';
import '../features/settings/presentation/settings_screens.dart';
import '../features/sms_import/presentation/sms_import_screen.dart';
import '../shared/models/enums.dart';
import '../shared/providers/providers.dart';
import 'shell/app_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

ConnectionKind? _kind(String? name) => name == null
    ? null
    : ConnectionKind.values.where((k) => k.name == name).firstOrNull;

/// Five tabs (Home, Connections, People, Devices, Settings); everything
/// else opens full screen above the tab bar.
final routerProvider = Provider<GoRouter>((ref) {
  GoRoute full(String path, Widget Function(GoRouterState s) build) => GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    builder: (context, state) => build(state),
  );

  // First launch: onboarding (ending with "About you") comes before
  // anything else, including shared SMS. Listening instead of watching
  // keeps the router (and the navigation stack) alive.
  final onboarded = ValueNotifier<bool>(
    ref.read(settingsProvider).onboardingComplete,
  );
  ref.listen(
    settingsProvider.select((s) => s.onboardingComplete),
    (_, done) => onboarded.value = done,
  );
  ref.onDispose(onboarded.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/home',
    refreshListenable: onboarded,
    redirect: (context, state) {
      final atWelcome = state.matchedLocation == '/welcome';
      if (!onboarded.value) return atWelcome ? null : '/welcome';
      return atWelcome ? '/home' : null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/connections',
                builder: (_, _) => const ConnectionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/people', builder: (_, _) => const PeopleScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/devices',
                builder: (_, _) => const DevicesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // Connections
      full(
        '/connection/new',
        (s) => ConnectionFormScreen(
          kind: _kind(s.uri.queryParameters['kind']),
          ownerId: s.uri.queryParameters['owner'],
          deviceId: s.uri.queryParameters['device'],
        ),
      ),
      full(
        '/connection/:id',
        (s) => ConnectionDetailScreen(id: s.pathParameters['id']!),
      ),
      full(
        '/connection/:id/edit',
        (s) => ConnectionFormScreen(editId: s.pathParameters['id']),
      ),
      full(
        '/connection/:id/reminders',
        (s) => ConnectionRemindersScreen(connectionId: s.pathParameters['id']!),
      ),
      full(
        '/connection/:id/recharge/new',
        (s) => RechargeFormScreen(
          connectionId: s.pathParameters['id'],
          prefill: s.extra is RechargePrefill
              ? s.extra! as RechargePrefill
              : null,
        ),
      ),
      full(
        '/connection/:id/bill/new',
        (s) => BillFormScreen(connectionId: s.pathParameters['id']),
      ),
      full(
        '/connection/:id/payment/new',
        (s) => PaymentFormScreen(
          connectionId: s.pathParameters['id'],
          billId: s.uri.queryParameters['bill'],
        ),
      ),
      full(
        '/recharge/:id/edit',
        (s) => RechargeFormScreen(rechargeId: s.pathParameters['id']),
      ),
      full(
        '/bill/:id/edit',
        (s) => BillFormScreen(billId: s.pathParameters['id']),
      ),
      full(
        '/payment/:id/edit',
        (s) => PaymentFormScreen(paymentId: s.pathParameters['id']),
      ),

      // People and devices
      full(
        '/owner/new',
        (s) => OwnerFormScreen(asSelf: s.uri.queryParameters['self'] == '1'),
      ),
      full('/owner/:id', (s) => OwnerDetailScreen(id: s.pathParameters['id']!)),
      full(
        '/owner/:id/edit',
        (s) => OwnerFormScreen(editId: s.pathParameters['id']),
      ),
      full('/device/new', (s) => const DeviceFormScreen()),
      full(
        '/device/:id',
        (s) => DeviceDetailScreen(id: s.pathParameters['id']!),
      ),
      full(
        '/device/:id/edit',
        (s) => DeviceFormScreen(editId: s.pathParameters['id']),
      ),

      // Overview screens
      full(
        '/analytics',
        (s) =>
            AnalyticsScreen(connectionId: s.uri.queryParameters['connection']),
      ),
      full('/activity', (s) => const ActivityScreen()),
      full('/upcoming', (s) => const UpcomingScreen()),
      full(
        '/sms-import',
        (s) => SmsImportScreen(
          initialText: s.extra is String ? s.extra! as String : null,
        ),
      ),
      full('/backup', (s) => const BackupScreen()),
      full('/reminders/custom', (s) => const CustomRemindersScreen()),
      full(
        '/reminders/custom/new',
        (s) => CustomReminderFormScreen(
          connectionId: s.uri.queryParameters['connection'],
        ),
      ),
      full(
        '/reminders/custom/:id',
        (s) => CustomReminderFormScreen(reminderId: s.pathParameters['id']),
      ),

      // Settings
      full(
        '/settings/notifications',
        (s) => const NotificationSettingsScreen(),
      ),
      full('/settings/providers', (s) => const ProvidersScreen()),
      full('/settings/plans', (s) => const PlanPresetsScreen()),
      full(
        '/plans/new',
        (s) => PlanPresetFormScreen(
          model: ServiceModel.values
              .where((m) => m.name == s.uri.queryParameters['model'])
              .firstOrNull,
          providerId: s.uri.queryParameters['provider'],
        ),
      ),
      full(
        '/plans/:id/edit',
        (s) => PlanPresetFormScreen(editId: s.pathParameters['id']),
      ),
      full('/settings/archived', (s) => const ArchivedScreen()),
      full('/settings/privacy', (s) => const PrivacyScreen()),
      full('/settings/about', (s) => const AboutScreen()),
      full('/settings/licenses', (s) => const LicensesScreen()),
    ],
  );
});
