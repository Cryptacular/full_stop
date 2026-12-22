// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/models/reminder_group.dart';
import 'package:full_stop/models/reminder_type.dart';
import 'package:full_stop/screens/settings_screen.dart';
import 'package:full_stop/services/calendar_service.dart';
import 'package:full_stop/services/notification_service.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:full_stop/state/settings_store.dart';
import 'package:full_stop/theme.dart';
import 'package:full_stop/models/palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('connect explains that Google sign-in is not available',
      (tester) async {
    final periods = await PeriodStore.load();
    final settings = await SettingsStore.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: SettingsScreen(
          periods: periods,
          settings: settings,
          notifications: NotificationService(),
          calendar: _UnavailableCalendar(settings: settings),
          onNotificationsChanged: () async {},
        ),
      ),
    );

    final connectButton = find.text('Connect Google Calendar');
    await tester.scrollUntilVisible(
      connectButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(connectButton);
    await tester.pumpAndSettle();
    await tester.tap(connectButton);
    await tester.pumpAndSettle();

    expect(find.text('Google sign-in is not set up yet'), findsOneWidget);
  });

  testWidgets('shows one switch for every reminder group', (tester) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final periods = await PeriodStore.load();
    final settings = await SettingsStore.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: SettingsScreen(
          periods: periods,
          settings: settings,
          notifications: NotificationService(),
          calendar: CalendarService(settings: settings),
          onNotificationsChanged: () async {},
        ),
      ),
    );

    expect(
      find.byType(SwitchListTile),
      findsNWidgets(ReminderGroup.values.length),
    );
    for (final group in ReminderGroup.values) {
      expect(find.text(group.label), findsOneWidget);
    }
    expect(find.text('Period finished reminder'), findsNothing);
  });

  testWidgets('one switch turns a whole group on and off', (tester) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final periods = await PeriodStore.load();
    final settings = await SettingsStore.load();
    final notifications = NotificationService()
      ..permissionGranted.value = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: SettingsScreen(
          periods: periods,
          settings: settings,
          notifications: notifications,
          calendar: CalendarService(settings: settings),
          onNotificationsChanged: () async {},
        ),
      ),
    );

    await tester.tap(find.text(ReminderGroup.latePeriod.label));
    await tester.pumpAndSettle();

    expect(settings.isEnabled(ReminderType.twoDaysLate), isFalse);
    expect(settings.isEnabled(ReminderType.fiveDaysLate), isFalse);
    expect(settings.isEnabled(ReminderType.dayOf), isTrue);
  });
}

/// Behaves like an app with no Google client IDs, whatever `lib/config.dart`
/// happens to contain.
class _UnavailableCalendar extends CalendarService {
  _UnavailableCalendar({required super.settings});

  @override
  Future<void> connect() async {
    throw StateError('not configured');
  }
}
