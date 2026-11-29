import 'dart:io';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common.dart';
import '../../core/widgets/glass_ui.dart';
import '../../core/utilities/local_date.dart';
import '../../features/recharge/domain/expiry_calculator.dart';
import '../../shared/providers/providers.dart';

class _Tab {
  const _Tab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const _tabs = [
  _Tab('Home', Icons.space_dashboard_outlined, Icons.space_dashboard),
  _Tab('Connections', Icons.sim_card_outlined, Icons.sim_card),
  _Tab('People', Icons.people_outline, Icons.people),
  _Tab('Devices', Icons.devices_other_outlined, Icons.devices_other),
  _Tab('Settings', Icons.settings_outlined, Icons.settings),
];

/// Root shell: tab content plus a floating Liquid Glass tab bar (or a solid
/// Material navigation bar when transparency is reduced). Also routes shared
/// SMS text and notification taps, and refreshes "today" / reminders when
/// the app returns to the foreground.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static final _android = Platform.isAndroid;

  final _subs = <StreamSubscription<Object?>>[];
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.read(todayProvider.notifier).refresh();
        _autoRenew();
        ref.read(reminderSyncProvider.notifier).schedule();
      },
    );
    final share = ref.read(shareIntentServiceProvider);
    final notifications = ref.read(notificationServiceProvider);
    _subs
      ..add(share.incoming.listen(_openSms))
      ..add(notifications.taps.listen(_openPayload));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _autoRenew();
      final text = await share.takeInitialText();
      if (text != null) _openSms(text);
      final payload = await notifications.launchPayload();
      if (payload != null) _openPayload(payload);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  /// Records the next period of auto-renewing plans that have run out.
  Future<void> _autoRenew() async {
    try {
      final added = await ref
          .read(rechargeRepositoryProvider)
          .applyAutoRenewals(
            LocalDate.today(),
            ExpiryCalculator(
              countRechargeDay: ref.read(settingsProvider).countRechargeDay,
            ),
          );
      if (added > 0) ref.read(reminderSyncProvider.notifier).schedule();
    } catch (_) {
      // Never block the app on this; it runs again on the next resume.
    }
  }

  void _openSms(String text) {
    if (!mounted) return;
    GoRouter.of(context).push('/sms-import', extra: text);
  }

  void _openPayload(String payload) {
    if (!mounted) return;
    if (payload.startsWith('connection:')) {
      GoRouter.of(context)
          .push('/connection/${payload.substring('connection:'.length)}');
    } else {
      widget.shell.goBranch(0);
    }
  }

  void _select(int i) =>
      widget.shell.goBranch(i, initialLocation: i == widget.shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final glass = useGlass(context, ref);
    final scheme = Theme.of(context).colorScheme;

    if (!glass) {
      // Material 3 Expressive floating navigation bar; content scrolls
      // underneath it, as with the glass bar.
      final bottomSafe = MediaQuery.paddingOf(context).bottom;
      return Scaffold(
        extendBody: true,
        body: ShellInsets(
          bottom: _FloatingNavBar.height + 16 + bottomSafe,
          child: widget.shell,
        ),
        bottomNavigationBar: _FloatingNavBar(
          selectedIndex: widget.shell.currentIndex,
          onSelected: _select,
        ),
      );
    }

    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    // Bar height (64) + its vertical padding (20) + safe area.
    final inset = 84 + bottomSafe;
    return GlassScaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ShellInsets(bottom: inset, child: widget.shell),
      bottomBar: GlassTabBar.bottom(
        selectedIndex: widget.shell.currentIndex,
        onTabSelected: _select,
        // Android: the "native lens" warps the selected tab with a GPU
        // shader that smears and duplicates it on some devices. Without it
        // the selector is the regular liquid glass pill, given a neutral
        // frosted tint (not the wallpaper colour) so it doesn't look
        // see-through. iOS keeps the native lens.
        indicatorLens: _android ? IndicatorLensOptics.disabled : null,
        indicatorColor: _android
            ? (scheme.brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.2)
                  : Colors.black.withValues(alpha: 0.09))
            : null,
        selectedIconColor: scheme.primary,
        selectedLabelColor: scheme.primary,
        unselectedIconColor: scheme.onSurfaceVariant,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelFontSize: 10.5,
        tabs: [
          for (final t in _tabs)
            GlassTab(
              icon: Icon(t.icon),
              activeIcon: Icon(t.selectedIcon),
              label: t.label,
              semanticLabel: t.label,
            ),
        ],
      ),
    );
  }
}

/// Material 3 Expressive floating navigation bar, in the style of Google
/// Chat: a rounded bar floating above the content where the selected tab is
/// a pill showing its icon and label, and the other tabs show their icon.
class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  static const height = 64.0;

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Material(
            color: scheme.surfaceContainer,
            elevation: 3,
            shadowColor: scheme.shadow.withValues(alpha: 0.35),
            surfaceTintColor: Colors.transparent,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      // The selected pill takes the room it needs; the
                      // icon-only tabs share the rest.
                      Flexible(
                        flex: i == selectedIndex ? 0 : 1,
                        child: _FloatingNavItem(
                          tab: _tabs[i],
                          selected: i == selectedIndex,
                          motion: motion,
                          onTap: () => onSelected(i),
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

class _FloatingNavItem extends StatelessWidget {
  const _FloatingNavItem({
    required this.tab,
    required this.selected,
    required this.motion,
    required this.onTap,
  });

  final _Tab tab;
  final bool selected;
  final Duration motion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: Tooltip(
        // Icon-only tabs show their name on long press.
        message: tab.label,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: motion,
            curve: Curves.easeOutCubic,
            height: 48,
            padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 0),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: selected
                  ? scheme.secondaryContainer
                  : scheme.secondaryContainer.withValues(alpha: 0),
            ),
            child: Row(
              // Icon-only tabs centre their icon in the space left over.
              mainAxisSize: selected ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? tab.selectedIcon : tab.icon, color: fg),
                // The label slides out of the pill as it opens, and may
                // shrink (clipped) while the tab narrows back to an icon.
                Flexible(
                  child: AnimatedSize(
                    duration: motion,
                    curve: Curves.easeOutCubic,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(left: 8),
                            // Capped so the other tabs keep room; a long
                            // name or large text size scales down to fit.
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 104),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tab.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: fg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
