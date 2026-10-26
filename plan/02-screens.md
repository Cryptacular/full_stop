# Step 2: Screens (Home, Confirm Date, Settings shell)

Goal: the whole UI working with real local data. Settings shows notification and Google sections, but their buttons can be inert placeholders for now (they are wired in steps 3 and 4).

Read the **Design (spec)** section of `00-overview.md` again before starting. Use `BigButton` and the theme; do not hard-code colours or font sizes in screens.

## Tasks

1. **`lib/state/settings_store.dart`**: `ChangeNotifier`, loaded from `SharedPreferences` with `static Future<SettingsStore> load()`.
   - `bool isEnabled(ReminderType t)`, `Future<void> setEnabled(ReminderType t, bool v)`, `Future<void> disableAll()`.
   - Google flags: `gcalConnected`, `gcalCalendarId`, `gcalEmail`, `gcalLastSyncOk` with a `Future<void> setGcal({...})` and `Future<void> clearGcal()`.
   - Create `lib/models/reminder_type.dart`: `enum ReminderType { threeDaysBefore, dayOf, twoDaysLate, fiveDaysLate, periodFinished }` with `String get prefKey` (`notif_<name>`). The settings screen groups them through `lib/models/reminder_group.dart`.
2. **Home screen** (`lib/screens/home_screen.dart`), per the spec:
   - Listens to `PeriodStore` with `ListenableBuilder`.
   - Layout: `SafeArea`, 32 padding, a top row with the settings icon button aligned right, then an expanded centred column (big number, label under it, estimate text and caption), then the bottom primary `BigButton`.
   - Labels under the number: on period -> "days since your period started"; off period -> "days since your last period started"; singular "day" when the number is 1; when the number is 0 -> "Your period started today".
   - Compute everything from `today()` each build.
3. **Confirm Date screen** (`lib/screens/confirm_date_screen.dart`):
   - `ConfirmDateScreen({required PeriodStore store, required ConfirmMode mode})` where `enum ConfirmMode { start, end }`.
   - State holds `selected` (default `today()`, but clamped into the allowed range).
   - "Change date" opens `showDatePicker` with `firstDate`/`lastDate` from the store helpers and today.
   - "Confirm" calls `store.startPeriod` or `store.endPeriod`, then `Navigator.pop`. Catch `ArgumentError` and show a snackbar with a short message.
   - Back button / app bar back arrow cancels without saving.
   - Home navigates here with `Navigator.push` (use a plain `MaterialPageRoute`).
4. **Settings screen** (`lib/screens/settings_screen.dart`):
   - Two sections separated by 32 of space, each with a 28-size title.
   - Notifications section: status text, the permission button, four `SwitchListTile`s bound to `SettingsStore`. For now, treat permission as `false` placeholder through a `ValueNotifier<bool>` that step 3 will replace.
   - Google section: both states built (connected/not connected) driven by `SettingsStore.gcalConnected`; buttons do nothing yet except show a snackbar "Coming in step 4".
   - Make the screen scrollable (`ListView` with 32 padding) so large text sizes do not overflow.
5. **Wire navigation** in `App`: home = `HomeScreen`, settings icon pushes `SettingsScreen`.
6. **Widget tests** (`test/home_screen_test.dart`), pumping `HomeScreen` with an in-memory `PeriodStore`:
   - no records -> finds "No periods logged yet" and "Period started".
   - open record started 3 days ago -> finds "3" and "Period finished".
   - closed record -> finds "Period started" and an estimate line.

## Done when

- [x] `flutter analyze` and `flutter test` pass
- [x] You can start a period (today and a past date), see the number change, finish it, and the estimate text updates (verify by reading the widget tests; run on a device/emulator only if one is available)
- [x] Data survives an app restart (store tests cover this)
- [x] `grep -rn "Colors\." lib/` shows only `Colors.transparent` (and greys if any); no other colour usages
- [x] Settings screen compiles with all three reminder switches and both Google states
