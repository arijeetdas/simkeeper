import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../shared/models/enums.dart';
import 'glass_ui.dart';

/// Space the floating navigation bar covers at the bottom of tab pages.
/// Provided by the app shell; zero on pushed full-screen routes.
class ShellInsets extends InheritedWidget {
  const ShellInsets({super.key, required this.bottom, required super.child});

  final double bottom;

  static double bottomOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellInsets>()?.bottom ?? 0;

  @override
  bool updateShouldNotify(ShellInsets oldWidget) => oldWidget.bottom != bottom;
}

/// Standard scrolling page: large collapsing title, content slivers and
/// padding that keeps the last item clear of the floating nav bar and FAB.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.fab,
    this.bottom,
    this.onRefresh,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> slivers;
  final List<Widget> actions;
  final Widget? fab;
  final PreferredSizeWidget? bottom;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final inset = ShellInsets.bottomOf(context);
    final scroll = CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: Text(title),
          actions: [
            // Glass header buttons share one backdrop capture (same look,
            // less GPU work per frame).
            if (actions.isNotEmpty && useGlassOf(context))
              GlassBackdropGroup(
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              )
            else
              ...actions,
            const SizedBox(width: 4),
          ],
          bottom: bottom,
        ),
        if (subtitle != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                subtitle!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ...slivers,
        SliverToBoxAdapter(
          child: SizedBox(height: inset + (fab != null ? 88 : 24)),
        ),
      ],
    );
    return Scaffold(
      body: onRefresh == null
          ? scroll
          : RefreshIndicator(onRefresh: onRefresh!, child: scroll),
      floatingActionButton: fab == null
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: inset),
              child: fab,
            ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.padding});

  final String title;
  final Widget? trailing;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(20, 20, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 36,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {super.key, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.error_outline,
    title: 'Something went wrong',
    message: '$error',
    action: onRetry == null
        ? null
        : OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
  );
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(48),
    child: Center(child: CircularProgressIndicator()),
  );
}

/// Coloured status pill with an icon so it isn't colour-only.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.kind, this.dense = false});

  final ConnectionStatus status;
  final ConnectionKind? kind;
  final bool dense;

  static (Color, IconData) styleOf(ConnectionStatus s, ColorScheme scheme) =>
      switch (s) {
        ConnectionStatus.active => (
          AppTheme.success(scheme),
          Icons.check_circle,
        ),
        ConnectionStatus.expiringSoon ||
        ConnectionStatus.dueSoon => (AppTheme.warning(scheme), Icons.schedule),
        ConnectionStatus.expired ||
        ConnectionStatus.overdue => (scheme.error, Icons.error),
        ConnectionStatus.suspended => (
          AppTheme.warning(scheme),
          Icons.pause_circle,
        ),
        ConnectionStatus.deactivated => (scheme.outline, Icons.block),
        ConnectionStatus.pendingActivation => (
          scheme.tertiary,
          Icons.hourglass_top,
        ),
        ConnectionStatus.unknown => (scheme.outline, Icons.help_outline),
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, icon) = styleOf(status, scheme);
    final label = kind == null ? status.label : status.labelFor(kind!);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: dense ? 13 : 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: dense ? 11.5 : 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small pill for secondary facts (e.g. "eSIM", "Excluded").
class TagPill extends StatelessWidget {
  const TagPill(this.text, {super.key, this.icon, this.color});

  final String text;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: c.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: c),
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              color: c,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Filled "Important" pill for a person's important number. Uses the
/// theme's primary container, which follows the wallpaper when wallpaper
/// colours are on.
class ImportantPill extends StatelessWidget {
  const ImportantPill({super.key, this.compact = false});

  /// Smaller version for list rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Important number',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 10,
          vertical: compact ? 2 : 4,
        ),
        decoration: ShapeDecoration(
          color: scheme.primaryContainer,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.verified_user_rounded,
              size: compact ? 12 : 14,
              color: scheme.onPrimaryContainer,
            ),
            SizedBox(width: compact ? 3 : 5),
            Text(
              'Important',
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label / value row used on detail screens.
class InfoRow extends StatelessWidget {
  const InfoRow(
    this.label,
    this.value, {
    super.key,
    this.icon,
    this.trailing,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      leading: icon == null
          ? null
          : Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
      title: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: SelectableText(value, style: theme.textTheme.bodyLarge),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// Card with optional header used to group content on detail screens.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.children,
    this.title,
    this.trailing,
    this.margin,
  });

  final String? title;
  final Widget? trailing;
  final List<Widget> children;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              SectionHeader(
                title!,
                trailing: trailing,
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}
