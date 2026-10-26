import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/palette.dart';
import '../models/reminder_group.dart';
import '../models/reminder_type.dart';

/// Owns the notification switches, the colour palette and the Google Calendar
/// connection flags.
class SettingsStore extends ChangeNotifier {
  static const String gcalConnectedKey = 'gcal_connected';
  static const String gcalCalendarIdKey = 'gcal_calendar_id';
  static const String gcalEmailKey = 'gcal_email';
  static const String gcalLastSyncOkKey = 'gcal_last_sync_ok';
  static const String paletteKey = 'theme_palette';

  final SharedPreferences _prefs;

  SettingsStore._(this._prefs);

  static Future<SettingsStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsStore._(prefs);
  }

  /// Reminders default to on.
  bool isEnabled(ReminderType type) => _prefs.getBool(type.prefKey) ?? true;

  /// A group is on only when every reminder in it is on.
  bool isGroupEnabled(ReminderGroup group) => group.types.every(isEnabled);

  /// Re-reads preferences written by the notification background isolate.
  Future<void> reload() async {
    await _prefs.reload();
    notifyListeners();
  }

  Future<void> setGroupEnabled(ReminderGroup group, bool value) async {
    for (final type in group.types) {
      await _prefs.setBool(type.prefKey, value);
    }
    notifyListeners();
  }

  Future<void> disableAll() async {
    for (final type in ReminderType.values) {
      await _prefs.setBool(type.prefKey, false);
    }
    notifyListeners();
  }

  /// The chosen palette, falling back to the default when nothing is stored.
  Palette get palette => paletteById(_prefs.getString(paletteKey));

  String get paletteId => palette.id;

  Future<void> setPalette(String id) async {
    if (id == paletteId) return;
    await _prefs.setString(paletteKey, id);
    notifyListeners();
  }

  bool get gcalConnected => _prefs.getBool(gcalConnectedKey) ?? false;
  String? get gcalCalendarId => _prefs.getString(gcalCalendarIdKey);
  String? get gcalEmail => _prefs.getString(gcalEmailKey);
  bool get gcalLastSyncOk => _prefs.getBool(gcalLastSyncOkKey) ?? true;

  /// Updates only the flags that are given. Listeners are notified only when
  /// something actually changed, so a sync that writes the same status cannot
  /// trigger another sync.
  Future<void> setGcal({
    bool? connected,
    String? calendarId,
    String? email,
    bool? lastSyncOk,
  }) async {
    var changed = false;
    if (connected != null && connected != gcalConnected) {
      await _prefs.setBool(gcalConnectedKey, connected);
      changed = true;
    }
    if (calendarId != null && calendarId != gcalCalendarId) {
      await _prefs.setString(gcalCalendarIdKey, calendarId);
      changed = true;
    }
    if (email != null && email != gcalEmail) {
      await _prefs.setString(gcalEmailKey, email);
      changed = true;
    }
    if (lastSyncOk != null && lastSyncOk != gcalLastSyncOk) {
      await _prefs.setBool(gcalLastSyncOkKey, lastSyncOk);
      changed = true;
    }
    if (changed) notifyListeners();
  }

  Future<void> clearGcal() async {
    await _prefs.remove(gcalConnectedKey);
    await _prefs.remove(gcalCalendarIdKey);
    await _prefs.remove(gcalEmailKey);
    await _prefs.remove(gcalLastSyncOkKey);
    notifyListeners();
  }
}
