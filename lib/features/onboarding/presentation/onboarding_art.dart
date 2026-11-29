import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';

/// Illustrations for the onboarding pages, drawn with widgets and the
/// bundled artwork so they stay crisp at any size and follow the theme.
/// [t] runs 0→1 repeatedly and drives a gentle float; it stays at 0 when
/// the system asks for reduced motion.

double _float(double t, [double phase = 0, double amount = 6]) =>
    math.sin((t + phase) * 2 * math.pi) * amount;

/// A rounded "glass" tile used across the illustrations.
class _Tile extends StatelessWidget {
  const _Tile({required this.child, this.padding = 12, this.radius = 20});

  final Widget child;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: dark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.92)
            : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.08)
              : scheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: dark ? 0.35 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Tile(
      padding: 10,
      radius: 16,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lays an illustration out on a fixed design canvas and scales it down to
/// the space available, so pieces never overlap or spill on small screens.
class _Canvas extends StatelessWidget {
  const _Canvas({required this.child, this.height = 320});

  static const width = 340.0;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(
      width: width,
      height: height,
      // Decorative (excluded from semantics) and scaled as one picture, so
      // its labels keep their designed size whatever the system font size.
      child: MediaQuery.withNoTextScaling(child: Center(child: child)),
    ),
  );
}

/// Gently floats [child] up and down by a few pixels. Groups are spaced
/// further apart than the float distance, so they never touch.
class _Floating extends StatelessWidget {
  const _Floating({required this.t, required this.child, this.phase = 0});

  final double t;
  final double phase;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Transform.translate(offset: Offset(0, _float(t, phase, 4)), child: child);
}

/// Page 1: phones, SIMs and broadband gathered in one place.
class ConnectionsArt extends StatelessWidget {
  const ConnectionsArt({super.key, required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final series = AppTheme.series(scheme.brightness);
    Widget row(Widget icon, String label, String? sub) => _Tile(
      child: SizedBox(
        width: 158,
        child: Row(
          children: [
            icon,
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (sub != null)
                    Text(
                      sub,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    Widget simIcon(Color c) => Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.sim_card_rounded, color: c, size: 20),
    );
    return _Canvas(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Floating(
            t: t,
            // The artwork is square with the phone in its middle; crop the
            // empty sides so it takes only the phone's width.
            child: SizedBox(
              width: 120,
              height: 200,
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SvgPicture.asset(
                  'assets/icons/devices/android_phone.svg',
                  width: 200,
                  height: 200,
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Floating(
                t: t,
                phase: 0.25,
                child: row(simIcon(series[0]), 'My SIM', '98765 43210'),
              ),
              const SizedBox(height: 16),
              _Floating(
                t: t,
                phase: 0.5,
                child: row(simIcon(series[1]), "Dad's SIM", '91234 56789'),
              ),
              const SizedBox(height: 16),
              _Floating(
                t: t,
                phase: 0.75,
                child: row(
                  SvgPicture.asset(
                    'assets/icons/devices/router.svg',
                    width: 34,
                    height: 34,
                  ),
                  'Home fibre',
                  '300 Mbps',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Page 2: a reminder notification above the validity ring.
class RemindersArt extends StatelessWidget {
  const RemindersArt({super.key, required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Canvas(
      height: 340,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Floating(
            t: t,
            phase: 0.4,
            child: _Tile(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: scheme.tertiaryContainer,
                    child: Icon(
                      Icons.notifications_active_rounded,
                      size: 18,
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Recharge due soon',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Jio · expires Friday',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _Floating(
            t: t,
            child: _Tile(
              radius: 200,
              padding: 14,
              child: SizedBox.square(
                dimension: 160,
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: 0.78,
                    track: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '6',
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                        Text(
                          'days left',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _Floating(
            t: t,
            phase: 0.7,
            child: const _Bubble(
              icon: Icons.event_available_rounded,
              label: 'Valid till 12 Dec',
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
  });

  final double progress;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.08;
    final rect = Offset.zero & size;
    final ring = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(ring, 0, 2 * math.pi, false, base);
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      base..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// Page 3: two pills above a spending summary with a small trend chart.
class SpendingArt extends StatelessWidget {
  const SpendingArt({super.key, required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const bars = [0.45, 0.62, 0.5, 0.74, 0.58, 0.9];
    const months = ['J', 'J', 'A', 'S', 'O', 'N'];
    return _Canvas(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 14,
            children: [
              _Floating(
                t: t,
                phase: 0.3,
                child: const _Bubble(
                  icon: Icons.receipt_long_rounded,
                  label: 'Bill paid',
                ),
              ),
              _Floating(
                t: t,
                phase: 0.6,
                child: const _Bubble(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Paid by Dad',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _Floating(
            t: t,
            child: SizedBox(
              width: 300,
              child: _Tile(
                padding: 18,
                radius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Spent this month',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '₹2,450',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 92,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < bars.length; i++)
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: 72 * bars[i],
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: i == bars.length - 1
                                          ? scheme.primary
                                          : scheme.primary.withValues(
                                              alpha: 0.28,
                                            ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    months[i],
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page 4: privacy shield with its promises listed underneath.
class PrivacyArt extends StatelessWidget {
  const PrivacyArt({super.key, required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Canvas(
      height: 330,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Floating(
            t: t,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [scheme.primary, scheme.tertiary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.35),
                    blurRadius: 36,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Icon(
                Icons.shield_rounded,
                size: 70,
                color: scheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 14,
            children: [
              _Floating(
                t: t,
                phase: 0.25,
                child: const _Bubble(
                  icon: Icons.wifi_off_rounded,
                  label: 'Works offline',
                ),
              ),
              _Floating(
                t: t,
                phase: 0.5,
                child: const _Bubble(
                  icon: Icons.lock_rounded,
                  label: 'Encrypted backups',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Floating(
            t: t,
            phase: 0.75,
            child: const _Bubble(
              icon: Icons.content_paste_rounded,
              label: 'Paste SMS, no inbox access',
            ),
          ),
        ],
      ),
    );
  }
}

/// Page 5: the person card that is about to be created.
class YouArt extends StatelessWidget {
  const YouArt({super.key, required this.t, required this.name});
  final double t;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final initials = name.trim().isEmpty
        ? '?'
        : name
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((w) => w[0])
              .join()
              .toUpperCase();
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: MediaQuery.withNoTextScaling(
        child: Center(
          child: Transform.translate(
            offset: Offset(0, _float(t, 0, 3)),
            child: _Tile(
              padding: 16,
              radius: 24,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primary,
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 180),
                        child: Text(
                          name.trim().isEmpty ? 'Your name' : name.trim(),
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'You · Owner',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
