/// The reminder moments. The enum name is the notification type key.
enum ReminderType {
  threeDaysBefore('notif_threeDaysBefore', '3 days before expected period'),
  dayOf('notif_dayOf', 'On the expected day'),
  twoDaysLate('notif_twoDaysLate', '2 days late'),
  sevenDaysLate('notif_sevenDaysLate', '7 days late'),
  periodFinished('notif_periodFinished', '5 days after my period starts');

  const ReminderType(this.prefKey, this.label);

  /// `shared_preferences` key holding the on/off state.
  final String prefKey;

  /// Text shown on the settings switch.
  final String label;
}
