import '../models/period_record.dart';
import 'date_utils.dart';
import 'prediction.dart';

/// An all-day calendar event. [lastDay] is inclusive.
class CalendarEventSpec {
  const CalendarEventSpec({
    required this.title,
    required this.firstDay,
    required this.lastDay,
  });

  final String title;
  final DateTime firstDay;
  final DateTime lastDay;

  @override
  String toString() =>
      'CalendarEventSpec($title, ${toIso(firstDay)}..${toIso(lastDay)})';
}

const String recordedTitle = 'Period';
const String estimatedTitle = 'Period (estimated)';
const int estimatedCycles = 3;

/// Turns period records into the all-day events that belong in the calendar.
List<CalendarEventSpec> buildCalendarEvents(
  List<PeriodRecord> records,
  DateTime today,
) {
  final referenceDay = dateOnly(today);
  final events = <CalendarEventSpec>[];

  for (final record in records) {
    final start = dateOnly(record.start);
    final end = record.end == null ? referenceDay : dateOnly(record.end!);
    events.add(
      CalendarEventSpec(
        title: recordedTitle,
        firstDay: start,
        lastDay: end.isBefore(start) ? start : end,
      ),
    );
  }

  final prediction = predictNext(records);
  if (prediction != null) {
    final length = averagePeriodDays(records);
    for (var i = 0; i < estimatedCycles; i++) {
      final start = addDays(
        prediction.nextStart,
        i * prediction.cycleLengthDays,
      );
      if (start.isBefore(referenceDay)) continue;
      events.add(
        CalendarEventSpec(
          title: estimatedTitle,
          firstDay: start,
          lastDay: addDays(start, length - 1),
        ),
      );
    }
  }

  return events;
}
