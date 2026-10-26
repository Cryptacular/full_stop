import 'reminder_type.dart';

/// The reminders as they appear on the settings screen. One switch turns every
/// reminder in a group on or off.
enum ReminderGroup {
  expectedPeriod('Expected period reminder', [
    ReminderType.threeDaysBefore,
    ReminderType.dayOf,
  ]),
  periodFinished('Period finished reminder', [
    ReminderType.periodFinished,
  ]),
  latePeriod('Late period reminder', [
    ReminderType.twoDaysLate,
    ReminderType.fiveDaysLate,
  ]);

  const ReminderGroup(this.label, this.types);

  /// Text shown on the settings switch.
  final String label;

  /// Reminders turned on and off together by this switch.
  final List<ReminderType> types;
}
