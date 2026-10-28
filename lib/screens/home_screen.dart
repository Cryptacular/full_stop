import 'package:flutter/material.dart';

import '../logic/date_utils.dart';
import '../logic/prediction.dart';
import '../models/period_record.dart';
import '../state/period_store.dart';
import '../theme.dart';
import '../widgets/big_button.dart';
import 'confirm_date_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.periods,
    required this.settingsScreenBuilder,
  });

  final PeriodStore periods;

  /// Builds the settings screen, so this screen stays free of service wiring.
  final WidgetBuilder settingsScreenBuilder;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: periods,
      builder: (context, _) {
        final referenceDay = today();
        final days = periods.daysSinceLastStart(referenceDay);
        final prediction = predictNext(periods.records, referenceDay);
        final onPeriod = periods.isOnPeriod;

        final dayNumber = days == null ? null : days + 1;
        // While no period is in progress there is no current-period section to
        // show, only the estimate of the next one.
        final showCurrentPeriod = days == null || onPeriod;

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(kScreenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'History',
                        icon: const Icon(Icons.history),
                        onPressed: () => _openHistory(context),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Settings',
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: () => _openSettings(context),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showCurrentPeriod) ...[
                              Semantics(
                                label: _dayLabel(dayNumber),
                                excludeSemantics: true,
                                child: Text(
                                  dayNumber == null ? '–' : 'Day $dayNumber',
                                  style: textTheme.displayLarge,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: kSpaceWithinGroup),
                              Text(
                                dayNumber == null
                                    ? _dayLabel(dayNumber)
                                    : 'of your period',
                                style: textTheme.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                              if (onPeriod) ...[
                                const SizedBox(height: kSpaceWithinGroup),
                                Text(
                                  _finishLine(periods.last!.start,
                                      periods.records, referenceDay),
                                  style: textTheme.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              const SizedBox(height: kSpaceBetweenSections),
                            ],
                            Text(
                              _estimateLine(prediction, referenceDay),
                              style: textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                            if (prediction != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _estimateCaption(prediction),
                                style: textTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  BigButton(
                    label: onPeriod ? 'Period finished' : 'Period started',
                    onPressed: () => _openConfirm(
                      context,
                      onPeriod ? ConfirmMode.end : ConfirmMode.start,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: settingsScreenBuilder),
    );
  }

  void _openHistory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryScreen(periods: periods),
      ),
    );
  }

  void _openConfirm(BuildContext context, ConfirmMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConfirmDateScreen(store: periods, mode: mode),
      ),
    );
  }

  String _dayLabel(int? dayNumber) => dayNumber == null
      ? 'No periods logged yet'
      : 'Day $dayNumber of your period';

  String _finishLine(
    DateTime start,
    List<PeriodRecord> records,
    DateTime referenceDay,
  ) {
    final finish = estimatedEndDate(start, records);
    final label = formatShort(finish);
    final remaining = daysBetween(referenceDay, finish);
    if (remaining == 0) return 'Estimated finish today';
    if (remaining < 0) return 'Estimated finish was $label';
    return 'Estimated finish $label';
  }

  String _estimateLine(Prediction? prediction, DateTime referenceDay) {
    if (prediction == null) return 'Log your first period to see an estimate';
    final difference = daysBetween(prediction.nextStart, referenceDay);
    if (difference > 0) return 'Expected ${dayCountLabel(difference)} ago';
    if (difference == 0) return 'Expected today';
    final remaining = dayCountLabel(-difference);
    return 'Next period expected in $remaining '
        '(${formatShortNoBreak(prediction.nextStart)})';
  }

  String _estimateCaption(Prediction prediction) {
    if (prediction.cyclesUsed == 0) {
      return 'Based on a typical ${prediction.cycleLengthDays}-day cycle';
    }
    if (prediction.cyclesUsed == 1) return 'Based on your last cycle';
    return 'Based on your last ${prediction.cyclesUsed} cycles';
  }
}
