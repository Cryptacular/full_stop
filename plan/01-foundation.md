# Step 1: Foundation (deps, theme, font, logic, storage, tests)

Goal: a themed empty app that builds, plus all pure logic and storage, fully unit-tested. No notifications or Google yet.

## Tasks

1. **Clean the template.** Replace `lib/main.dart` and `test/widget_test.dart` template content (delete the counter app and its test). Create the folder structure from `00-overview.md` (empty files are fine for now).
2. **Set display name** to "Full Stop": Android `android:label` in `android/app/src/main/AndroidManifest.xml`, iOS `CFBundleDisplayName` and `CFBundleName` in `ios/Runner/Info.plist`. Note it in `DECISIONS.md`. Also set `name`/`description` in `pubspec.yaml` description to "Full Stop: a minimalist period tracker."
3. **Add dependencies now** (so later steps do not fight version solving):
   ```
   flutter pub add shared_preferences flutter_local_notifications timezone flutter_timezone app_settings google_sign_in http
   ```
   Run `flutter pub get`.
4. **Font.** Try to download DM Sans (variable font) into `assets/fonts/`:
   ```
   mkdir -p assets/fonts
   curl -L -o assets/fonts/DMSans.ttf "https://github.com/google/fonts/raw/main/ofl/dmsans/DMSans%5Bopsz%2Cwght%5D.ttf"
   ```
   Check the file is > 100 KB and starts with the bytes for a TrueType font (`file assets/fonts/DMSans.ttf` should say TrueType). If it worked, register it in `pubspec.yaml`:
   ```yaml
   flutter:
     uses-material-design: true
     fonts:
       - family: DMSans
         fonts:
           - asset: assets/fonts/DMSans.ttf
   ```
   If the download fails, do NOT add the `fonts:` block. Set `kFontFamily` to `null` so the platform default font is used, and add a line to `HUMAN-TODO.md` asking the human to add `assets/fonts/DMSans.ttf` and the pubspec entry.
5. **`lib/theme.dart`**: implement the design spec from `00-overview.md` as `ThemeData buildTheme()`. Export the grey constants and `kFontFamily`. Build the `ColorScheme` by hand with `ColorScheme(...)` (do NOT use `fromSeed`, it adds colour).
6. **`lib/logic/constants.dart`** exactly as in `00-overview.md`.
7. **`lib/logic/date_utils.dart`**:
   - `DateTime dateOnly(DateTime d)` -> local midnight of that y/m/d.
   - `DateTime today()` -> `dateOnly(DateTime.now())`.
   - `int daysBetween(DateTime a, DateTime b)` -> whole days from a to b (negative if b is earlier). Implement with `DateTime.utc(y,m,d)` for both then `difference().inDays`.
   - `DateTime addDays(DateTime d, int days)` -> `DateTime(d.year, d.month, d.day + days)`.
   - `String toIso(DateTime d)` -> `yyyy-MM-dd`. `DateTime fromIso(String s)`.
   - `String formatShort(DateTime d)` -> e.g. `Fri 14 Nov`. `String formatLong(DateTime d)` -> e.g. `Friday 14 November 2026`. Hand-written month/weekday name arrays (English only, fine for now).
8. **`lib/models/period_record.dart`**: immutable `PeriodRecord(start, end)`, `copyWith`, `toJson`, `fromJson`.
9. **`lib/logic/prediction.dart`**: implement the Prediction rules from `00-overview.md`.
   ```dart
   class Prediction { final DateTime nextStart; final int cycleLengthDays; final int cyclesUsed; }
   Prediction? predictNext(List<PeriodRecord> records);
   int averagePeriodDays(List<PeriodRecord> records);
   ```
10. **`lib/state/period_store.dart`**: `ChangeNotifier` that
    - loads from `SharedPreferences` in `static Future<PeriodStore> load()`,
    - exposes `List<PeriodRecord> records` (unmodifiable), `bool get isOnPeriod`, `PeriodRecord? get last`,
    - `Future<void> startPeriod(DateTime date)`, `Future<void> endPeriod(DateTime date)` with the validation rules from the Confirm Date section (throw `ArgumentError` on invalid input),
    - helper getters used by the Confirm screen: `DateTime earliestStartDate()`, `DateTime earliestEndDate()`,
    - `int? daysSinceLastStart(DateTime today)`.
    - Persists after every change. Calls `notifyListeners()`.
11. **`lib/widgets/big_button.dart`**: `BigButton(label, onPressed, {secondary = false})` that follows the button design spec.
12. **`lib/main.dart` and `lib/app.dart`**: `main()` -> `WidgetsFlutterBinding.ensureInitialized()`, load stores, `runApp(App(...))`. `App` is a `MaterialApp` with `buildTheme()`, a `navigatorKey`, and for now a placeholder `Scaffold` with the text "Full Stop" as home.
13. **Unit tests** (use `SharedPreferences.setMockInitialValues({})` where needed):
    - `date_utils_test.dart`: `daysBetween` across a DST change (e.g. 2026-03-28 to 2026-03-30 in a zone with DST) equals 2; `addDays` across month end; ISO round trip.
    - `prediction_test.dart`: no records -> null; one record -> default 29 and `cyclesUsed == 0`; three starts 28 days apart -> 28 and `cyclesUsed == 2`; an interval of 90 days is ignored; more than 6 intervals -> only last 6 used; `averagePeriodDays` default 5 and with data.
    - `period_store_test.dart`: start then end works and persists (reload gives same data); cannot start while on period; cannot end before start; cannot start in the future; `isOnPeriod` correct.

## Done when

- [ ] `flutter analyze` has zero issues
- [ ] `flutter test` passes (all tests above exist)
- [ ] `flutter build apk --debug` is NOT required yet, but `flutter run` would show a grey screen with the text "Full Stop"
- [ ] `grep -rn "http" lib/` finds nothing except in imports that are allowed later (there are none yet)
- [ ] Every decision not in the plan is a line in `plan/DECISIONS.md`
