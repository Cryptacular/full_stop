import 'package:full_stop/models/reminder_type.dart';
import 'package:full_stop/state/settings_store.dart';
import 'package:widgetbook/widgetbook.dart';

import '../support/settings_preview.dart';

/// Every data state Settings can show, seeded through `shared_preferences`.
WidgetbookComponent settingsUseCases() => WidgetbookComponent(
  name: 'Settings',
  useCases: [
    WidgetbookUseCase(
      name: 'Notifications off',
      builder: (context) => const SettingsPreview(),
    ),
    WidgetbookUseCase(
      name: 'Notifications allowed',
      builder: (context) => const SettingsPreview(notificationsAllowed: true),
    ),
    WidgetbookUseCase(
      name: 'Notifications allowed, reminders off',
      builder: (context) => SettingsPreview(
        notificationsAllowed: true,
        preferences: {
          for (final type in ReminderType.values) type.prefKey: false,
        },
      ),
    ),
    WidgetbookUseCase(
      name: 'Google Calendar: not connected',
      builder: (context) => const SettingsPreview(notificationsAllowed: true),
    ),
    WidgetbookUseCase(
      name: 'Google Calendar: connected',
      builder: (context) => SettingsPreview(
        notificationsAllowed: true,
        preferences: const {
          SettingsStore.gcalConnectedKey: true,
          SettingsStore.gcalCalendarIdKey: 'calendar-id',
          SettingsStore.gcalEmailKey: 'you@example.com',
          SettingsStore.gcalLastSyncOkKey: true,
        },
      ),
    ),
    WidgetbookUseCase(
      name: 'Google Calendar: connected without an email',
      builder: (context) => SettingsPreview(
        notificationsAllowed: true,
        preferences: const {
          SettingsStore.gcalConnectedKey: true,
          SettingsStore.gcalCalendarIdKey: 'calendar-id',
        },
      ),
    ),
    WidgetbookUseCase(
      name: 'Google Calendar: sync failed',
      builder: (context) => SettingsPreview(
        notificationsAllowed: true,
        preferences: const {
          SettingsStore.gcalConnectedKey: true,
          SettingsStore.gcalEmailKey: 'you@example.com',
          SettingsStore.gcalLastSyncOkKey: false,
        },
      ),
    ),
    WidgetbookUseCase(
      name: 'Palette: Purple selected',
      builder: (context) => const SettingsPreview(
        notificationsAllowed: true,
        preferences: {SettingsStore.paletteKey: 'purple'},
      ),
    ),
  ],
);
