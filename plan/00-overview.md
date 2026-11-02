# 00: Overview and spec (source of truth)

## What we are building

**Full Stop**: a minimalist period tracker. Five screens: Home, History, Edit Period, Settings, Confirm Date.
Everything is stored on the device. Optional one-way sync of dates to a "Full Stop" Google Calendar.

## Features

### Home screen
- Big number: "Day 4" – the day number since the latest period started, counting
  from 1 on the day it started – with "of your period" on the line under it.
  - Shown only while a period is in progress and its estimated finish has not
    passed. Once the period is finished, or it is still open past its
    estimated finish, the screen shows only the estimate of the next one.
  - If no period has ever been logged: show "–" and the text "No periods logged yet".
- One primary button:
  - Not on period: **"Period started"** -> opens Confirm Date screen (mode: start).
  - On period: **"Period finished"** -> opens Confirm Date screen (mode: end).
- Estimate text: "Next period expected in 4 days (Fri 14 Nov)", using "1 day"
  when only one day is left.
  - If the estimate date is in the past: "Expected 3 days ago".
  - Small caption under it: either "Based on your last 4 cycles" or "Based on a typical 29-day cycle".
  - If no period has ever been logged: "Log your first period to see an estimate".
- While a period is in progress and inside its estimated length, a line under
  the count gives its estimated finish date: "Estimated finish Fri 14 Nov". It
  uses the same small, faint style as the estimate caption. The default is the
  average period length (5 days until enough periods are logged).
  - If that day is today: "Estimated finish today".
  - Once that day has passed, the whole current-period block is hidden.
- A settings button (icon button, top right, tooltip "Settings").
- A History icon button (top right, just left of the settings button, tooltip
  "History") opens the History screen.

### History screen
- Lists every logged period, newest first. Each row shows the dates
  ("14 Oct 2026 – 18 Oct 2026") and the length underneath ("5 days"). An open
  period reads "14 Oct 2026 – ongoing" / "Ongoing" until it runs past its
  estimated finish (the same average length Home uses), after which the row
  shows that estimated finish date and length like a finished period.
- Tapping a row opens the Edit Period screen for that period.
- Each row also has a trash button (tooltip "Delete period") that asks
  "Delete this period?" and only removes the period after the user confirms.
- A "Log a past period" button at the bottom opens the Edit Period screen with
  no dates chosen.
- Empty state: "No periods logged yet."

### Edit Period screen
- Heading "Edit period", or "Log a past period" when adding one.
- Two tappable date fields, Start and End, each opening `showDatePicker`.
- Editing an existing period starts from its recorded dates. An open period's
  end shows "Not set", and the most recent period can be set back to
  "Not finished yet" (clears the end) to correct an accidental "Period finished".
- Logging a new period starts with both fields empty and Save disabled. Picking
  a start date fills the end with a 5-day period (clamped to today), which the
  user can then adjust.
- Date limits: never in the future, end on or after start, no overlap with
  another period, and only the most recent period may be left open. A rejected
  date shows a snackbar and nothing is saved.
- Save updates the record, which also reschedules reminders and the calendar,
  then pops back to History.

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
  - Two switches, one per reminder group (disabled and greyed while OS permission is off):
    1. Expected period reminder
    2. Late period reminder
  - Each switch turns every reminder in its group on or off. The reminders
    themselves are not listed.
  - Re-check permission status when the app returns to foreground.
- **Colour palette** section
  - One tappable row per palette in `lib/models/palette.dart`, each showing the
    palette name, three swatches (background, foreground, accent) and a check
    mark on the current one.
  - Tapping a row applies the theme immediately and stores the choice, so the
    app opens with the same palette next time.
  - Options: Greyscale (default), Cream & teal, Dark grey & orange, Purple,
    Blue, Maroon.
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
| 4 | `fiveDaysLate`    | E + 5 days | none                                      |

- "Start now" opens the app on the Confirm Date screen (mode: start).
- "Turn off reminders" turns every reminder off (works without opening the app).
- Tapping the notification body just opens the app on Home.
- "If they haven't marked it as started yet" is achieved by cancelling and rescheduling ALL notifications every time period data or settings change, and on every app launch/resume. Marking a period as started moves `E` ~a cycle into the future, so the late reminders never fire.
- Only schedule notifications whose time is still in the future.
- Notification text (plain, short, neutral):
  - 1: "Your period may start in 3 days."
  - 2: "Your period may start today."
  - 3: "Your period may be 2 days late. Has it started?"
  - 4: "Your period may be 5 days late. Open Full Stop to update it."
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
const int staleCycleFactor = 3;
```

Rules:
1. Take all recorded period **start** dates, sorted ascending.
2. Intervals = days between each consecutive pair of starts. Discard intervals outside 15..60 days. Keep only the last 6.
3. If at least 1 interval remains: `cycleLengthDays = round(mean(intervals))`, `cyclesUsed = intervals.length`.
   Otherwise: `cycleLengthDays = 29`, `cyclesUsed = 0`.
4. `nextStart = lastStart + cycleLengthDays`. If there are no records, there is no prediction (return null).
   There is also no prediction when more than `3 * cycleLengthDays` have passed
   since `lastStart` (the user has probably stopped logging), so Home, reminders
   and calendar estimates all fall back to the "no data" behaviour.
5. `averagePeriodDays`: mean of `(end - start + 1)` for finished periods whose length is 1..14 days, rounded; otherwise 5.
6. `estimatedEndDate(start, records) = start + averagePeriodDays(records) - 1`: the assumed last day of a period with no recorded end. It feeds Home's "Estimated finish" line and an open period's calendar event.

## Data model and storage

```dart
class PeriodRecord { final DateTime start; final DateTime? end; }  // dates are date-only (local midnight)
```
- Stored in `shared_preferences` under key `periods_v1` as a JSON string: `[{"start":"2026-09-01","end":"2026-09-05"}, ...]`, sorted by start ascending.
- The user is **on their period** iff the last record has `end == null`.
- Other keys: `notif_threeDaysBefore`, `notif_dayOf`, `notif_twoDaysLate`, `notif_fiveDaysLate` (bool, default true), `gcal_connected` (bool), `gcal_calendar_id` (string), `gcal_email` (string), `gcal_last_sync_ok` (bool).

## Google Calendar (spec)

- Talk to the Google Calendar REST API (`https://www.googleapis.com/calendar/v3`) with plain `http` calls and a bearer token from `google_sign_in`. No `googleapis` package.
- OAuth scope: `https://www.googleapis.com/auth/calendar.app.created` (least privilege: lets the app create and manage only calendars it created).
- Connect: sign in -> create secondary calendar with `summary: "Full Stop"` -> save its id -> run a sync.
- Sync (called after every period change while connected, and once after connecting): list all events in the Full Stop calendar, delete them, then insert fresh all-day events:
  - each recorded period: title "Period", from start to end inclusive (open
    period: start through its estimated finish, i.e. `averagePeriodDays` long,
    but never earlier than today).
  - next 3 estimated periods: title "Period (estimated)", each `averagePeriodDays` long, starting at `E`, `E + cycle`, `E + 2*cycle`. Skip estimated periods that start before today.
  - All-day events use `start: {date}` and `end: {date}` where `end` is EXCLUSIVE (the day after the last day).
- If the calendar returns 404 (user deleted it), create it again.
- Disconnect: delete the calendar (`DELETE /calendars/{id}`), sign out, clear the `gcal_*` keys.
- Never store access tokens. Ask `google_sign_in` for a fresh one before each sync.
- Sync failures must never crash or block the UI. Set `gcal_last_sync_ok = false` and move on.

## Design (spec)

- Colours come from the selected palette (`lib/models/palette.dart`), never
  from literals in screens. Every palette is defined by a background, a
  foreground and an accent colour, plus fixed supporting shades (`surface`,
  `muted`, `faint`, `border`, `onAccent`) so every surface stays readable.
  Default: Greyscale (background `0xFFF2F2F2`, surface `0xFFFFFFFF`, text
  `0xFF111111`).
- `buildTheme(palette)` (`lib/theme.dart`) is the only place colours are turned
  into a `ThemeData`; screens read colours from `Theme.of(context)`.
- Material 3, but set `surfaceTint` to transparent and explicitly theme:
  `ColorScheme`, `FilledButton`, `OutlinedButton`, `TextButton`, `Switch`,
  `Dialog`, `DatePicker`, `SnackBar`, `AppBar` so nothing falls back to a
  Material default colour.
- Text contrast inside every palette is at least 7:1 (text on background) and
  4.5:1 (accent with its on-colour, secondary text); `test/theme_test.dart`
  enforces it.
- Font: DM Sans, bundled as an asset (see step 1). Single constant `kFontFamily`.
- Sizes: body 18, secondary 16, buttons 20 (w600), screen titles 28, home number 120 (w300).
- Spacing: screen padding 32 on all sides, 24 between groups, 16 within groups.
- Buttons: height 64, full width, border radius 24. Primary = accent fill with
  `onAccent` text. Secondary = surface fill, border 1px outline, foreground text.
- No gradients, no shadows, no illustrations.
- One palette is dark (Dark grey & orange); the rest are light. The theme's
  brightness always comes from the palette.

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
    palette.dart                 # the colour palettes + paletteById
  state/
    period_store.dart            # ChangeNotifier, owns records, persists
    settings_store.dart          # ChangeNotifier, notification toggles, palette, gcal flags
  services/
    notification_service.dart
    calendar_service.dart
  screens/
    home_screen.dart
    history_screen.dart          # list of logged periods
    edit_period_screen.dart      # adjust dates / log a missed period
    confirm_date_screen.dart
    settings_screen.dart
  widgets/
    big_button.dart              # primary/secondary rounded buttons
    palette_option.dart          # one row in the palette selector
    period_tile.dart             # one period in the history list
    date_field.dart              # tappable date card in the editor
test/
  date_utils_test.dart
  prediction_test.dart
  period_store_test.dart
  reminder_plan_test.dart
  calendar_events_test.dart
  history_screen_test.dart
```

Wiring: `main()` creates `PeriodStore`, `SettingsStore`, `NotificationService`, `CalendarService`, passes them down through constructors (no globals except the `navigatorKey` and the notification background handler). Whenever `PeriodStore` or `SettingsStore` changes, a small coordinator in `app.dart` calls `notificationService.rescheduleAll(...)` and, if connected, `calendarService.sync(...)`.
