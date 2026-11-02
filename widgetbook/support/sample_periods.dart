import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/models/period_record.dart';

/// A finished sample period starting [startOffset] days from today and lasting
/// [length] days. Five days is the default period length, so estimates built
/// from a set of these match the app's defaults.
PeriodRecord finishedPeriod(int startOffset, {int length = 5}) => PeriodRecord(
  start: addDays(today(), startOffset),
  end: addDays(today(), startOffset + length - 1),
);

/// A sample period still in progress, starting [startOffset] days from today.
PeriodRecord openPeriod(int startOffset) =>
    PeriodRecord(start: addDays(today(), startOffset));
