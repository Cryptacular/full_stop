# Things only a human can do

The agent should append to this file as it discovers more. Initial list:

## Google Calendar (needed to actually connect)

1. Create a project in Google Cloud Console and enable the **Google Calendar API**.
2. Configure the OAuth consent screen. Add the scope `https://www.googleapis.com/auth/calendar.app.created`. Add yourself as a test user while in testing mode.
3. Create OAuth client IDs:
   - **Web application** client -> paste into `googleServerClientId` in `lib/config.dart` (required by `google_sign_in` on Android).
   - **Android** client: package name `com.cryptacular.fullstop` from `android/app/build.gradle.kts` + SHA-1 of your debug keystore (`cd android && ./gradlew signingReport`).
   - **iOS** client: paste the client ID into `googleIosClientId` in `lib/config.dart`, and replace both placeholders in `ios/Runner/Info.plist`: `GIDClientID` = the iOS client ID, and the `CFBundleURLSchemes` entry `YOUR_REVERSED_IOS_CLIENT_ID` = the reversed client ID (`com.googleusercontent.apps.…`).
4. Run on a device and test Connect / Disconnect.

## Verify the default numbers

- `defaultCycleLengthDays = 29` and `defaultPeriodLengthDays = 5` in `lib/logic/constants.dart` are from memory of the literature (Bull et al., 2019, npj Digital Medicine reports a mean cycle of about 29 days). Check the sources and adjust if you prefer.

## Assets

- If the agent could not download the font, add `assets/fonts/DMSans.ttf` and the `fonts:` block in `pubspec.yaml`.
- Provide a greyscale app icon (currently the default Flutter icon) and a matching greyscale splash screen (currently the default white screen with the Flutter logo).

## Device testing

- Notification action buttons and scheduled delivery can only be verified on a real device or emulator. See `plan/MANUAL-TESTS.md`.

## Release builds (GitHub Actions -> Google Play)

`.github/workflows/release-android.yml` builds a signed App Bundle and uploads it to the **internal testing** track whenever the `version:` line in `pubspec.yaml` changes on `main` (or when the workflow is run manually from the Actions tab).

Before it can work, a human must:

1. Create the Android upload keystore (once, if you do not have one yet) and keep it safe:
   `keytool -genkeypair -v -keystore upload-keystore.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000`
2. Base64-encode it: `base64 -i upload-keystore.jks` (macOS, single line without wrapping) or `base64 -w0 upload-keystore.jks` (Linux).
3. In the GitHub repository: **Settings -> Secrets and variables -> Actions -> New repository secret**, add all five:
   - `ANDROID_KEYSTORE_BASE64` - the whole base64 output from step 2
   - `ANDROID_KEYSTORE_PASSWORD`
   - `ANDROID_KEY_ALIAS` - e.g. `upload`
   - `ANDROID_KEY_PASSWORD`
   - `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` - the full contents of the service account JSON file (step 4)
4. Set up Play API access:
   1. In Google Cloud Console, enable the **Google Play Android Developer API** (`androidpublisher.googleapis.com`).
   2. Create a service account, add a JSON key, and download it.
   3. In Play Console -> **Users and permissions**, invite the service account email and give it release permissions for this app (the "Release to testing tracks" / "Manage testing tracks" permissions).
5. Make sure the app exists in Play Console. The API cannot create a new app, so upload the first AAB manually; after that the workflow can upload. Enable **Internal testing** at least once.
6. For every release, bump the version in `pubspec.yaml` to something new, including the build number, e.g. `1.0.3+4`. The `+4` becomes the Android `versionCode`, and Play refuses a version code it has already seen.

Keep the keystore file and its passwords backed up outside the repository. Losing the upload key makes further Play updates impossible without a Play App Signing key reset.


## Widgetbook Cloud (design catalog uploads)

`.github/workflows/widgetbook-cloud.yml` uploads the catalog in `widgetbook/` to Widgetbook Cloud on every push (and when run manually from the Actions tab). Before it can work, a human must:

1. Create a project in Widgetbook Cloud and import this GitHub repository.
2. Open the project's settings page and copy the API key.
3. In the GitHub repository: **Settings -> Secrets and variables -> Actions -> New repository secret**, add `WIDGETBOOK_API_KEY` with that value.
4. Push a commit (or run the workflow manually) and check that a build appears in the Widgetbook Cloud project.

Without the secret the workflow fails with a clear "Missing repository secret WIDGETBOOK_API_KEY" error.

Pull requests also upload their head and base commits through `.github/workflows/widgetbook-cloud-pr.yml`, so a visual pull request appears in Widgetbook Cloud once both workflows have run. Pull requests from forks are skipped, because GitHub does not give them repository secrets.
