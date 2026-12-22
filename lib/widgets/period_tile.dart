// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../logic/history_dates.dart';
import '../models/period_record.dart';
import '../theme.dart';

/// One logged period in the history list: its dates, how long it lasted, and a
/// button to delete it.
class PeriodTile extends StatelessWidget {
  const PeriodTile({
    super.key,
    required this.record,
    required this.displayEnd,
    required this.onTap,
    required this.onDelete,
  });

  final PeriodRecord record;

  /// The end date to show: the recorded one, the estimated finish for an
  /// overdue open period, or null while it is still ongoing.
  final DateTime? displayEnd;

  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dates = historyRangeLabel(record, displayEnd);
    final length = historyLengthLabel(record, displayEnd);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: theme.colorScheme.outline),
        ),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: kSpaceWithinGroup,
              vertical: 14,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dates, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 4),
                      Text(
                        length ?? 'Ongoing',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete period',
                  icon: const Icon(Icons.delete_outline),
                  color: theme.colorScheme.onSurfaceVariant,
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
