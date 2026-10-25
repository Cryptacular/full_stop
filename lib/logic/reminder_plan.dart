import '../models/reminder_type.dart';
import 'date_utils.dart';
import 'prediction.dart';

/// A reminder that should be scheduled. [when] is a local date/time.
class PlannedReminder {
  const PlannedReminder({required this.type, required this.when});

  final ReminderType type;
  final DateTime when;

  @override
  String toString() => 'PlannedReminder(${type.name}, ${when.toIso8601String()})';
}

/// Reminders measured from the estimated start date `E`.
const List<ReminderType> predictionReminderTypes = [
  ReminderType.threeDaysBefore,
  ReminderType.dayOf,
  ReminderType.twoDaysLate,
  ReminderType.sevenDaysLate,
];

/// Days from the estimated start date for each prediction-based reminder.
const Map<ReminderType, int> reminderOffsets = {
  ReminderType.threeDaysBefore: -3,
  ReminderType.dayOf: 0,
  ReminderType.twoDaysLate: 2,
  ReminderType.sevenDaysLate: 7,
};

/// The "has your period finished?" reminder fires this many days after the
/// current period started.
const int periodFinishedOffsetDays = 3;

/// Every reminder fires at 09:00 local time.
const int reminderHour = 9;

/// The reminders that should still be scheduled, earliest first.
///
/// [openPeriodStart] is the start of the period in progress, or null when the
/// user is not on their period.
List<PlannedReminder> planReminders({
  required Prediction? prediction,
  required DateTime? openPeriodStart,
  required bool Function(ReminderType) isEnabled,
  required DateTime now,
}) {
  final planned = <PlannedReminder>[];

  if (prediction != null) {
    for (final type in predictionReminderTypes) {
      if (!isEnabled(type)) continue;
      final day = addDays(prediction.nextStart, reminderOffsets[type]!);
      _addIfFuture(planned, type, day, now);
    }
  }

  if (openPeriodStart != null && isEnabled(ReminderType.periodFinished)) {
    final day = addDays(openPeriodStart, periodFinishedOffsetDays);
    _addIfFuture(planned, ReminderType.periodFinished, day, now);
  }

  planned.sort((a, b) => a.when.compareTo(b.when));
  return planned;
}

void _addIfFuture(
  List<PlannedReminder> planned,
  ReminderType type,
  DateTime day,
  DateTime now,
) {
  final when = DateTime(day.year, day.month, day.day, reminderHour);
  if (!when.isAfter(now)) return;
  planned.add(PlannedReminder(type: type, when: when));
}
