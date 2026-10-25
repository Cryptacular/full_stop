# 00: Overview and spec (source of truth)

## What we are building

**Full Stop**: a minimalist period tracker. Three screens: Home, Settings, Confirm Date.
Everything is stored on the device. Optional one-way sync of dates to a "Full Stop" Google Calendar.

## Features

### Home screen
- Big number: 
  - If the user is **on their period**: days since the current period started.
  - Otherwise: days since the last period started.
  - If no period has ever been logged: show "–" and the text "No periods logged yet".
- One primary button:
  - Not on period: **"Period started"** -> opens Confirm Date screen (mode: start).
  - On period: **"Period finished"** -> opens Confirm Date screen (mode: end).
- Estimate text: "Next period expected around Fri 14 Nov".
  - If the estimate date is in the past: "Expected 3 days ago".
  - Small caption under it: either "Based on your last 4 cycles" or "Based on a typical 29-day cycle".
  - If no period has ever been logged: "Log your first period to see an estimate".
- A settings button (icon button, top right, tooltip "Settings").

### Confirm Date screen
- Used by Home buttons AND by notification "Start now" buttons.
- Shows a heading ("When did your period start?" or "When did your period finish?"), the selected date in large text (default today), a "Change date" button that opens `showDatePicker`, and a "Confirm" primary button.
- Date limits: never in the future. Start date must be after the previous period's end (or after its start if somehow open). End date must be on or after the open period's start. For the first ever period, allow up to 365 days back.
- Confirm saves, then pops back to Home.

### Settings screen
- **Notifications** section
  - Status line: "Notifications are allowed" / "Notifications are off".
  - If off: button "Allow notifications". It requests OS permission; if still not granted afterwards (user previously denied, or OS will not show the dialog again), open the app's OS notification settings.
  - If on: a quiet text button "Manage in system settings" (opens OS notification settings for this app).
  - Four switches (disabled and greyed while OS permission is off):
    1. 3 days before expected period
    2. On the expected day
    3. 2 days late
    4. 7 days late
  - Re-check permission status when the app returns to foreground.
- **Google Calendar** section
  - Not connected: text "Add your periods to a calendar called Full Stop" and button "Connect Google Calendar".
  - Connected: text "Connected as <email>", a status line ("Synced" / "Sync failed. Will retry on next change"), and button "Disconnect" (shows a confirm dialog: "This removes the Full Stop calendar from your Google account.").
  - If Google client IDs are not configured (placeholder values in `lib/config.dart`), the Connect button shows a snackbar "Google sign-in is not set up yet". The app must still work.

## Notifications (spec)

Delivered at **09:00 local time** on the dates below. Estimated start date = `E` (see Prediction).

| # | Type key          | When       | Buttons                                   |
|---|-------------------|------------|-------------------------------------------|
| 1 | `threeDaysBefore` | E - 3 days | "Start now", "Turn off reminders"         |
| 2 | `dayOf`           | E          | "Start now", "Turn off reminders"         |
| 3 | `twoDaysLate`     | E + 2 days | "Start now", "Turn off reminders"         |
| 4 | `sevenDaysLate`   | E + 7 days | none                                      |
| 5 | `periodFinished`  | S + 3 days | "Period finished", "Turn off reminders"   |

`S` is the start of the period that is currently in progress, so reminder 5
only exists while the user is on their period.

- "Start now" opens the app on the Confirm Date screen (mode: start).
- "Period finished" opens the app on the Confirm Date screen (mode: end).
- "Turn off reminders" sets all five switches to off (works without opening the app).
- Tapping the notification body just opens the app on Home.
- "If they haven't marked it as started yet" is achieved by cancelling and rescheduling ALL notifications every time period data or settings change, and on every app launch/resume. Marking a period as started moves `E` ~a cycle into the future, so the late reminders never fire.
- Only schedule notifications whose time is still in the future.
- Notification text (plain, short, neutral):
  - 1: "Your period may start in 3 days."
  - 2: "Your period may start today."
  - 3: "Your period may be 2 days late. Has it started?"
  - 4: "Your period may be a week late. Open Full Stop to update it."
  - 5: "Your period started 3 days ago. Has it finished?"
  - Title for all: "Full Stop".
- Use inexact scheduling (no exact-alarm permission needed).

## Prediction (spec)

Constants (in `lib/logic/constants.dart`):
```dart
const int defaultCycleLengthDays = 29;   // mean menstrual cycle length ~29 days (Bull et al., 2019, npj Digital Medicine). Human to verify.
const int defaultPeriodLengthDays = 5;   // typical bleeding duration ~4-6 days. Human to verify.
const int minPlausibleCycleDays = 15;
const int maxPlausibleCycleDays = 60;
const int maxCyclesToAverage = 6;
```

Rules:
1. Take all recorded period **start** dates, sorted ascending.
2. Intervals = days between each consecutive pair of starts. Discard intervals outside 15..60 days. Keep only the last 6.
3. If at least 1 interval remains: `cycleLengthDays = round(mean(intervals))`, `cyclesUsed = intervals.length`.
   Otherwise: `cycleLengthDays = 29`, `cyclesUsed = 0`.
4. `nextStart = lastStart + cycleLengthDays`. If there are no records, there is no prediction (return null).
5. `averagePeriodDays`: mean of `(end - start + 1)` for finished periods whose length is 1..14 days, rounded; otherwise 5.

## Data model and storage

```dart
class PeriodRecord { final DateTime start; final DateTime? end; }  // dates are date-only (local midnight)
```
- Stored in `shared_preferences` under key `periods_v1` as a JSON string: `[{"start":"2026-09-01","end":"2026-09-05"}, ...]`, sorted by start ascending.
- The user is **on their period** iff the last record has `end == null`.
- Other keys: `notif_threeDaysBefore`, `notif_dayOf`, `notif_twoDaysLate`, `notif_sevenDaysLate` (bool, default true), `gcal_connected` (bool), `gcal_calendar_id` (string), `gcal_email` (string), `gcal_last_sync_ok` (bool).

## Google Calendar (spec)

- Talk to the Google Calendar REST API (`https://www.googleapis.com/calendar/v3`) with plain `http` calls and a bearer token from `google_sign_in`. No `googleapis` package.
- OAuth scope: `https://www.googleapis.com/auth/calendar.app.created` (least privilege: lets the app create and manage only calendars it created).
- Connect: sign in -> create secondary calendar with `summary: "Full Stop"` -> save its id -> run a sync.
- Sync (called after every period change while connected, and once after connecting): list all events in the Full Stop calendar, delete them, then insert fresh all-day events:
  - each recorded period: title "Period", from start to end inclusive (open period: start through today).
  - next 3 estimated periods: title "Period (estimated)", each `averagePeriodDays` long, starting at `E`, `E + cycle`, `E + 2*cycle`. Skip estimated periods that start before today.
  - All-day events use `start: {date}` and `end: {date}` where `end` is EXCLUSIVE (the day after the last day).
- If the calendar returns 404 (user deleted it), create it again.
- Disconnect: delete the calendar (`DELETE /calendars/{id}`), sign out, clear the `gcal_*` keys.
- Never store access tokens. Ask `google_sign_in` for a fresh one before each sync.
- Sync failures must never crash or block the UI. Set `gcal_last_sync_ok = false` and move on.

## Design (spec)

- Greyscale only. Palette (`lib/theme.dart`):
  - ink `0xFF111111`, grey700 `0xFF555555`, grey500 `0xFF8A8A8A`, grey300 `0xFFD0D0D0`, grey100 `0xFFF2F2F2`, white `0xFFFFFFFF`.
  - Scaffold background: grey100. Cards/surfaces: white. Text: ink, secondary text: grey700.
- Material 3, but set `surfaceTint` to transparent and explicitly theme: `ColorScheme`, `FilledButton`, `OutlinedButton`, `TextButton`, `Switch`, `Dialog`, `DatePicker`, `SnackBar`, `AppBar` so nothing falls back to purple/blue.
- Font: DM Sans, bundled as an asset (see step 1). Single constant `kFontFamily`.
- Sizes: body 18, secondary 16, buttons 20 (w600), screen titles 28, home number 120 (w300).
- Spacing: screen padding 32 on all sides, 24 between groups, 16 within groups.
- Buttons: height 64, full width, border radius 24. Primary = ink fill with white text. Secondary = white fill, grey300 1px outline, ink text.
- No gradients, no shadows, no illustrations.
- Light theme only.

## Architecture

```
lib/
  main.dart                      # init + runApp
  app.dart                       # MaterialApp, navigatorKey, lifecycle hook
  config.dart                    # Google client ID placeholders
  theme.dart
  logic/
    constants.dart
    date_utils.dart              # dateOnly, daysBetween, addDays, formatDate, parse/format ISO
    prediction.dart              # predictNext, averagePeriodDays
    reminder_plan.dart           # pure: which reminders at which times
    calendar_events.dart         # pure: records -> list of all-day event specs
  models/
    period_record.dart
    reminder_type.dart
  state/
    period_store.dart            # ChangeNotifier, owns records, persists
    settings_store.dart          # ChangeNotifier, notification toggles + gcal flags
  services/
    notification_service.dart
    calendar_service.dart
  screens/
    home_screen.dart
    confirm_date_screen.dart
    settings_screen.dart
  widgets/
    big_button.dart              # primary/secondary rounded buttons
test/
  date_utils_test.dart
  prediction_test.dart
  period_store_test.dart
  reminder_plan_test.dart
  calendar_events_test.dart
```

Wiring: `main()` creates `PeriodStore`, `SettingsStore`, `NotificationService`, `CalendarService`, passes them down through constructors (no globals except the `navigatorKey` and the notification background handler). Whenever `PeriodStore` or `SettingsStore` changes, a small coordinator in `app.dart` calls `notificationService.rescheduleAll(...)` and, if connected, `calendarService.sync(...)`.
