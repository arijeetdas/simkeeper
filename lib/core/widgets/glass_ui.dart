import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/providers/providers.dart';
import '../utilities/local_date.dart';
import 'common.dart';

/// Whether glass effects should be used. Off when the user turns on
/// "Reduce transparency" in Settings or the OS high-contrast setting is on;
/// every helper below then falls back to an opaque Material widget.
bool useGlass(BuildContext context, WidgetRef ref) {
  final reduce = ref.watch(
    settingsProvider.select((s) => s.reduceTransparency),
  );
  return !reduce && !MediaQuery.highContrastOf(context);
}

/// Same as [useGlass] for places that only have a [BuildContext]
/// (callbacks, async helpers).
bool useGlassOf(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  final reduce = container.read(settingsProvider).reduceTransparency;
  return !reduce && !MediaQuery.highContrastOf(context);
}

// ===================================================================
// Header (app bar) controls
// ===================================================================

/// Round glass icon button used for every app-bar action.
class HeaderIconButton extends ConsumerWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badgeCount = 0,
    this.prominent = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Shows a small count badge (e.g. number of active filters).
  final int badgeCount;

  /// Filled with the accent colour (for the primary action, e.g. Add).
  final bool prominent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final fg = prominent ? scheme.onPrimary : scheme.onSurface;
    Widget button;
    if (!useGlass(context, ref)) {
      // Explicit icon colours: inside an app bar the icons would otherwise
      // pick up the bar's icon colour instead of contrasting with the fill.
      button = prominent
          ? IconButton.filled(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon, color: scheme.onPrimary),
            )
          : IconButton.filledTonal(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon, color: scheme.onSecondaryContainer),
            );
    } else {
      button = Tooltip(
        message: tooltip,
        child: GlassIconButton(
          icon: Icon(icon, size: 21, color: fg),
          onPressed: onPressed,
          size: 42,
          useOwnLayer: true,
          semanticLabel: tooltip,
          style: prominent
              ? GlassButtonStyle.prominent
              : GlassButtonStyle.filled,
          tintColor: prominent ? scheme.primary : null,
        ),
      );
    }
    if (badgeCount > 0) {
      button = Badge(
        label: Text('$badgeCount'),
        offset: const Offset(-2, 2),
        child: button,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: button,
    );
  }
}

/// Glass capsule with a text label (e.g. "Save" on forms).
class HeaderTextButton extends ConsumerWidget {
  const HeaderTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !busy;
    if (!useGlass(context, ref)) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          onPressed: enabled ? onPressed : null,
          child: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(label),
        ),
      );
    }
    final width = (label.length * 9.0 + 36).clamp(72.0, 160.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: GlassButton.custom(
          onTap: enabled ? onPressed! : () {},
          enabled: enabled,
          width: width,
          height: 40,
          useOwnLayer: true,
          shape: const LiquidRoundedSuperellipse(borderRadius: 20),
          style: GlassButtonStyle.prominent,
          tintColor: scheme.primary,
          child: busy
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: scheme.onPrimary,
                  ),
                )
              : Text(
                  label,
                  style: TextStyle(
                    color: enabled ? scheme.onPrimary : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Full-width (or fixed-width) glass capsule button for sheet actions such
/// as "Apply". [prominent] fills it with the accent colour.
class GlassWideButton extends ConsumerWidget {
  const GlassWideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.prominent = true,
    this.width,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool prominent;

  /// Null = as wide as the parent allows.
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;
    final fg = prominent ? scheme.onPrimary : scheme.onSurface;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: enabled ? fg : scheme.onSurfaceVariant),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: enabled ? fg : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
    if (!useGlass(context, ref)) {
      final style = ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(width ?? 64, height)),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      );
      return SizedBox(
        width: width ?? double.infinity,
        child: prominent
            ? FilledButton(style: style, onPressed: onPressed, child: content)
            : FilledButton.tonal(
                style: style,
                onPressed: onPressed,
                child: content,
              ),
      );
    }
    return LayoutBuilder(
      builder: (context, c) => Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: GlassButton.custom(
          onTap: enabled ? onPressed! : () {},
          enabled: enabled,
          width: width ?? c.maxWidth,
          height: height,
          useOwnLayer: true,
          shape: LiquidRoundedSuperellipse(borderRadius: height / 2),
          style: prominent
              ? GlassButtonStyle.prominent
              : GlassButtonStyle.filled,
          tintColor: prominent ? scheme.primary : null,
          child: content,
        ),
      ),
    );
  }
}

/// One entry of a [HeaderMenu].
class MenuAction {
  const MenuAction(
    this.label,
    this.icon,
    this.onTap, {
    this.destructive = false,
    this.subtitle,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;
  final String? subtitle;
}

/// Glass pull-down "more" menu for overflow actions.
class HeaderMenu extends ConsumerWidget {
  const HeaderMenu({
    super.key,
    required this.actions,
    this.icon = Icons.more_horiz,
    this.tooltip = 'More actions',
  });

  final List<MenuAction> actions;
  final IconData icon;
  final String tooltip;

  static const _menuWidth = 250.0;

  /// Lines an option's label needs at the menu's width. The glass menu sizes
  /// itself from each item's line count, so this must match what is drawn.
  static int _linesFor(BuildContext context, String label) {
    final p = TextPainter(
      text: TextSpan(text: label, style: const TextStyle(fontSize: 17)),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 4,
    )..layout(maxWidth: _menuWidth - 84); // padding, icon and gap
    return p.computeLineMetrics().length.clamp(1, 4);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    if (!useGlass(context, ref)) {
      // Material 3 Expressive: a tonal header button opening a rounded menu.
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: MenuAnchor(
          alignmentOffset: const Offset(0, 6),
          builder: (context, controller, _) => IconButton.filledTonal(
            tooltip: tooltip,
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
            icon: Icon(icon, color: scheme.onSecondaryContainer),
          ),
          menuChildren: [
            for (final a in actions)
              MenuItemButton(
                leadingIcon: Icon(
                  a.icon,
                  color: a.destructive ? scheme.error : scheme.onSurfaceVariant,
                ),
                onPressed: a.onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        a.label,
                        style: TextStyle(
                          color: a.destructive
                              ? scheme.error
                              : scheme.onSurface,
                        ),
                      ),
                      if (a.subtitle != null)
                        Text(
                          a.subtitle!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: GlassPullDownButton(
        icon: Icon(icon, size: 21, color: scheme.onSurface),
        semanticLabel: tooltip,
        menuSemanticLabel: tooltip,
        buttonWidth: 42,
        buttonHeight: 42,
        // Fixed width; a long option wraps onto more lines instead.
        menuWidth: _menuWidth,
        items: [
          for (final a in actions)
            GlassMenuItem(
              title: a.label,
              maxLines: _linesFor(context, a.label),
              subtitle: a.subtitle,
              icon: Icon(a.icon),
              isDestructive: a.destructive,
              onTap: a.onTap,
            ),
        ],
      ),
    );
  }
}

/// Glass back button shown in the leading slot of every pushed screen.
class GlassBackButton extends StatelessWidget {
  const GlassBackButton({super.key});

  @override
  Widget build(BuildContext context) => HeaderIconButton(
    icon: Platform.isIOS
        ? Icons.arrow_back_ios_new_rounded
        : Icons.arrow_back_rounded,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => Navigator.of(context).maybePop(),
  );
}

/// App bar for pushed screens: page-coloured, glass back button, glass
/// actions. Use [HeaderIconButton], [HeaderTextButton] and [HeaderMenu] in
/// [actions].
class GAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GAppBar({super.key, this.title, this.actions = const [], this.bottom});

  final Widget? title;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(64 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return AppBar(
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      leadingWidth: canPop ? 60 : null,
      leading: canPop
          ? const Padding(
              padding: EdgeInsets.only(left: 10),
              child: Center(child: GlassBackButton()),
            )
          : null,
      title: title,
      actions: [
        // Glass header buttons share one backdrop capture instead of one
        // each (same look, much less GPU work per frame).
        if (actions.isNotEmpty && useGlassOf(context))
          GlassBackdropGroup(
            child: Row(mainAxisSize: MainAxisSize.min, children: actions),
          )
        else
          ...actions,
        const SizedBox(width: 10),
      ],
      bottom: bottom,
    );
  }
}

// ===================================================================
// Floating / hero surfaces
// ===================================================================

/// Floating action button: a refractive glass button, or a Material FAB.
class AppFab extends ConsumerWidget {
  const AppFab({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    if (!useGlass(context, ref)) {
      return FloatingActionButton(
        // Several tab pages stay alive in the shell; a shared default hero
        // tag would clash during route transitions.
        heroTag: null,
        tooltip: tooltip,
        onPressed: onPressed,
        child: Icon(icon),
      );
    }
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: GlassButton(
          icon: Icon(icon, color: scheme.onPrimary),
          onTap: onPressed,
          width: 60,
          height: 60,
          iconSize: 26,
          style: GlassButtonStyle.prominent,
          tintColor: scheme.primary,
          useOwnLayer: true,
        ),
      ),
    );
  }
}

/// Highlight card for summaries: glass over a colourful wash, or a filled
/// Material card when transparency is reduced.
class HeroCard extends ConsumerWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    if (!useGlass(context, ref)) {
      return Card(
        color: scheme.primaryContainer,
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: scheme.onPrimaryContainer),
            child: IconTheme.merge(
              data: IconThemeData(color: scheme.onPrimaryContainer),
              child: child,
            ),
          ),
        ),
      );
    }
    return GlassContainer.card(
      padding: padding,
      useOwnLayer: true,
      quality: GlassQuality.standard,
      shape: const LiquidRoundedSuperellipse(borderRadius: 26),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: IconTheme.merge(
          data: const IconThemeData(color: Colors.white),
          child: child,
        ),
      ),
    );
  }
}

// ===================================================================
// Popups
// ===================================================================

/// Confirmation dialog. Returns true when the user confirms.
Future<bool> confirm(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final result = await showAppDialog<bool>(
    context,
    title: title,
    message: message,
    icon: destructive ? Icons.delete_outline_rounded : null,
    actions: [
      DialogAction('Cancel', (pop) => pop(false)),
      DialogAction(
        confirmLabel,
        (pop) => pop(true),
        primary: !destructive,
        destructive: destructive,
      ),
    ],
  );
  return result ?? false;
}

/// A dialog button; [onPressed] receives a `pop` function for the result.
class DialogAction<T> {
  const DialogAction(
    this.label,
    this.onPressed, {
    this.primary = false,
    this.destructive = false,
  });

  final String label;
  final void Function(void Function([T? result]) pop)? onPressed;
  final bool primary;
  final bool destructive;
}

/// Glass alert dialog (Material fallback) with optional custom [content].
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required String title,
  String? message,
  Widget? content,
  required List<DialogAction<T>> actions,
  bool barrierDismissible = true,
  IconData? icon,
}) {
  if (!useGlassOf(context)) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => _ExpressiveDialog<T>(
        title: title,
        message: message,
        content: content,
        actions: actions,
        icon: icon,
      ),
    );
  }
  final navigator = Navigator.of(context, rootNavigator: true);
  void pop([T? r]) => navigator.pop(r);
  return GlassDialog.show<T>(
    context: context,
    title: title,
    message: content == null ? message : null,
    content: content == null
        ? null
        : Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (message != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(message, textAlign: TextAlign.center),
                  ),
                content,
              ],
            ),
          ),
    barrierDismissible: barrierDismissible,
    actions: [
      for (final a in actions)
        GlassDialogAction(
          label: a.label,
          isPrimary: a.primary,
          isDestructive: a.destructive,
          onPressed: a.onPressed == null ? null : () => a.onPressed!(pop),
        ),
    ],
  );
}

/// Material 3 Expressive dialog: 28 px corners on a high surface container,
/// an optional icon above a large headline, supporting text, and pill
/// buttons (filled for the main action, error-filled for destructive ones).
class _ExpressiveDialog<T> extends StatelessWidget {
  const _ExpressiveDialog({
    required this.title,
    required this.actions,
    this.message,
    this.content,
    this.icon,
  });

  final String title;
  final String? message;
  final Widget? content;
  final List<DialogAction<T>> actions;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    void pop([T? r]) => Navigator.of(context).pop(r);
    final destructive = actions.any((a) => a.destructive);
    const pill = StadiumBorder();
    const minSize = Size(64, 44);
    return Dialog(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: icon == null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 28,
                  color: destructive ? scheme.error : scheme.secondary,
                ),
                const SizedBox(height: 16),
              ],
              Text(
                title,
                textAlign: icon == null ? TextAlign.start : TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              if (message != null || content != null)
                const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message != null)
                        Text(
                          message!,
                          textAlign: icon == null
                              ? TextAlign.start
                              : TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      if (message != null && content != null)
                        const SizedBox(height: 12),
                      ?content,
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final a in actions)
                      if (a.destructive)
                        FilledButton(
                          style: FilledButton.styleFrom(
                            shape: pill,
                            minimumSize: minSize,
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                          ),
                          onPressed: a.onPressed == null
                              ? null
                              : () => a.onPressed!(pop),
                          child: Text(a.label),
                        )
                      else if (a.primary)
                        FilledButton(
                          style: FilledButton.styleFrom(
                            shape: pill,
                            minimumSize: minSize,
                          ),
                          onPressed: a.onPressed == null
                              ? null
                              : () => a.onPressed!(pop),
                          child: Text(a.label),
                        )
                      else
                        TextButton(
                          style: TextButton.styleFrom(
                            shape: pill,
                            minimumSize: minSize,
                          ),
                          onPressed: a.onPressed == null
                              ? null
                              : () => a.onPressed!(pop),
                          child: Text(a.label),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for one line of text in a glass dialog. Returns null on cancel.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  String? message,
  String? label,
  String? hint,
  String initial = '',
  String confirmLabel = 'Save',
  bool obscure = false,
  TextInputType? keyboardType,
}) {
  final controller = TextEditingController(text: initial);
  return showAppDialog<String>(
    context,
    title: title,
    message: message,
    content: TextField(
      controller: controller,
      autofocus: true,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, hintText: hint),
    ),
    actions: [
      DialogAction('Cancel', (pop) => pop()),
      DialogAction(confirmLabel, (pop) => pop(controller.text), primary: true),
    ],
  );
}

/// Bottom sheet for pickers, filters and action lists: a Liquid Glass
/// sheet (Material sheet as the fallback).
Future<T?> showAppSheet<T>(
  BuildContext context,
  WidgetRef ref, {
  required WidgetBuilder builder,
  bool tall = false,
  bool clearGlass = false,
}) {
  if (!useGlass(context, ref)) {
    return showModalBottomSheet<T>(
      context: context,
      // Above the whole app, so the floating navigation bar never covers it.
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => tall
          ? SizedBox(
              height: MediaQuery.sizeOf(ctx).height * 0.85,
              child: builder(ctx),
            )
          : builder(ctx),
    );
  }
  final scheme = Theme.of(context).colorScheme;
  return GlassModalSheet.show<T>(
    context: context,
    useRootNavigator: true,
    detents: tall
        ? const {GlassSheetDetent.large}
        : const {GlassSheetDetent.fitted},
    initialState: tall ? GlassSheetState.full : GlassSheetState.half,
    // Glass while moving; settles to a frosted, readable surface.
    // [clearGlass] keeps more of the glass visible for sheets whose
    // content sits on its own tiles (e.g. the filter sheet).
    expandedColor: scheme.surfaceContainerLow.withValues(
      alpha: clearGlass ? 0.72 : 0.94,
    ),
    expandedDarkColor: scheme.surfaceContainerLow.withValues(
      alpha: clearGlass ? 0.74 : 0.94,
    ),
    builder: (ctx) => InheritedGlassSurfaceStyle(
      surfaceStyle: clearGlass
          ? GlassSurfaceStyle.glass
          : GlassSurfaceStyle.solid,
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(top: false, child: builder(ctx)),
      ),
    ),
  );
}

/// Glass calendar date picker (Material fallback).
Future<LocalDate?> pickDate(
  BuildContext context, {
  LocalDate? initial,
  LocalDate? first,
  LocalDate? last,
  String title = 'Select date',
}) async {
  final today = LocalDate.today();
  final min = first ?? LocalDate(2000, 1, 1);
  final max = last ?? LocalDate(today.year + 15, 12, 31);
  var start = initial ?? today;
  if (start.isBefore(min)) start = min;
  if (start.isAfter(max)) start = max;
  if (!useGlassOf(context)) {
    final picked = await showDatePicker(
      context: context,
      initialDate: start.toLocalDateTime(),
      firstDate: min.toLocalDateTime(),
      lastDate: max.toLocalDateTime(),
    );
    return picked == null ? null : LocalDate.fromDateTime(picked);
  }
  final picked = await showGlassDatePicker(
    context: context,
    initialDateTime: start.toLocalDateTime(),
    minimumDate: min.toLocalDateTime(),
    maximumDate: DateTime(max.year, max.month, max.day, 23, 59),
    title: title,
    tintColor: Theme.of(context).colorScheme.primary,
  );
  return picked == null ? null : LocalDate.fromDateTime(picked);
}

/// Glass time-of-day wheel (Material fallback). Returns minutes after midnight.
Future<int?> pickMinutes(
  BuildContext context, {
  required int initial,
  String title = 'Select time',
}) async {
  if (!useGlassOf(context)) {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }
  final now = DateTime.now();
  final picked = await showGlassDatePicker(
    context: context,
    mode: GlassDatePickerMode.time,
    style: GlassDatePickerStyle.wheel,
    initialDateTime: DateTime(
      now.year,
      now.month,
      now.day,
      initial ~/ 60,
      initial % 60,
    ),
    minuteInterval: 1,
    use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    title: title,
    tintColor: Theme.of(context).colorScheme.primary,
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}

/// Floating glass toast (SnackBar fallback).
void showSnack(
  BuildContext context,
  String message, {
  bool error = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  if (!useGlassOf(context)) {
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: error ? TextStyle(color: scheme.onErrorContainer) : null,
          ),
          backgroundColor: error ? scheme.errorContainer : null,
          // Clear of the floating navigation bar on tab pages.
          margin: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            12 + ShellInsets.bottomOf(context),
          ),
          showCloseIcon: actionLabel == null,
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  onPressed: onAction ?? () {},
                ),
        ),
      );
    return;
  }
  GlassToast.show(
    context,
    message: message,
    type: error ? GlassToastType.error : GlassToastType.success,
    position: GlassToastPosition.top,
    duration: Duration(seconds: actionLabel == null ? 3 : 5),
    action: actionLabel == null
        ? null
        : GlassToastAction(label: actionLabel, onPressed: onAction ?? () {}),
  );
}

// ===================================================================
// Option picker (replaces dropdown menus)
// ===================================================================

/// Shows a glass list of [options] and returns the chosen one.
Future<T?> pickOption<T>(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required List<T> options,
  required String Function(T) label,
  T? selected,
  String? Function(T)? subtitle,
  IconData? Function(T)? icon,
}) {
  return showAppSheet<T>(
    context,
    ref,
    tall: options.length > 7,
    builder: (ctx) {
      final list = [
        for (final o in options)
          ListTile(
            leading: icon?.call(o) == null ? null : Icon(icon!(o)),
            title: Text(label(o)),
            subtitle: subtitle?.call(o) == null ? null : Text(subtitle!(o)!),
            trailing: o == selected
                ? Icon(
                    Icons.check_rounded,
                    color: Theme.of(ctx).colorScheme.primary,
                  )
                : null,
            selected: o == selected,
            onTap: () => Navigator.pop(ctx, o),
          ),
      ];
      return Column(
        mainAxisSize: options.length > 7 ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          if (options.length > 7)
            Expanded(child: ListView(children: list))
          else ...[
            ...list,
            const SizedBox(height: 8),
          ],
        ],
      );
    },
  );
}

/// Form field that opens [pickOption] — the glass replacement for a
/// dropdown.
class SelectField<T> extends ConsumerWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.optionLabel,
    required this.onChanged,
    this.icon,
    this.helper,
    this.optionSubtitle,
  });

  final String label;
  final T value;
  final List<T> options;
  final String Function(T) optionLabel;
  final ValueChanged<T> onChanged;
  final IconData? icon;
  final String? helper;
  final String? Function(T)? optionSubtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: '$label: ${optionLabel(value)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          final picked = await pickOption<T>(
            context,
            ref,
            title: label,
            options: options,
            label: optionLabel,
            subtitle: optionSubtitle,
            selected: value,
          );
          if (picked != null) onChanged(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            helperMaxLines: 2,
            prefixIcon: icon == null ? null : Icon(icon),
            suffixIcon: const Icon(Icons.unfold_more_rounded),
          ),
          child: Text(optionLabel(value)),
        ),
      ),
    );
  }
}

/// Search field: a Liquid Glass search bar (Material SearchBar fallback).
class AppSearchField extends ConsumerWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    if (!useGlass(context, ref)) {
      return SearchBar(
        controller: controller,
        hintText: hint,
        leading: const Icon(Icons.search),
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        onChanged: onChanged,
      );
    }
    return GlassSearchBar(
      controller: controller,
      placeholder: hint,
      onChanged: onChanged,
      height: 46,
      useOwnLayer: true,
      textStyle: TextStyle(color: scheme.onSurface, fontSize: 16),
      placeholderStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 16),
      searchIconColor: scheme.onSurfaceVariant,
      selectionControls: Platform.isAndroid
          ? materialTextSelectionHandleControls
          : null,
    );
  }
}

// ===================================================================
// Sheet building blocks (glass and Material 3)
// ===================================================================

/// Space above a sheet's title: the glass sheet draws its drag handle over
/// the content, the Material sheet reserves room for its own.
double sheetTopPadding(BuildContext context) => useGlassOf(context) ? 26 : 4;

/// Space below a sheet's last button so it stays clear of the gesture bar.
double sheetBottomInset(BuildContext context) {
  final view = View.of(context);
  final fromView = view.viewPadding.bottom / view.devicePixelRatio;
  final fromQuery = MediaQuery.viewPaddingOf(context).bottom;
  return 14 + (fromView > fromQuery ? fromView : fromQuery);
}

/// A single-choice option in a sheet: a tinted row with a radio mark on
/// glass, an M3 list item with a selected container on Material.
class SheetOptionRow extends ConsumerWidget {
  const SheetOptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final glass = useGlass(context, ref);
    final trailing = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (count != null)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              '$count',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            size: 22,
            color: selected ? scheme.primary : scheme.outline,
          ),
        ),
      ],
    );
    if (!glass) {
      // Material 3: full-width list item, selected one on a container.
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: ListTile(
          selected: selected,
          selectedTileColor: scheme.secondaryContainer,
          selectedColor: scheme.onSecondaryContainer,
          shape: const StadiumBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: leading,
          title: Text(label),
          trailing: trailing,
          onTap: onTap,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 10)],
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// On/off row for sheets: a glass switch on glass, an M3 switch otherwise.
class SheetSwitchRow extends ConsumerWidget {
  const SheetSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final glass = useGlass(context, ref);
    return Semantics(
      toggled: value,
      label: title,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.bodyLarge),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (glass)
                GlassSwitch(
                  value: value,
                  onChanged: onChanged,
                  activeColor: scheme.primary,
                  semanticLabel: title,
                )
              else
                Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
