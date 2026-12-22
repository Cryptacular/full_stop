// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/screens/home_screen.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

import '../support/home_preview.dart';
import '../support/sample_periods.dart';

/// Every data state Home can show, each built from records relative to today.
/// The use-case names double as the catalog's navigation labels.

@UseCase(name: 'Empty: no periods logged', type: HomeScreen)
Widget homeEmpty(BuildContext context) => const HomePreview(records: []);

@UseCase(name: 'On period: day 1', type: HomeScreen)
Widget homeDay1(BuildContext context) => HomePreview(records: [openPeriod(0)]);

@UseCase(name: 'On period: day 4 of a 28-day cycle', type: HomeScreen)
Widget homeDay4(BuildContext context) => HomePreview(
  records: [
    finishedPeriod(-87),
    finishedPeriod(-59),
    finishedPeriod(-31),
    openPeriod(-3),
  ],
);

@UseCase(name: 'On period: estimated finish today', type: HomeScreen)
Widget homeEstimatedFinishToday(BuildContext context) => HomePreview(
  records: [
    finishedPeriod(-88),
    finishedPeriod(-60),
    finishedPeriod(-32),
    openPeriod(-4),
  ],
);

@UseCase(name: 'On period: past the estimated finish', type: HomeScreen)
Widget homePastEstimatedFinish(BuildContext context) =>
    HomePreview(records: [openPeriod(-9)]);

@UseCase(name: 'Finished: next period in 18 days', type: HomeScreen)
Widget homeNextPeriodIn18Days(BuildContext context) =>
    HomePreview(records: [finishedPeriod(-38), finishedPeriod(-10)]);

@UseCase(name: 'Finished: next period expected today', type: HomeScreen)
Widget homeNextPeriodToday(BuildContext context) =>
    HomePreview(records: [finishedPeriod(-56), finishedPeriod(-28)]);

@UseCase(name: 'Finished: next period overdue', type: HomeScreen)
Widget homeNextPeriodOverdue(BuildContext context) =>
    HomePreview(records: [finishedPeriod(-59), finishedPeriod(-31)]);

@UseCase(name: 'Finished: too old to predict', type: HomeScreen)
Widget homeTooOldToPredict(BuildContext context) =>
    HomePreview(records: [finishedPeriod(-133), finishedPeriod(-105)]);
