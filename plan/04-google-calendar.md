# Step 4: Google Calendar

Goal: optional connection that maintains a "Full Stop" calendar with recorded and estimated periods. Fully functional code, but it may only be *tested* by a human once Google Cloud credentials exist (see `HUMAN-TODO.md`). Without credentials the app must still build and run.

## Before writing code

1. Read `~/.pub-cache/hosted/pub.dev/google_sign_in-<version>/README.md` and its `example/`. The API changed significantly between major versions (v7+ uses `GoogleSignIn.instance`, `initialize`, `authenticate`, and an authorization client for scopes). Use whatever the installed version documents.
2. Re-read the **Google Calendar (spec)** and privacy rules in `00-overview.md` and `AGENTS.md`.

## Tasks

1. **`lib/config.dart`**
   ```dart
   const String googleServerClientId = '';  // Web OAuth client ID (needed on Android)
   const String googleIosClientId = '';     // iOS OAuth client ID
   bool get googleConfigured => googleServerClientId.isNotEmpty;
   ```
2. **`lib/logic/calendar_events.dart` (pure, unit-tested)**
   ```dart
   class CalendarEventSpec { final String title; final DateTime firstDay; final DateTime lastDay; /* inclusive */ }
   List<CalendarEventSpec> buildCalendarEvents(List<PeriodRecord> records, DateTime today);
   ```
   - One "Period" event per record (open record: `firstDay = start`, `lastDay = start + averagePeriodDays - 1`, but never before `today`).
   - Up to 3 "Period (estimated)" events using `predictNext` and `averagePeriodDays`, spaced by `cycleLengthDays`, skipping any whose first day is before `today`.
   - Tests in `test/calendar_events_test.dart`: empty records -> empty; one closed record -> 1 recorded + 3 estimated; an open record lasts the average period length; an open record never ends before today; estimated events never start in the past; estimated length equals average period length.
3. **`lib/services/calendar_service.dart`**: the ONLY file allowed to import `package:http`.
   ```dart
   class CalendarService {
     Future<void> connect();                          // sign in, create calendar, save to settings, sync
     Future<void> disconnect();                       // delete calendar, sign out, clear settings
     Future<void> sync(List<PeriodRecord> records);   // no-op if not connected; never throws
   }
   ```
   Details:
   - Needs `SettingsStore` for the flags and calendar id.
   - Scope: `https://www.googleapis.com/auth/calendar.app.created`.
   - Get a fresh access token before each operation via the sign-in library. Never persist tokens.
   - REST calls (JSON, header `Authorization: Bearer <token>`):
     - Create calendar: `POST /calendar/v3/calendars` body `{"summary":"Full Stop"}`.
     - Check calendar exists: `GET /calendar/v3/calendars/{id}`; on 404 create again.
     - List events: `GET /calendar/v3/calendars/{id}/events?maxResults=250&pageToken=...` (loop until no `nextPageToken`).
     - Delete event: `DELETE /calendar/v3/calendars/{id}/events/{eventId}`.
     - Insert event: `POST /calendar/v3/calendars/{id}/events` with `{"summary": title, "start": {"date": "YYYY-MM-DD"}, "end": {"date": "<lastDay + 1 day>"}, "transparency": "transparent"}`.
     - Delete calendar: `DELETE /calendar/v3/calendars/{id}`.
   - Treat any non-2xx as failure (except 404 on delete = fine). On failure in `sync`: set `gcalLastSyncOk = false`; on success set `true`.
   - Do not send anything except: calendar name, event titles ("Period", "Period (estimated)"), and event dates.
   - If `!googleConfigured`, `connect()` must throw a `StateError('not configured')` that the UI turns into the snackbar "Google sign-in is not set up yet".
   - Prevent overlapping syncs (simple `bool _syncing` + `bool _syncAgain` flag; if a sync is requested while one runs, run once more afterwards).
4. **Native config (config only)** from the `google_sign_in` README: iOS `Info.plist` URL scheme and `GIDClientID` entries using placeholders that the human replaces (note in `HUMAN-TODO.md`); Android needs no manifest change in v7+, confirm in README. Record in `DECISIONS.md`.
5. **Wire into the coordinator** (`app.dart`): in `_refresh()` and after any `PeriodStore` change, call `calendarService.sync(periodStore.records)` (fire and forget, do not await in the UI path).
6. **Wire Settings UI** (replace the step 2 placeholders):
   - Connect button -> `calendarService.connect()` with a loading state and error snackbar.
   - Connected state shows the email, a sync status line (`gcalLastSyncOk`), and "Disconnect" with a confirm dialog (text in the spec), then `disconnect()`.
7. **Privacy audit** (do this now and write results to `DECISIONS.md`):
   - `grep -rn "package:http" lib/` -> only `calendar_service.dart`.
   - `grep -rn "Uri.parse\|googleapis.com" lib/` -> only `calendar_service.dart`.
   - Confirm no period date is ever logged with `print`/`debugPrint`.

## Done when

- [x] `flutter analyze` and `flutter test` pass (including `calendar_events_test.dart`)
- [x] App runs with empty client IDs; tapping Connect shows "Google sign-in is not set up yet"
- [x] Privacy audit greps pass
- [x] `HUMAN-TODO.md` lists the Google Cloud steps and where to paste the IDs
