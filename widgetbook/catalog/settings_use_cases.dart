// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/models/reminder_type.dart';
import 'package:full_stop/screens/settings_screen.dart';
import 'package:full_stop/state/settings_store.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

import '../support/settings_preview.dart';

/// Every data state Settings can show, seeded through `shared_preferences`.
/// The use-case names double as the catalog's navigation labels.

@UseCase(name: 'Notifications off', type: SettingsScreen)
Widget settingsNotificationsOff(BuildContext context) =>
    const SettingsPreview();

@UseCase(name: 'Notifications allowed', type: SettingsScreen)
Widget settingsNotificationsAllowed(BuildContext context) =>
    const SettingsPreview(notificationsAllowed: true);

@UseCase(name: 'Notifications allowed, reminders off', type: SettingsScreen)
Widget settingsRemindersOff(BuildContext context) => SettingsPreview(
  notificationsAllowed: true,
  preferences: {for (final type in ReminderType.values) type.prefKey: false},
);

@UseCase(name: 'Google Calendar: not connected', type: SettingsScreen)
Widget settingsCalendarNotConnected(BuildContext context) =>
    const SettingsPreview(notificationsAllowed: true);

@UseCase(name: 'Google Calendar: connected', type: SettingsScreen)
Widget settingsCalendarConnected(BuildContext context) => SettingsPreview(
  notificationsAllowed: true,
  preferences: const {
    SettingsStore.gcalConnectedKey: true,
    SettingsStore.gcalCalendarIdKey: 'calendar-id',
    SettingsStore.gcalEmailKey: 'you@example.com',
    SettingsStore.gcalLastSyncOkKey: true,
  },
);

@UseCase(
  name: 'Google Calendar: connected without an email',
  type: SettingsScreen,
)
Widget settingsCalendarConnectedNoEmail(BuildContext context) =>
    SettingsPreview(
      notificationsAllowed: true,
      preferences: const {
        SettingsStore.gcalConnectedKey: true,
        SettingsStore.gcalCalendarIdKey: 'calendar-id',
      },
    );

@UseCase(name: 'Google Calendar: sync failed', type: SettingsScreen)
Widget settingsCalendarSyncFailed(BuildContext context) => SettingsPreview(
  notificationsAllowed: true,
  preferences: const {
    SettingsStore.gcalConnectedKey: true,
    SettingsStore.gcalEmailKey: 'you@example.com',
    SettingsStore.gcalLastSyncOkKey: false,
  },
);

@UseCase(name: 'Palette: Purple selected', type: SettingsScreen)
Widget settingsPurplePalette(BuildContext context) => const SettingsPreview(
  notificationsAllowed: true,
  preferences: {SettingsStore.paletteKey: 'purple'},
);
