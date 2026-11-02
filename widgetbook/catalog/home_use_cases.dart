import 'package:widgetbook/widgetbook.dart';

import '../support/home_preview.dart';
import '../support/sample_periods.dart';

/// Every data state Home can show, each built from records relative to today.
WidgetbookComponent homeUseCases() => WidgetbookComponent(
  name: 'Home',
  useCases: [
    WidgetbookUseCase(
      name: 'Empty: no periods logged',
      builder: (context) => const HomePreview(records: []),
    ),
    WidgetbookUseCase(
      name: 'On period: day 1',
      builder: (context) => HomePreview(records: [openPeriod(0)]),
    ),
    WidgetbookUseCase(
      name: 'On period: day 4 of a 28-day cycle',
      builder: (context) => HomePreview(
        records: [
          finishedPeriod(-87),
          finishedPeriod(-59),
          finishedPeriod(-31),
          openPeriod(-3),
        ],
      ),
    ),
    WidgetbookUseCase(
      name: 'On period: estimated finish today',
      builder: (context) => HomePreview(
        records: [
          finishedPeriod(-88),
          finishedPeriod(-60),
          finishedPeriod(-32),
          openPeriod(-4),
        ],
      ),
    ),
    WidgetbookUseCase(
      name: 'On period: past the estimated finish',
      builder: (context) => HomePreview(records: [openPeriod(-9)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: next period in 18 days',
      builder: (context) =>
          HomePreview(records: [finishedPeriod(-38), finishedPeriod(-10)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: next period expected today',
      builder: (context) =>
          HomePreview(records: [finishedPeriod(-56), finishedPeriod(-28)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: next period overdue',
      builder: (context) =>
          HomePreview(records: [finishedPeriod(-59), finishedPeriod(-31)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: too old to predict',
      builder: (context) =>
          HomePreview(records: [finishedPeriod(-133), finishedPeriod(-105)]),
    ),
  ],
);
