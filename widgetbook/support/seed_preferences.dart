import 'package:shared_preferences/shared_preferences.dart';

/// Replaces `shared_preferences` with an in-memory backend holding [values].
///
/// `setMockInitialValues` is marked `visibleForTesting`, but it is also the
/// only supported way to swap in the in-memory backend at runtime. Using the
/// real store here would read and overwrite the data saved on the device the
/// catalog runs on.
void seedPreferences(Map<String, Object> values) {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(values);
}
