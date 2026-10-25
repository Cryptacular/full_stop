# Step 5: Polish and verify

Goal: catch the mistakes that simple models usually leave behind. Do not add features.

## Tasks

1. **Design pass.** Open every screen's code and check against the Design spec:
   - Padding 32 on screen edges; buttons 64 high, radius 24, full width.
   - Body text >= 18, no text below 16 anywhere.
   - Only greys: run `grep -rn "Color(0x" lib/` and confirm every value has equal R, G and B (e.g. `0xFF111111`). Run `grep -rn "Colors\." lib/` and confirm only `Colors.transparent`/`Colors.white`/`Colors.black`.
   - Theme covers: `Switch`, `Dialog`, `DatePickerTheme`, `SnackBar`, `AppBar`, `TextButton`, `FilledButton`, `OutlinedButton`, `ProgressIndicator`. Pump a quick widget test that builds a `Switch` and a `CircularProgressIndicator` under `buildTheme()` and asserts their resolved colours are grey (R == G == B).
2. **Accessibility.** Settings icon has a tooltip. Big number has a `Semantics` label such as "3 days since your period started". Everything still fits at text scale 1.5 (write one widget test pumping `HomeScreen` with `MediaQuery(textScaler: TextScaler.linear(1.5))` and assert no overflow errors).
3. **Edge cases (add tests where cheap):**
   - Starting a period when the previous one has an end date later than the chosen date -> rejected with a message.
   - Estimate in the past shows "Expected N days ago".
   - Month/year boundaries in `addDays` and `daysBetween`.
   - App launched with an open period that started in the previous year.
4. **Error handling.** No unhandled exceptions from notification or calendar services: wrap in try/catch, swallow and set status flags. UI shows short plain messages only.
5. **Launcher icon and splash.** Do NOT add packages for this. Leave defaults, and add a line in `HUMAN-TODO.md` to supply a greyscale icon.
6. **README.md** (project root, <= 40 lines): what the app is, privacy statement (data stays on device; only goes to Google Calendar if the user connects it, and only dates/titles), how to run, how to set up Google (point to `plan/HUMAN-TODO.md`).
7. **Final verification commands:**
   ```
   flutter pub get
   flutter analyze
   flutter test
   flutter build apk --debug
   ```
   If the APK build fails because of Gradle/desugaring/manifest issues from the notifications package, fix by following that package's README exactly.
8. **Dependency audit:** `pubspec.yaml` `dependencies:` contains only `flutter`, `cupertino_icons` (remove it if unused), and the seven approved packages. Nothing else.

## Done when

- [ ] All four final commands succeed
- [ ] Greys-only greps and the theme widget test pass
- [ ] `README.md` exists
- [ ] `DECISIONS.md` and `HUMAN-TODO.md` are up to date and readable
- [ ] Final message to the human: what works, what needs their credentials/device, and a list of anything you were unsure about
