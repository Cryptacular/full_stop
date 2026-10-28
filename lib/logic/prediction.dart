import '../models/period_record.dart';
import 'constants.dart';
import 'date_utils.dart';

/// The predicted next period, derived from recorded period starts.
class Prediction {
  final DateTime nextStart;
  final int cycleLengthDays;

  /// How many cycle intervals were averaged (0 means the default was used).
  final int cyclesUsed;

  const Prediction({
    required this.nextStart,
    required this.cycleLengthDays,
    required this.cyclesUsed,
  });

  @override
  String toString() =>
      'Prediction(nextStart: ${toIso(nextStart)}, cycle: $cycleLengthDays, cyclesUsed: $cyclesUsed)';
}

/// Returns null when no period has been recorded, or when the latest one
/// started so long ago (more than [staleCycleFactor] cycles) that its cycle no
/// longer says anything about the user's next period.
Prediction? predictNext(List<PeriodRecord> records, DateTime referenceDay) {
  final starts = records.map((r) => dateOnly(r.start)).toList()..sort();
  if (starts.isEmpty) return null;

  final intervals = <int>[];
  for (var i = 1; i < starts.length; i++) {
    final interval = daysBetween(starts[i - 1], starts[i]);
    if (interval >= minPlausibleCycleDays && interval <= maxPlausibleCycleDays) {
      intervals.add(interval);
    }
  }

  final recent = intervals.length > maxCyclesToAverage
      ? intervals.sublist(intervals.length - maxCyclesToAverage)
      : intervals;

  final int cycleLengthDays;
  if (recent.isEmpty) {
    cycleLengthDays = defaultCycleLengthDays;
  } else {
    final total = recent.fold<int>(0, (sum, value) => sum + value);
    cycleLengthDays = (total / recent.length).round();
  }

  if (daysBetween(starts.last, referenceDay) >
      staleCycleFactor * cycleLengthDays) {
    return null;
  }

  return Prediction(
    nextStart: addDays(starts.last, cycleLengthDays),
    cycleLengthDays: cycleLengthDays,
    cyclesUsed: recent.length,
  );
}

/// The day a period that started on [start] is expected to finish, assuming it
/// lasts as long as the recent average (or [defaultPeriodLengthDays]).
DateTime estimatedEndDate(DateTime start, List<PeriodRecord> records) =>
    addDays(dateOnly(start), averagePeriodDays(records) - 1);

/// Mean length in days of finished periods with a plausible length, rounded.
int averagePeriodDays(List<PeriodRecord> records) {
  final lengths = <int>[];
  for (final record in records) {
    final end = record.end;
    if (end == null) continue;
    final length = daysBetween(record.start, end) + 1;
    if (length >= 1 && length <= 14) lengths.add(length);
  }
  if (lengths.isEmpty) return defaultPeriodLengthDays;
  final total = lengths.fold<int>(0, (sum, value) => sum + value);
  return (total / lengths.length).round();
}
