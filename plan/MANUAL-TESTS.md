# Manual tests (device or emulator)

The agent cannot run these. Run them on a real Android device or an iOS device
(emulators are fine for most of it, but scheduled delivery and background
actions are more reliable on a real device).

Reminders fire at **09:00 local time**. Nothing in the app schedules a test
notification, so the only way to trigger one quickly is to move the device
clock forward.

## Setup

1. Log a period so there is an estimate. For example: start a period 25 days
   ago and finish it 21 days ago. The estimate `E` is then about 4 days from
   today, so `E - 3` is tomorrow.
2. Go to Settings and allow notifications. All three switches should now be
   usable.
3. To see a reminder sooner than 09:00 tomorrow, set the device date/time to
   the day before the reminder at 08:59, wait for the minute to tick over, or
   set the clock to 08:58 and wait.

## The five reminders

For each row: note the date, then set the device date to that day at 08:59 and
wait for 09:00. `E` is the estimated start date; `S` is the start of the period
that is currently in progress.

| Type | Date | Expected body | Buttons |
|------|------|---------------|---------|
| `threeDaysBefore` | `E - 3` | "Your period may start in 3 days." | "Start now", "Turn off reminders" |
| `dayOf` | `E` | "Your period may start today." | "Start now", "Turn off reminders" |
| `twoDaysLate` | `E + 2` | "Your period may be 2 days late. Has it started?" | "Start now", "Turn off reminders" |
| `fiveDaysLate` | `E + 5` | "Your period may be 5 days late. Open Full Stop to update it." | none |
| `periodFinished` | `S + 5` | "Your period started 5 days ago. Has it finished?" | "Period finished", "Turn off reminders" |

All five use the title "Full Stop". `periodFinished` only exists while a period
is open: log a period start 5 days ago (do not finish it), then set the clock to
that day at 08:59 and wait.

## Buttons

- **Tap the body**: the app opens on Home. Nothing else happens.
- **"Start now"** (types 1-3): the app opens on the Confirm Date screen with
  "When did your period start?" and today's date. Confirming saves the period
  and all reminders move a cycle into the future.
- **"Period finished"** (`periodFinished`): the app opens on the Confirm Date
  screen with "When did your period finish?" and today's date. Confirming ends
  the period; the finished reminder is not rescheduled because no period is open
  any more.
- **"Turn off reminders"** (every type except `fiveDaysLate`), app closed: the
  notification disappears, the app does NOT open, and the next time Settings is
  opened all three switches are off. Re-enabling a switch and reopening the app
  reschedules reminders.
- **"Turn off reminders", app open in the foreground**: same result; the app
  must not open a new screen.

## Other checks

- Deny the permission once, then tap "Allow notifications" again: the OS may not
  show the dialog, so the app should open the system notification settings.
- Revoke notifications in system settings, return to the app: the status line
  turns into "Notifications are off" and the switches are greyed out.
- Change a switch, close the app completely, set the clock to the reminder day:
  only enabled reminders fire.
- Finish a period, then check that no "late" reminders fire for the old
  estimate (all reminders are cancelled and rescheduled on every change).
- Delete a period in History: the confirmation appears, "Cancel" keeps it,
  "Delete" removes it, and it stays gone after reopening the app. While Google
  Calendar is connected, its event disappears from the Full Stop calendar too.
