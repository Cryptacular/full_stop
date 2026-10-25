# Step 3: Notifications

Goal: the four scheduled reminders with action buttons, permission handling in Settings, and rescheduling whenever data changes.

## Before writing code

1. Read `~/.pub-cache/hosted/pub.dev/flutter_local_notifications-<version>/README.md` fully, plus its `example/` folder. This package's setup (Android manifest receivers, desugaring, iOS delegate, scheduling API, action buttons, background handler) changes between versions. Follow the README for the installed version exactly and do not rely on memory.
2. Read the README for `flutter_timezone`, `timezone` and `app_settings` too (short).

## Tasks

1. **Native config (required by the package, config only, no native code).** Apply exactly what the README requires, for:
   - Android: `POST_NOTIFICATIONS` permission, boot-completed receiver and scheduled-notification receivers in `AndroidManifest.xml`, core library desugaring in `android/app/build.gradle(.kts)`.
   - iOS: the `UNUserNotificationCenter` delegate line in `AppDelegate`.
   - Do NOT add exact-alarm permissions. Use inexact scheduling.
   - Record each edit in `DECISIONS.md`.
2. **`lib/logic/reminder_plan.dart` (pure, unit-tested).**
   ```dart
   class PlannedReminder { final ReminderType type; final DateTime when; /* local 09:00 */ }
   List<PlannedReminder> planReminders({
     required Prediction? prediction,
     required bool Function(ReminderType) isEnabled,
     required DateTime now,
   });
   ```
   Rules: offsets are -3, 0, +2, +7 days from `prediction.nextStart`, time is 09:00 local, skip disabled types, skip anything not strictly after `now`, return empty list if prediction is null. Tests in `test/reminder_plan_test.dart`: all four planned when far in the future; past ones skipped; disabled ones skipped; null prediction -> empty; `now` exactly at 09:00 on the day -> that one is skipped.
3. **`lib/services/notification_service.dart`**:
   ```dart
   class NotificationService {
     Future<void> init({required void Function(String actionId) onForegroundAction});
     Future<bool> isPermissionGranted();
     Future<bool> requestPermission();     // triggers OS dialog where possible
     Future<void> openSystemSettings();    // app_settings, notification page
     Future<void> rescheduleAll(List<PlannedReminder> plan);  // cancelAll then schedule each
     Future<void> cancelAll();
     Future<String?> launchActionIfAny();  // cold start from notification tap/action
   }
   ```
   Details:
   - `init`: initialise `timezone` data, get the device zone with `flutter_timezone`, `tz.setLocalLocation(...)`. Initialise the plugin with Android icon `@mipmap/ic_launcher` and iOS settings that request NO permissions at init (we ask later from Settings) and register the iOS category below.
   - Notification ids: 1..4 matching the table in `00-overview.md`. Android channel id `reminders`, name "Reminders".
   - Types 1-3 get two actions: `start_now` ("Start now", opens the app) and `turn_off` ("Turn off reminders", does NOT open the app). Type 4 gets no actions.
     - Android: `AndroidNotificationAction`. `turn_off` should not show UI and should cancel the notification.
     - iOS: a `DarwinNotificationCategory` with two actions, `start_now` with the foreground option and `turn_off` without, referenced by the details' `categoryIdentifier`. Type 4 uses no category.
   - Payload for every notification = its type name. Tapping the body (empty actionId) must do nothing special (app just opens on Home).
   - Foreground/launch response handler: if `actionId == 'start_now'` call `onForegroundAction('start_now')`.
   - **Background handler**: a top-level function annotated `@pragma('vm:entry-point')`. If `actionId == 'turn_off'`: open `SharedPreferences`, set all four `notif_*` keys to `false`, call `cancelAll()` on a plugin instance. Keep it tiny. It runs in a separate isolate and cannot use any app object.
   - Because the background isolate writes preferences, on app resume the stores must call `SharedPreferences.reload()` and re-read (add `Future<void> reload()` to `SettingsStore`).
4. **Coordinator in `app.dart`.** Make `App` a `StatefulWidget` with `WidgetsBindingObserver`:
   - On init: `notificationService.init(...)`, then `_refresh()`, then `launchActionIfAny()` after the first frame.
   - On `AppLifecycleState.resumed`: `settings.reload()`, then `_refresh()`.
   - Listen to `PeriodStore` and `SettingsStore`; on any change call `_refresh()`.
   - `_refresh()` = if permission granted: `rescheduleAll(planReminders(...))` else `cancelAll()`. Also call `periodStore`/`settings` listeners for Settings UI (permission state) via a `ValueNotifier<bool> permissionGranted` owned by the coordinator or the service.
   - `onForegroundAction('start_now')`: if the user is NOT currently on a period, push `ConfirmDateScreen(mode: start)` using the `navigatorKey`. If already on a period, do nothing.
5. **Settings screen wiring** (replace the placeholder from step 2):
   - Status text from `permissionGranted`.
   - "Allow notifications" button: `requestPermission()`; re-check; if still not granted, `openSystemSettings()`.
   - If granted: "Manage in system settings" text button -> `openSystemSettings()`.
   - Switches disabled while not granted.
6. **Manual-test notes** (do not run; write them into `plan/MANUAL-TESTS.md`): how to trigger each notification quickly on a device (temporarily add a debug-only helper? NO, instead describe changing the device date), and the expected result for each of the four types and both buttons.

## Done when

- [ ] `flutter analyze` and `flutter test` pass (including `reminder_plan_test.dart`)
- [ ] `grep -rn "zonedSchedule" lib/` appears only in `notification_service.dart`
- [ ] No exact-alarm permission in the Android manifest
- [ ] Reminders are rescheduled on: period start, period end, switch change, app launch, app resume
- [ ] `turn_off` background handler exists, is top-level, has the `@pragma('vm:entry-point')` annotation
- [ ] `plan/MANUAL-TESTS.md` exists
