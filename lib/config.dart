/// Google OAuth client IDs.
///
/// Both are empty until a human creates them in Google Cloud Console; see
/// `plan/HUMAN-TODO.md`. With empty values the app works normally and the
/// Connect button explains that Google sign-in is not set up.
const String googleServerClientId = ''; // Web OAuth client ID (needed on Android)
const String googleIosClientId = ''; // iOS OAuth client ID

bool get googleConfigured => googleServerClientId.isNotEmpty;
