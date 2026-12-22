// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/screens/settings_screen.dart';
import 'package:full_stop/services/calendar_service.dart';
import 'package:full_stop/services/notification_service.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:full_stop/state/settings_store.dart';

import 'seeded_period_store.dart';

/// Renders [SettingsScreen] with the settings stored in [preferences] and the
/// OS notification permission set to [notificationsAllowed].
class SettingsPreview extends StatefulWidget {
  const SettingsPreview({
    super.key,
    this.preferences = const <String, Object>{},
    this.notificationsAllowed = false,
  });

  /// `shared_preferences` values seeded before the screen loads.
  final Map<String, Object> preferences;

  final bool notificationsAllowed;

  @override
  State<SettingsPreview> createState() => _SettingsPreviewState();
}

class _SettingsPreviewState extends State<SettingsPreview> {
  late final Future<_LoadedSettings> _loaded = _load();

  Future<_LoadedSettings> _load() async {
    final periods = await seededPeriodStore(
      const <PeriodRecord>[],
      preferences: widget.preferences,
    );
    final settings = await SettingsStore.load();
    final notifications = NotificationService()
      ..permissionGranted.value = widget.notificationsAllowed;
    return _LoadedSettings(
      periods: periods,
      settings: settings,
      notifications: notifications,
      calendar: _OfflineCalendarService(settings: settings),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_LoadedSettings>(
      future: _loaded,
      builder: (context, snapshot) {
        final loaded = snapshot.data;
        if (loaded == null) return const SizedBox.shrink();
        return SettingsScreen(
          periods: loaded.periods,
          settings: loaded.settings,
          notifications: loaded.notifications,
          calendar: loaded.calendar,
          onNotificationsChanged: () async {},
        );
      },
    );
  }
}

/// The catalog must never start a real Google sign-in or delete a calendar, so
/// connecting and disconnecting do nothing here.
class _OfflineCalendarService extends CalendarService {
  _OfflineCalendarService({required super.settings});

  @override
  Future<void> connect() async {}

  @override
  Future<void> disconnect() async {}
}

class _LoadedSettings {
  const _LoadedSettings({
    required this.periods,
    required this.settings,
    required this.notifications,
    required this.calendar,
  });

  final PeriodStore periods;
  final SettingsStore settings;
  final NotificationService notifications;
  final CalendarService calendar;
}
