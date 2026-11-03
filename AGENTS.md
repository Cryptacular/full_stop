# Full Stop: agent rules

Full Stop is a minimalist, privacy-first period tracker built with Flutter (Android + iOS only; ignore web/desktop).
The full spec is in `plan/00-overview.md`. The build steps are `plan/01-*.md` to `plan/05-*.md`.

## Working rules

- Work through the plan files in numeric order. One step at a time. Do not jump ahead.
- After every step: `flutter analyze` and `flutter test` must both pass. Fix problems before moving on.
- Make small, boring, readable code. Prefer many small files over one large one. No clever abstractions.
- Do not rewrite or "improve" finished steps unless something is broken.
- Never invent a package API from memory. Package APIs change between major versions. Before using a package, read its README and example in `~/.pub-cache/hosted/pub.dev/<package>-<version>/`.
- Install packages with `flutter pub add <name>` (never hand-write version numbers).
- If you make a decision the plan does not cover, add one line to `plan/DECISIONS.md`.
- If you are blocked on something only a human can do (Google Cloud credentials, a physical device), stop that task, leave a clear placeholder, note it in `plan/HUMAN-TODO.md`, and continue with the rest.

## Hard constraints (never break these)

1. **Privacy.** Period dates are stored ONLY in local storage (`shared_preferences`). The ONLY code allowed to make network requests is `lib/services/calendar_service.dart`, and it may only send period dates to Google Calendar, and only when the user has connected Google Calendar. No analytics, no crash reporters, no other network code.
2. **Dependencies.** Only these packages may be added: `shared_preferences`, `flutter_local_notifications`, `timezone`, `flutter_timezone`, `app_settings`, `google_sign_in`, `http`. (Plus the SDK's `flutter_test`, `flutter_lints`, and `widgetbook`, `widgetbook_annotation`, `widgetbook_generator` and `build_runner` as **dev-only** dependencies for the design catalog in `widgetbook/`; nothing in `lib/` may import them.) No state-management packages, no `google_fonts`, no `googleapis`, no `intl` (format dates by hand or with `MaterialLocalizations`).
3. **Native code.** Do not write any Kotlin, Java, Swift or Objective-C. The only native-side edits allowed are configuration edits that a package's README explicitly requires (manifest permissions and receivers, Gradle desugaring, `Info.plist` entries, the iOS notification delegate line) and setting the app display name to "Full Stop". List every native edit you make in `plan/DECISIONS.md`.
4. **Design.** Colours come only from the palette the user picks in Settings (`lib/models/palette.dart`) and are turned into a theme in `lib/theme.dart`; no colour literals in screens or widgets. Every palette must stay readable (contrast is tested). Large padding, large readable text, rounded buttons. Details in `plan/00-overview.md`.
5. **State management.** Use `ChangeNotifier` + `ListenableBuilder`. Nothing else.
6. **Dates.** Treat period dates as calendar dates (year/month/day) with no time-of-day. Always use the helpers in `lib/logic/date_utils.dart`. Never subtract raw `DateTime`s to count days (daylight-saving bugs).

## Commands

Use the Flutter version pinned in `.fvmrc` through FVM; a different SDK resolves
different transitive test packages and rewrites `pubspec.lock`.

- `fvm flutter pub get`
- `fvm flutter analyze`
- `fvm flutter test`
- `fvm flutter build apk --debug` (final check only)
