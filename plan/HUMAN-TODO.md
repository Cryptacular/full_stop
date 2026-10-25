# Things only a human can do

The agent should append to this file as it discovers more. Initial list:

## Google Calendar (needed to actually connect)
1. Create a project in Google Cloud Console and enable the **Google Calendar API**.
2. Configure the OAuth consent screen. Add the scope `https://www.googleapis.com/auth/calendar.app.created`. Add yourself as a test user while in testing mode.
3. Create OAuth client IDs:
   - **Web application** client -> paste into `googleServerClientId` in `lib/config.dart` (required by `google_sign_in` on Android).
   - **Android** client: package name from `android/app/build.gradle(.kts)` + SHA-1 of your debug keystore (`cd android && ./gradlew signingReport`).
   - **iOS** client: bundle ID from Xcode -> paste into `googleIosClientId`, and put the reversed client ID in the `Info.plist` URL scheme the agent left as a placeholder.
4. Run on a device and test Connect / Disconnect.

## Verify the default numbers
- `defaultCycleLengthDays = 29` and `defaultPeriodLengthDays = 5` in `lib/logic/constants.dart` are from memory of the literature (Bull et al., 2019, npj Digital Medicine reports a mean cycle of about 29 days). Check the sources and adjust if you prefer.

## Assets
- If the agent could not download the font, add `assets/fonts/DMSans.ttf` and the `fonts:` block in `pubspec.yaml`.
- Provide a greyscale app icon.

## Device testing
- Notification action buttons and scheduled delivery can only be verified on a real device or emulator. See `plan/MANUAL-TESTS.md`.
