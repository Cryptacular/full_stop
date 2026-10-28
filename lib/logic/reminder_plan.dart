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
  ReminderType.fiveDaysLate,
];

/// Days from the estimated start date for each prediction-based reminder.
const Map<ReminderType, int> reminderOffsets = {
  ReminderType.threeDaysBefore: -3,
  ReminderType.dayOf: 0,
  ReminderType.twoDaysLate: 2,
  ReminderType.fiveDaysLate: 5,
};

/// Every reminder fires at 09:00 local time.
const int reminderHour = 9;

/// The reminders that should still be scheduled, earliest first.
List<PlannedReminder> planReminders({
  required Prediction? prediction,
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
