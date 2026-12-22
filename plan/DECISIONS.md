# Decisions log

The agent appends one line per decision the plan did not cover, and one line per native config edit.

Pre-made decisions already baked into the plan:
- "Turn off reminders" on a notification disables all four reminder types (not just the one tapped).
- Disconnecting Google Calendar deletes the "Full Stop" calendar from the user's Google account (with a confirmation dialog).
- Both "start" and "end" go through the same Confirm Date screen (date defaults to today, picker optional).
- Notification time is fixed at 09:00 local.
- Estimated events in Google Calendar cover the next 3 cycles.
- Scope `calendar.app.created` is used instead of the broad `calendar` scope.

## Step 1 decisions

- Native edits: `android/app/src/main/AndroidManifest.xml` `android:label` -> "Full Stop"; `ios/Runner/Info.plist` `CFBundleDisplayName` and `CFBundleName` -> "Full Stop".
- Font: downloaded the variable DM Sans TTF (`assets/fonts/DMSans.ttf`, 240 KB) and registered it as the single `DMSans` family; no per-weight files, so weights rely on the variable font / synthesis.
- `kFontFamily` is a non-null `String` because the font downloaded successfully.
- `earliestStartDate()` returns `max(day after previous period end, today - 365 days)`; `earliestEndDate()` returns the open period's start.
- Store load treats a malformed `periods_v1` value as empty data and clears the key instead of crashing.
- Dates are validated in the store (not only in the UI): a start before `earliestStartDate()`, a future date, or an end before the start throws `ArgumentError`.

## Step 2 decisions

- Theme additions for text the spec sizes loosely: `displaySmall` (36, w400) for the Confirm Date date, `bodySmall` (16, grey500) for the estimate caption.
- Estimate line: "Expected today" when the predicted start equals today; caption is "Based on your last cycle" (singular) when `cyclesUsed == 1`.
- `SettingsStore.setGcal` only writes the named flags; `clearGcal` removes all four `gcal_*` keys.
- Settings screen keeps the step-2 placeholder OS-permission state in a `ValueNotifier<bool>(false)`; its notification and Google buttons show a "Coming in step 4" snackbar until steps 3 and 4 wire them.

## Step 3 decisions

- Native edits (all required by the `flutter_local_notifications` README):
  - `android/app/src/main/AndroidManifest.xml`: `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` permissions; `ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver` (boot/intent-filter) and `ActionBroadcastReceiver` receivers. No exact-alarm permission.
  - `android/app/build.gradle.kts`: `isCoreLibraryDesugaringEnabled = true`, `multiDexEnabled = true`, `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`.
  - `ios/Runner/AppDelegate.swift`: `UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate` (plus the `UserNotifications` import it needs), and `FlutterLocalNotificationsPlugin.setPluginRegistrantCallback` inside `didInitializeImplicitFlutterEngine` because the project uses the UIScene lifecycle.
  - Added `android/app/src/main/res/drawable/ic_notification.xml` (a greyscale ring) and `res/raw/keep.xml`. The README says the Android icon must be a `drawable` resource; `@mipmap/ic_launcher` (suggested by the plan) is validated with `getIdentifier(name, "drawable", ...)` and would be rejected, so the icon is a real drawable.
- Notification ids are `ReminderType.index + 1` (1..4), payload is the type name, channel id `reminders`, iOS category id `reminders`.
- Time zone data uses `package:timezone/data/latest.dart`; if `flutter_timezone` fails, `tz.local` stays UTC and scheduling still works.
- Every plugin call in `NotificationService` is wrapped in try/catch (debugPrint only) so a notification failure can never crash or block the UI.
- `NotificationService` owns `ValueNotifier<bool> permissionGranted`; `App` refreshes it before rescheduling. `SettingsScreen` takes an `onNotificationsChanged` callback for the same coordinator.
- `HomeScreen` takes a `settingsScreenBuilder` instead of the stores, so it stays free of notification/calendar wiring (and easy to widget-test).
- `zonedSchedule` uses `AndroidScheduleMode.inexactAllowWhileIdle` (no exact alarms).

## Step 4 decisions

- Native edits: `ios/Runner/Info.plist` gains `GIDClientID` (`YOUR_IOS_CLIENT_ID`) and a `CFBundleURLTypes` entry with the reversed-client-ID scheme (`YOUR_REVERSED_IOS_CLIENT_ID`), per the `google_sign_in_ios` README; the human replaces both. Android needs no manifest change with `google_sign_in` v7 (confirmed in `google_sign_in_android` README).
- `connect()` keeps the plan's no-argument signature. It saves the connection with `SettingsStore.setGcal`, which notifies the coordinator, and the coordinator's sync does the first upload.
- `SettingsStore.setGcal` notifies listeners only when a value actually changes, otherwise a sync writing `gcal_last_sync_ok = true` would trigger another sync forever.
- Tokens: `connect()` uses `authorizeScopes` (may show UI); each sync uses `authorizationClient.authorizationForScopes` (silent) so no token is ever stored. If the silent call returns null, the sync fails and sets `gcal_last_sync_ok = false`.
- Disconnect deletes the calendar, calls `GoogleSignIn.instance.signOut()` and clears the `gcal_*` keys; it does not revoke the OAuth grant.
- `sync()` lists all event ids first (paging), then deletes them, so pagination cannot skip events.
- Calendar events: an open record ends today; estimated events whose first day is before today are skipped; estimated events are 3 cycles long at `averagePeriodDays` each. (Superseded: an open record now uses its estimated finish, see "Estimated finish" below.)
- `CalendarService` creates its `http.Client` lazily so widget tests that never connect do not open one.
- Privacy audit (step 4): `package:http` only in `lib/services/calendar_service.dart`; `Uri.parse` / `googleapis.com` only in that file; every `debugPrint` logs only an error object or status code, never a period date.

## Step 5 decisions

- Removed the unused `cupertino_icons` dependency, so `dependencies:` is exactly `flutter` plus the seven approved packages.
- The big number is wrapped in `Semantics(label: <count label>, excludeSemantics: true)` so a screen reader announces "3 days since your period started" instead of just "3".
- Added tests for: greyscale Switch/ProgressIndicator/DatePicker colours, text scale 1.5 on Home, "Expected N days ago", month/year/leap boundaries, a rejected start with an error message, and an open period loaded from last year.
- `flutter build apk --debug` succeeds. Gradle prints a Flutter warning that a plugin still uses the Kotlin Gradle Plugin instead of Flutter's Built-in Kotlin; it is a warning only and the APK is produced.
- Launcher icon and splash are left as the Flutter defaults, as the plan asks; the human task is in `plan/HUMAN-TODO.md`.

## Post-step additions (requested by the human)

- Added a fifth reminder, `ReminderType.periodFinished` ("3 days after my period starts"), which fires at 09:00 three days after the start of the period that is currently open. It is measured from that start date, not from the estimate `E`, so `planReminders` now also takes `openPeriodStart` (null when no period is open). Appended to the enum so the existing notification ids 1-4 do not change; its id is 5.
- Changed on request: the finished reminder now fires **5 days** after the period starts, not 3. The label, body, `periodFinishedOffsetDays`, the tests and the docs were updated; the notification id (5) and pref key did not change, so no migration is needed.
- The finished reminder has its own action pair, "Period finished" (opens Confirm Date in end mode) and "Turn off reminders". iOS needs a separate category (`reminders_finished`) because categories carry their actions; Android actions are per notification.
- "Period finished" and "Start now" are ignored by the app when they do not match the current state (tapping "Period finished" while not on a period, or "Start now" while on one), so a stale notification cannot open a screen it cannot save.
- `Turn off reminders` now turns off every reminder type (the pre-made "all reminder types" decision still holds).

## Colour palettes (requested by the human, overrides the old greyscale rule)

- The human asked for selectable colour palettes, so the "greyscale only, no hue anywhere" rule in `AGENTS.md` (constraint 4) is replaced by "colours come only from the selected palette". `AGENTS.md`, `plan/00-overview.md` and the tests were updated; nothing else in the design rules changed.
- Palettes live in `lib/models/palette.dart` as const data. Each one names its `id` (storage value), display `name` and `brightness`, plus the three colours the human picks (`background`, `foreground`, `accent`) and five supporting shades (`surface`, `muted`, `faint`, `border`, `onAccent`) so every Material surface stays readable without deriving shades at runtime.
- Six options: Greyscale (default, the previous design), Cream & teal, Dark grey & orange (the only dark palette), Purple, Blue, Maroon.
- `buildTheme(palette)` now takes the palette; screens still read colours only from `Theme.of(context)`, so no screen changed.
- Storage: `SettingsStore.paletteKey = 'theme_palette'`; `SettingsStore.palette` falls back to Greyscale when the key is missing or unknown. `App` wraps `MaterialApp` in a `ListenableBuilder` on `SettingsStore`, so a palette change repaints immediately and the saved id is used on the next launch.
- `SettingsStore.setPalette` returns early when the id is unchanged, so tapping the current palette does not rebuild the app.
- Contrast is enforced by `test/theme_test.dart` (>= 7:1 foreground/background, >= 4.5:1 muted/background and accent/onAccent) instead of the old greyscale assertions.
- The palette selector reuses `InkWell` rows (`lib/widgets/palette_option.dart`) rather than `RadioListTile`, which keeps the swatch layout simple and avoids the deprecated `Radio.groupValue` API.

## History (requested by the human)

- History is opened by a History icon button in Home's top bar, right-aligned just left of the settings icon with an 8px gap, so the single primary button at the bottom of Home stays the one main action.
- The list is newest first. Each row is tappable and opens the Edit Period screen; the "Log a past period" button at the bottom is a secondary button.
- `PeriodStore.addPastPeriod(start, end)` and `updatePeriod(original, start, end)` share one validator: no future dates, end on or after start, no overlap with another record, and only the most recent period may have no end. They deliberately do not apply the 365-day window used by `startPeriod`, so a period recorded long ago can still be corrected.
- The editor still limits *new* dates to 365 days back (same as Home). When an existing record is older than that, its own start date is used as the picker's lower bound so it remains editable.
- A new past period needs both dates: an ongoing period is logged through Home's "Period started" with a changed date, so the editor never creates a second open period. Picking a start date prefills the end with a 5-day period (clamped to today).
- Only the most recent period can be open. Its editor offers "Not finished yet" to clear the end, which is the only way to undo an accidental "Period finished".
- No delete. A wrongly logged period is corrected by moving its dates. Add one if the human asks for it. (Superseded: History rows now have a delete button, see "Deleting periods" below.)
- `updatePeriod` returns early when the dates are unchanged, so opening a period's editor and pressing Save does not reschedule reminders or sync the calendar.
- Saving goes through `PeriodStore.notifyListeners`, so the existing coordinator in `app.dart` reschedules reminders and syncs the calendar without any new wiring.

## Reminder groups (requested by the human)

- The last late reminder moved from 7 to 5 days after the estimate, so `sevenDaysLate`/`notif_sevenDaysLate` became `fiveDaysLate`/`notif_fiveDaysLate`; a previously stored `notif_sevenDaysLate` value is ignored and the new key defaults to on.
- Settings shows one switch per `ReminderGroup` (`lib/models/reminder_group.dart`) instead of one per reminder; a group counts as on only when all of its reminders are on, and toggling it writes every member's pref key.
- Reminder labels were removed from `ReminderType`, since the settings screen now shows only the three group names.

## Estimated finish (requested by the human)

- A period with no recorded end is assumed to last `averagePeriodDays` (5 until enough finished periods are logged). `estimatedEndDate(start, records)` in `lib/logic/prediction.dart` is the single helper for that number.
- Home shows one extra line while a period is in progress: "Estimated finish Fri 14 Nov", "Estimated finish today", or "Estimated finish was Fri 14 Nov" once the estimate has passed. Finished periods show no such line.
- The calendar event for an open period now covers start through its estimated finish instead of start through today. It is still never shorter than the days already elapsed: when a period runs longer than the average, the event ends today.
- Finished periods keep their recorded end in the calendar; the clamp to today only applies to an open period.

## Deleting periods (requested by the human)

- History rows end with a trailing trash icon button (tooltip "Delete period") in place of the old chevron, so the date range still fits on one line at a typical phone width. Tapping the rest of the row opens the editor.
- The confirmation dialog is titled "Delete this period?", names the dates (or "ongoing"), and offers "Cancel" and "Delete". Nothing is removed unless "Delete" is tapped.
- `PeriodStore.deletePeriod(record)` finds the record by value, removes it, persists and notifies, so the existing coordinator reschedules reminders and syncs the calendar. A record that is no longer stored is ignored without notifying.
- Deleting the period that is in progress is allowed: it is the only way to undo an accidental "Period started", and it simply leaves no period in progress.

## Removing the period finished reminder (requested by the human)

- Removed `ReminderType.periodFinished`, its "Period finished reminder" switch in Settings (the screen now lists two groups: expected period and late period), the reminder itself, and its "Period finished" notification action (the Android action list and the iOS `reminders_finished` category).
- `planReminders` lost its `openPeriodStart` parameter and `periodFinishedOffsetDays` went away with it, since nothing else used them. `app.dart` no longer passes the open period's start.
- Notification ids stay `type.index + 1` and the enum kept its original order, so ids 1-4 are unchanged and id 5 is never scheduled again. Any id-5 notification still sitting on a device disappears at the next reschedule, because every launch/resume cancels and replans.
- The stored `notif_periodFinished` value is left alone and is now ignored; no migration is needed.
- Home's "Period finished" button and the Confirm Date end mode are unchanged. Only the reminder went away.

## Release automation (requested by the human)

- `.github/workflows/release-android.yml` runs on pushes to `main` that touch `pubspec.yaml`, compares the `version:` line with the previous commit, and only releases when that line changed. A manual `workflow_dispatch` run always releases.
- The version must include a `+build` number: Flutter uses it as the Android `versionCode`, and Play rejects a version code that was already used. The workflow fails early with a clear message when it is missing.
- Signing reuses the existing `android/key.properties` support in `android/app/build.gradle.kts`. The workflow writes `android/key.properties` and `android/app/upload-keystore.jks` from repository secrets at run time and deletes them afterwards; neither is committed.
- Upload uses `r0adkll/upload-google-play@v1` with `tracks: internal` and `status: completed`, so each release lands on the internal testing track. The Play API cannot create a new app, so the first upload stays manual; setup is in `plan/HUMAN-TODO.md`.
- `flutter analyze` and `flutter test` run before the build, so a broken change cannot reach Play. A `concurrency` group serialises releases so two runs never race for the same Play edit.
- The workflow also keeps the `.aab` as a workflow artifact, so a failed upload can be retried without rebuilding.






## Home section spacing (requested by the human)

- Home's current-period block and next-period block are separated by 48 (`kSpaceBetweenSections`) instead of the usual 24, so the two sections read as clearly separate. Everything else still uses 24 between groups and 16 within groups.

## Home day counter (requested by the human)

- Home's big number is now "Day n", counting from 1 on the day the latest period started (`daysSinceLastStart + 1`), with "of your period" underneath. The wording no longer changes between an open period and a finished one, and "Your period started today" is gone: the start day reads "Day 1 / of your period".
- `displayLarge` dropped from 120 to 80 so "Day 28" still fits a phone screen at the usual 32 screen padding; a widget test pins that width to a 390-wide screen.
- The estimated finish line now uses `bodySmall` (the estimate caption style) instead of `bodyLarge`, so it reads as secondary detail.

## Finished period hides the day counter (requested by the human)

- Home's current-period block (big day number, "of your period", estimated finish line) is now shown only while a period is in progress. When the latest period is finished, only the estimate section is shown, centred, with no leftover gap.
- The "no periods logged yet" empty state keeps its "–" / "No periods logged yet" block, because nothing has finished and that line is the only guidance the screen would otherwise lose.

## Estimate line counts down (requested by the human)

- Home's estimate line is now "Next period expected in 4 days (Fri 14 Nov)" instead of "Next period expected around Fri 14 Nov". The count uses `dayCountLabel`, so one day left reads "in 1 day", and the date stays in brackets.
- A late estimate keeps its old wording ("Expected 3 days ago") and an estimate landing today keeps "Expected today": a countdown cannot be negative, and "in 0 days" reads badly.

## Non-breaking date (requested by the human)

- The bracketed date in the estimate line uses non-breaking spaces (`formatShortNoBreak`), so it moves to the next line as a whole instead of splitting as "…(Fri" / "6 Nov)". `formatShort` itself is unchanged, so existing dates keep normal spaces.

## Stop predicting stale data (requested by the human)

- `predictNext` now takes a `referenceDay` and returns null once more than `staleCycleFactor` (3) average cycles have passed since the latest start. The count is measured from the latest **start**, the same anchor the cycle average uses.
- The threshold uses the average cycle length, not the average bleeding length: 3 × the 5-day period would drop the estimate on day 16 of every normal cycle, while 3 × the 29-day cycle keeps it until roughly three missed periods.
- The rule lives in `predictNext`, so reminders and calendar estimates stop too. That changes nothing visible there: their planned dates were already in the past and got filtered out.
- Home shows its existing no-estimate line ("Log your first period to see an estimate") in this state, with no extra explanation.

## Hide the day counter once the estimate has passed (requested by the human)

- Home's current-period block (day number, "of your period", estimated finish line) now hides as soon as the day after its estimated finish, while the period is still open. That is the same `estimatedEndDate` number the block was already displaying, so the "Estimated finish was Fri 14 Nov" wording can no longer appear on Home and was removed.
- The "Period finished" button stays, since the period is still open; the next-period estimate stays too. An open period that has run past its estimate therefore looks exactly like a finished period, apart from the button.
- `lib/logic/home_status.dart` names the three layouts (`HomeEmpty`, `HomeCurrentPeriod`, `HomeEstimateOnly`) and picks one from the records, so `home_screen.dart` switches on a single value instead of chaining conditions.
- A period open for more than 3 cycles has no prediction and keeps the existing "Log your first period to see an estimate" line, now in the `HomeEstimateOnly` layout.

## Pinned Flutter SDK (requested by the human)

- The repo pins Flutter 3.47.9 in `.fvmrc`. Running the newer system Flutter (3.44.8) downgraded `matcher`, `meta`, `test_api` and `vector_math` in `pubspec.lock`; the lockfile was correct and the wrong SDK was the problem.
- `pubspec.yaml` now declares `environment.flutter: ">=3.47.0"`, so an older SDK fails resolution with a clear message instead of quietly rewriting the lockfile.
- All commands (README, AGENTS.md) use `fvm flutter`, and CI already reads `flutter-version-file: .fvmrc`.

## History shows an end date for an overdue open period (requested by the human)

- Once an open period has run past its estimated finish, the History row shows that estimated finish as the end date and the length that follows from it, instead of "ongoing" / "Ongoing" forever. Up to and including the estimated finish day the row still says "ongoing".
- The end date is `estimatedEndDate(start, records)`, so it uses the average period length (5 days until finished periods exist) and always matches Home's estimate. The substitute is `start + length - 1`, so a 5-day period starting 1 Nov reads "1 Nov – 5 Nov" / "5 days".
- `lib/logic/history_dates.dart` holds `historyEndDate`, plus the range and length labels, so the row and the delete dialog stay in sync.
- Display only: the record stays open, the editor still says "Not finished", and the button on Home still says "Period finished".

## End date placeholder says "Not set" (requested by the human)

- The Edit Period screen's End field now reads "Not set" for an open period instead of "Not finished". The "Not finished yet" button that clears a recorded end is unchanged, so the screen still offers that wording.
- History's "ongoing" and Home's "Period finished" are unchanged.

## Widgetbook design catalog (requested by the human)

- `widgetbook` is added under `dev_dependencies` only, as an explicit exception to the dependency rule in `AGENTS.md` (agreed with the human); the rule now names it a dev-only dependency. Nothing in `lib/` imports it, and Android/iOS builds do not register its plugins (only the ignored desktop registrants changed, from `pub get`).
- Entry point is `widgetbook/main.dart`; Home's nine data states live in `widgetbook/catalog/home_use_cases.dart` and are built relative to `today()`, so day counts and estimate lines stay current.
- `widgetbook/support/seeded_period_store.dart` seeds `PeriodStore` through `SharedPreferences.setMockInitialValues`. That member is marked `visibleForTesting` (hence one `ignore`), but it is the only supported way to swap in the in-memory backend; the real store would overwrite the periods saved on the device the catalog runs on.
- Add-ons: `ThemeAddon<Palette>` over the six palettes in `lib/models/palette.dart`, `ViewportAddon` (iPhone SE, iPhone 12, Galaxy S20) and `TextScaleAddon`.
- `test/home_use_cases_test.dart` renders every use case and checks it still shows the state its name promises, so the catalog cannot drift from Home.
- History's six data states (empty, one period, several newest first, ongoing, overdue open period, long scrolling list) live in `widgetbook/catalog/history_use_cases.dart`, guarded by `test/history_use_cases_test.dart`.
- Both screens share `widgetbook/support/sample_periods.dart` (records relative to today) and `SeededStorePreview` (loads the seeded store, then hands it to a builder), so Home and History previews stay two small wrappers.
- Settings' eight data states (notifications off/allowed/reminders off, calendar not connected/connected with and without an email/sync failed, stored palette) live in `widgetbook/catalog/settings_use_cases.dart`, guarded by `test/settings_use_cases_test.dart`.
- `SettingsPreview` sets `NotificationService.permissionGranted` directly and passes a `_OfflineCalendarService` whose `connect`/`disconnect` do nothing, so the catalog cannot start a real Google sign-in or delete a calendar.
- `widgetbook/support/seed_preferences.dart` holds the single `SharedPreferences.setMockInitialValues` call; `seededPeriodStore` now accepts extra preferences so one screen can seed records and settings together.

## Widgetbook Cloud uploads (requested by the human)

- The docs' GitHub Actions approach needs the use-case metadata that `widgetbook_generator` writes to `.dart_tool/build/generated`, so `widgetbook_annotation`, `widgetbook_generator` and `build_runner` are added as dev-only dependencies (same exception as `widgetbook`; nothing in `lib/` imports them).
- Use cases are now `@UseCase`-annotated top-level functions and `widgetbook/main.dart` is `@App`-annotated, so the catalog navigation comes from the generated `widgetbook/main.directories.g.dart` (committed). `widgetbook/support/catalog_nodes.dart` lets the tests find a component's use cases in that tree.
- Root `build.yaml` adds `widgetbook/**` to the build sources because build_runner only reads `lib/`, `test/` and friends by default.
- `.github/workflows/widgetbook-cloud.yml` follows the docs' guide (`flutter pub get`, `build_runner`, `flutter build web -t widgetbook/main.dart`, `dart pub global activate widgetbook_cli`, `widgetbook cloud build push`) with this repo's pinned Flutter and a clear error when `WIDGETBOOK_API_KEY` is missing. It runs on every push and on demand.
- `flutter build web` is used only to produce the hosted catalog; web stays an unsupported app target (the app itself is still built for Android and iOS).
- Verified locally that the CLI reads all 23 use cases from the generated metadata and all files from `build/web` before it needs a real API key.

## Widgetbook Cloud visual pull requests (requested by the human)

- `.github/workflows/widgetbook-cloud-pr.yml` follows the docs' PR workflow: a matrix uploads the head commit and the base commit, checking out each one explicitly because GitHub runs PR workflows on the merge commit.
- The docs use `--allow-existing` for the base build, but that flag only exists in `widgetbook_cli` 4.0.0-beta, which reads metadata from `build/.widgetbook` instead of the `.dart_tool/build/generated` directory that widgetbook 3.25 / widgetbook_generator 3.24 write. The workflow therefore uses the stable CLI 3.15.0 and marks only the base upload `continue-on-error`, so an already-uploaded base build does not turn the PR red.
- The push workflow now runs only on `main`: the stable CLI rejects a second build for the same commit, and uploading feature branches there would clash with the PR workflow's head upload.
- Both workflows pin `widgetbook_cli` to 3.15.0 and add `~/.pub-cache/bin` to `GITHUB_PATH`, so `widgetbook` resolves. Bump the pin together with `widgetbook` and `widgetbook_generator`.

## SDK and package maintenance

- Updated the pinned Flutter SDK from 3.47.9 to 3.50.4; the bundled Dart SDK is 3.14.4. Upgraded resolvable direct packages to `flutter_local_notifications` 23.2.0, `app_settings` 9.1.0 and `http` 1.7.0. `build_runner` remains at 2.16.1 because 2.17.2 is not resolvable with the current Widgetbook toolchain.
- Native config edits required by `flutter_local_notifications` 23 and supported by Flutter 3.50: `android/app/build.gradle.kts` now uses compileSdk 37; `android/settings.gradle.kts` uses AGP 9.3.3 and `android/gradle.properties` enables built-in Kotlin; `android/gradle/wrapper/gradle-wrapper.properties` uses Gradle 9.5.0 (AGP minimum).
- Flutter 3.50 deprecates `package:flutter/material.dart` in favor of `package:material_ui/material_ui.dart`, which is not an allowed dependency. Kept the SDK Material imports and added targeted analyzer ignores until the dependency policy permits migration.
