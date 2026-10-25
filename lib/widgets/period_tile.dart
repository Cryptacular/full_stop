import 'package:flutter/material.dart';

import '../logic/date_utils.dart';
import '../models/period_record.dart';
import '../theme.dart';

/// One logged period in the history list: its dates and how long it lasted.
class PeriodTile extends StatelessWidget {
  const PeriodTile({super.key, required this.record, required this.onTap});

  final PeriodRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final end = record.end;
    final dates = end == null
        ? '${formatMedium(record.start)} – ongoing'
        : '${formatMedium(record.start)} – ${formatMedium(end)}';
    final length = record.lengthDays;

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
                        length == null ? 'Ongoing' : dayCountLabel(length),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
