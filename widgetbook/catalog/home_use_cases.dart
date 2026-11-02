import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/models/period_record.dart';
import 'package:widgetbook/widgetbook.dart';

import '../support/home_preview.dart';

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
      builder: (context) => HomePreview(records: [_open(0)]),
    ),
    WidgetbookUseCase(
      name: 'On period: day 4 of a 28-day cycle',
      builder: (context) => HomePreview(
        records: [_finished(-87), _finished(-59), _finished(-31), _open(-3)],
      ),
    ),
    WidgetbookUseCase(
      name: 'On period: estimated finish today',
      builder: (context) => HomePreview(
        records: [_finished(-88), _finished(-60), _finished(-32), _open(-4)],
      ),
    ),
    WidgetbookUseCase(
      name: 'On period: past the estimated finish',
      builder: (context) => HomePreview(records: [_open(-9)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: next period in 18 days',
      builder: (context) =>
          HomePreview(records: [_finished(-38), _finished(-10)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: next period expected today',
      builder: (context) =>
          HomePreview(records: [_finished(-56), _finished(-28)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: next period overdue',
      builder: (context) =>
          HomePreview(records: [_finished(-59), _finished(-31)]),
    ),
    WidgetbookUseCase(
      name: 'Finished: too old to predict',
      builder: (context) =>
          HomePreview(records: [_finished(-133), _finished(-105)]),
    ),
  ],
);

/// A period that has already finished. [startOffset] is in days from today;
/// finished periods last 5 days, so the average period length is 5.
PeriodRecord _finished(int startOffset, {int length = 5}) => PeriodRecord(
  start: addDays(today(), startOffset),
  end: addDays(today(), startOffset + length - 1),
);

/// A period still in progress, starting [startOffset] days from today.
PeriodRecord _open(int startOffset) =>
    PeriodRecord(start: addDays(today(), startOffset));
