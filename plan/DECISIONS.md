# Decisions log

The agent appends one line per decision the plan did not cover, and one line per native config edit.

Pre-made decisions already baked into the plan:
- "Turn off reminders" on a notification disables all four reminder types (not just the one tapped).
- Disconnecting Google Calendar deletes the "Full Stop" calendar from the user's Google account (with a confirmation dialog).
- Both "start" and "end" go through the same Confirm Date screen (date defaults to today, picker optional).
- Notification time is fixed at 09:00 local.
- Estimated events in Google Calendar cover the next 3 cycles.
- Scope `calendar.app.created` is used instead of the broad `calendar` scope.
