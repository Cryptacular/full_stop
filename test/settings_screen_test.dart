import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/screens/settings_screen.dart';
import 'package:full_stop/services/calendar_service.dart';
import 'package:full_stop/services/notification_service.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:full_stop/state/settings_store.dart';
import 'package:full_stop/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('connect explains that Google is not configured', (tester) async {
    final periods = await PeriodStore.load();
    final settings = await SettingsStore.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: SettingsScreen(
          periods: periods,
          settings: settings,
          notifications: NotificationService(),
          calendar: CalendarService(settings: settings),
          onNotificationsChanged: () async {},
        ),
      ),
    );

    final connectButton = find.text('Connect Google Calendar');
    await tester.ensureVisible(connectButton);
    await tester.pumpAndSettle();
    await tester.tap(connectButton);
    await tester.pumpAndSettle();

    expect(find.text('Google sign-in is not set up yet'), findsOneWidget);
  });
}
