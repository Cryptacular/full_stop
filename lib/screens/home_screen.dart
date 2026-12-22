// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../logic/date_utils.dart';
import '../logic/home_status.dart';
import '../logic/prediction.dart';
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
        final status = homeStatus(periods.records, referenceDay);
        final prediction = predictNext(periods.records, referenceDay);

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
                            ...switch (status) {
                              HomeEmpty() => const [_EmptyPeriodBlock()],
                              HomeCurrentPeriod(
                                :final dayNumber,
                                :final estimatedFinish,
                              ) =>
                                [
                                  _CurrentPeriodBlock(
                                    dayNumber: dayNumber,
                                    estimatedFinish: estimatedFinish,
                                    referenceDay: referenceDay,
                                  ),
                                ],
                              HomeEstimateOnly() => const <Widget>[],
                            },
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
                    label: periods.isOnPeriod
                        ? 'Period finished'
                        : 'Period started',
                    onPressed: () => _openConfirm(
                      context,
                      periods.isOnPeriod ? ConfirmMode.end : ConfirmMode.start,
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
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: settingsScreenBuilder));
  }

  void _openHistory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => HistoryScreen(periods: periods)),
    );
  }

  void _openConfirm(BuildContext context, ConfirmMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConfirmDateScreen(store: periods, mode: mode),
      ),
    );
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

/// Home's empty variation: a dash where the day number would be.
class _EmptyPeriodBlock extends StatelessWidget {
  const _EmptyPeriodBlock();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'No periods logged yet',
          excludeSemantics: true,
          child: Text(
            '–',
            style: textTheme.displayLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: kSpaceWithinGroup),
        Text(
          'No periods logged yet',
          style: textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: kSpaceBetweenSections),
      ],
    );
  }
}

/// Home's current-period variation: shown only while a period is in progress
/// AND still inside its estimated length. A period that has run past the
/// estimate falls back to [HomeEstimateOnly] instead, because "Day 9 of your
/// period" would be a guess rather than information.
class _CurrentPeriodBlock extends StatelessWidget {
  const _CurrentPeriodBlock({
    required this.dayNumber,
    required this.estimatedFinish,
    required this.referenceDay,
  });

  final int dayNumber;
  final DateTime estimatedFinish;
  final DateTime referenceDay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'Day $dayNumber of your period',
          excludeSemantics: true,
          child: Text(
            'Day $dayNumber',
            style: textTheme.displayLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: kSpaceWithinGroup),
        Text(
          'of your period',
          style: textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: kSpaceWithinGroup),
        Text(
          _finishLine,
          style: textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: kSpaceBetweenSections),
      ],
    );
  }

  /// This block is only shown up to the estimated finish day, so the line is
  /// never in the past.
  String get _finishLine {
    if (daysBetween(referenceDay, estimatedFinish) == 0) {
      return 'Estimated finish today';
    }
    return 'Estimated finish ${formatShort(estimatedFinish)}';
  }
}
