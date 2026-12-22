// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/screens/history_screen.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

import '../support/history_preview.dart';
import '../support/sample_periods.dart';

/// Every data state History can show, each built from records relative to
/// today. The use-case names double as the catalog's navigation labels.

@UseCase(name: 'Empty: no periods logged', type: HistoryScreen)
Widget historyEmpty(BuildContext context) => const HistoryPreview(records: []);

@UseCase(name: 'One finished period', type: HistoryScreen)
Widget historyOnePeriod(BuildContext context) =>
    HistoryPreview(records: [finishedPeriod(-10)]);

@UseCase(name: 'Several finished periods, newest first', type: HistoryScreen)
Widget historySeveralPeriods(BuildContext context) => HistoryPreview(
  records: [finishedPeriod(-66), finishedPeriod(-38), finishedPeriod(-10)],
);

@UseCase(name: 'Open period: ongoing', type: HistoryScreen)
Widget historyOngoing(BuildContext context) =>
    HistoryPreview(records: [finishedPeriod(-40), openPeriod(-3)]);

@UseCase(name: 'Open period: past its estimated finish', type: HistoryScreen)
Widget historyOverdueOpenPeriod(BuildContext context) =>
    HistoryPreview(records: [finishedPeriod(-40), openPeriod(-9)]);

@UseCase(name: 'Long list: eight periods', type: HistoryScreen)
Widget historyLongList(BuildContext context) => HistoryPreview(
  records: [
    for (var index = 0; index < 8; index++)
      finishedPeriod(-10 - index * 28, length: 3 + index % 4),
  ],
);
