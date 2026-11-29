import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/formatters.dart';
import '../../../shared/models/enums.dart';

IconData timelineIcon(TimelineEventType t) => switch (t) {
  TimelineEventType.created => Icons.add_circle_outline,
  TimelineEventType.updated ||
  TimelineEventType.notesUpdated => Icons.edit_outlined,
  TimelineEventType.ownerChanged => Icons.swap_horiz,
  TimelineEventType.payerChanged => Icons.account_balance_wallet_outlined,
  TimelineEventType.deviceChanged => Icons.smartphone,
  TimelineEventType.providerChanged => Icons.compare_arrows,
  TimelineEventType.planChanged => Icons.workspace_premium_outlined,
  TimelineEventType.statusChanged => Icons.power_settings_new,
  TimelineEventType.rechargeAdded || TimelineEventType.imported => Icons.bolt,
  TimelineEventType.rechargeUpdated => Icons.edit_calendar_outlined,
  TimelineEventType.rechargeDeleted ||
  TimelineEventType.billDeleted ||
  TimelineEventType.paymentDeleted ||
  TimelineEventType.attachmentRemoved ||
  TimelineEventType.deleted => Icons.delete_outline,
  TimelineEventType.billAdded ||
  TimelineEventType.billUpdated => Icons.receipt_long_outlined,
  TimelineEventType.paymentRecorded ||
  TimelineEventType.paymentUpdated => Icons.payments_outlined,
  TimelineEventType.backupRestored => Icons.settings_backup_restore,
  TimelineEventType.attachmentAdded => Icons.attach_file,
  TimelineEventType.archived => Icons.archive_outlined,
  TimelineEventType.unarchived => Icons.unarchive_outlined,
};

/// One timeline row. [showConnection] adds the connection snapshot line
/// (used in the global activity feed).
class TimelineTile extends StatelessWidget {
  const TimelineTile(
    this.e, {
    super.key,
    this.showConnection = false,
    this.onTap,
    this.isLast = false,
  });

  final TimelineEvent e;
  final bool showConnection;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = <String>[
      if (showConnection && e.connectionSnapshot.isNotEmpty)
        e.connectionSnapshot,
      if (e.previousValue != null || e.newValue != null)
        '${e.previousValue ?? '—'} → ${e.newValue ?? '—'}',
      if (e.amount != null && e.currency != null)
        Fmt.money(e.amount!, e.currency!),
      ?e.detail,
    ];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: scheme.secondaryContainer,
                      child: Icon(
                        timelineIcon(e.type),
                        size: 16,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      for (final l in lines)
                        Text(
                          l,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        Fmt.dateTime(e.occurredAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
