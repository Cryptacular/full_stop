/// Google OAuth client IDs.
///
/// Both are empty until a human creates them in Google Cloud Console; see
/// `plan/HUMAN-TODO.md`. With empty values the app works normally and the
/// Connect button explains that Google sign-in is not set up.
const String googleServerClientId =
    '452380782283-h66pfok6ajoqg4cri0rac3lfd0l5e4nn.apps.googleusercontent.com'; // Web OAuth client ID (needed on Android)
const String googleIosClientId =
    '452380782283-d8ubjbv7quhtr1iftslbj20h01764f0v.apps.googleusercontent.com'; // iOS OAuth client ID

bool get googleConfigured => googleServerClientId.isNotEmpty;
