# Full Stop

A minimalist, privacy-first period tracker for Android and iOS, built with
Flutter. Five screens: Home, History, Edit Period, Settings and Confirm Date.

## Privacy

Everything stays on your device. Period dates are stored only in
`shared_preferences`; there is no analytics and no crash reporting.

The only network code is `lib/services/calendar_service.dart`, and it runs only
if you connect Google Calendar. It then sends the calendar name ("Full Stop"),
the event titles ("Period", "Period (estimated)") and the event dates to your
Google account. Nothing else leaves the device.

## Run it

The Flutter version is pinned in `.fvmrc` and must be used through FVM, so the
SDK matches the transitive package versions in `pubspec.lock`.

```sh
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter run
```

Android and iOS only. The debug APK builds with `fvm flutter build apk --debug`.

## Design catalog (Widgetbook)

`widgetbook/` is a dev-only catalog of Home's, History's and Settings' data
states (empty, each day of an open period, overdue and stale data, ongoing and
overdue history rows, notification permission, calendar connection and stored
palette). It adds no app code: nothing in `lib/` imports it.

```sh
fvm flutter run -t widgetbook/main.dart
```

The toolbar switches between the six palettes, phone-sized viewports and text
scale, so one state can be checked in every design variant.

Use cases are annotated with `@UseCase` and `widgetbook/main.dart` with `@App`;
after adding or renaming a use case, regenerate the navigation list with
`fvm dart run build_runner build`.

Every push to `main` uploads the catalog to Widgetbook Cloud through
`.github/workflows/widgetbook-cloud.yml`; pull requests upload their head and
base commits through `.github/workflows/widgetbook-cloud-pr.yml` so Widgetbook
Cloud can show a visual diff. Both need the `WIDGETBOOK_API_KEY` repository
secret; the setup steps are in `plan/HUMAN-TODO.md`.

## Google Calendar (optional)

The app works fully without Google. To enable Connect, create OAuth client IDs
and paste them into `lib/config.dart` (and the iOS `Info.plist` placeholders).
The exact steps are in `plan/HUMAN-TODO.md`. Without them the Connect button
shows "Google sign-in is not set up yet".

## Notes

- History lists every logged period, newest first, and lets you correct its
  dates, delete it (after a confirmation), or log a period you missed.
- Android releases: bump `version:` in `pubspec.yaml` (including the `+build`
  number) and push to `main`; the GitHub workflow builds and uploads a signed
  bundle to the Play internal testing track. Setup is in `plan/HUMAN-TODO.md`.
- Six colour palettes, picked in Settings and stored on the device; the choice
  survives a restart. The default is Greyscale. Palettes live in
  `lib/models/palette.dart`.
- Build steps and design decisions: `plan/`.
- Device checks for notifications: `plan/MANUAL-TESTS.md`.
- Reminders fire at 09:00 local time; notifications use inexact scheduling.
