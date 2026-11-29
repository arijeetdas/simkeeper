import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utilities/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/visuals.dart';
import '../../../../shared/models/enums.dart';
import '../../../devices/domain/slot_availability.dart';
import '../../../../shared/providers/providers.dart';
import '../../../reminders/domain/reminder_planner.dart';
import '../../domain/connection_view.dart';

/// List row for a connection: provider badge, number / account, owner and
/// device, status, and the next deadline.
class ConnectionTile extends ConsumerWidget {
  const ConnectionTile(this.view, {super.key, this.showOwner = true});

  final ConnectionView view;
  final bool showOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final v = view;
    final accent = v.connection.colorValue == null
        ? null
        : Color(v.connection.colorValue!);

    final second = <String>[
      if (showOwner) v.ownerName,
      if (v.kind.hasSim) ...[
        v.device?.name ?? 'No device',
        if (v.sim != null) simSlotLabel(v.sim!.simSlot, v.sim!.simForm),
      ] else if (v.device != null)
        v.device!.name,
    ].join(' · ');

    final deadline = v.nextDeadline;
    String? deadlineText;
    Color? deadlineColor;
    if (deadline != null) {
      final days = today.daysUntil(deadline.date);
      final what = switch (deadline.kind) {
        DeadlineKind.validityExpiry => days < 0 ? 'Expired' : 'Expires',
        DeadlineKind.billDue => days < 0 ? 'Was due' : 'Due',
        DeadlineKind.planRenewal => 'Renews',
      };
      deadlineText =
          '$what ${Fmt.relative(deadline.date, today).toLowerCase()} · '
          '${Fmt.dateShort(deadline.date, today: today)}';
      deadlineColor = days < 0
          ? scheme.error
          : days <=
                ref.watch(settingsProvider.select((s) => s.expiringSoonDays))
          ? AppTheme.warning(scheme)
          : scheme.onSurfaceVariant;
    } else if (v.isPrepaid && v.coverage.status == ValidityStatus.unlimited) {
      deadlineText = 'No expiry';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/connection/${v.id}'),
        child: Container(
          decoration: accent == null
              ? null
              : BoxDecoration(
                  border: Border(left: BorderSide(color: accent, width: 4)),
                ),
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProviderLogo(provider: v.provider, kind: v.kind, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            v.title,
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (v.connection.isFavourite) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppTheme.warning(scheme),
                            semanticLabel: 'Favourite',
                          ),
                        ],
                        if (v.connection.isImportant) ...[
                          const SizedBox(width: 6),
                          const ImportantPill(compact: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(v.identifier, style: theme.textTheme.bodyMedium),
                    if (second.isNotEmpty)
                      Text(
                        second,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (deadlineText != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        deadlineText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: deadlineColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusChip(v.status, kind: v.kind, dense: true),
                  const SizedBox(height: 6),
                  CountryBadge(v.connection.countryIso),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
