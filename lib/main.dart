// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app.dart';
import 'services/calendar_service.dart';
import 'services/notification_service.dart';
import 'state/period_store.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final periods = await PeriodStore.load();
  final settings = await SettingsStore.load();
  final notifications = NotificationService();
  final calendar = CalendarService(settings: settings);
  runApp(
    App(
      periods: periods,
      settings: settings,
      notifications: notifications,
      calendar: calendar,
    ),
  );
}
