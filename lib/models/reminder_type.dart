/// The reminder moments. The enum name is the notification type key.
enum ReminderType {
  threeDaysBefore('notif_threeDaysBefore'),
  dayOf('notif_dayOf'),
  twoDaysLate('notif_twoDaysLate'),
  fiveDaysLate('notif_fiveDaysLate'),
  periodFinished('notif_periodFinished');

  const ReminderType(this.prefKey);

  /// `shared_preferences` key holding the on/off state.
  final String prefKey;
}
