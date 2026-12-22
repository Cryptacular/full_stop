// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/models/palette.dart';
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

  test('the palette defaults to greyscale', () async {
    final settings = await SettingsStore.load();
    expect(settings.paletteId, monoPalette.id);
    expect(settings.palette, monoPalette);
  });

  test('a chosen palette survives a reload', () async {
    final settings = await SettingsStore.load();
    await settings.setPalette(purplePalette.id);
    expect(settings.paletteId, purplePalette.id);

    final reloaded = await SettingsStore.load();
    expect(reloaded.paletteId, purplePalette.id);
    expect(reloaded.palette, purplePalette);
  });

  test('an unknown stored palette falls back to greyscale', () async {
    SharedPreferences.setMockInitialValues({'theme_palette': 'rainbow'});
    final settings = await SettingsStore.load();
    expect(settings.palette, monoPalette);
  });

  test('setting the same palette twice does not notify', () async {
    final settings = await SettingsStore.load();
    var notifications = 0;
    settings.addListener(() => notifications++);
    await settings.setPalette(monoPalette.id);
    expect(notifications, 0);
    await settings.setPalette(bluePalette.id);
    expect(notifications, 1);
  });

  testWidgets('choosing a palette in Settings changes the theme', (tester) async {
    final periods = await PeriodStore.load();
    final settings = await SettingsStore.load();
    final themes = <ThemeData>[];

    await tester.pumpWidget(
      ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
          theme: buildTheme(settings.palette),
          home: Builder(
            builder: (context) {
              themes.add(Theme.of(context));
              return SettingsScreen(
                periods: periods,
                settings: settings,
                notifications: NotificationService(),
                calendar: CalendarService(settings: settings),
                onNotificationsChanged: () async {},
              );
            },
          ),
        ),
      ),
    );
    expect(themes.last.scaffoldBackgroundColor, monoPalette.background);
    expect(find.byType(SettingsScreen), findsOneWidget);

    final purpleOption = find.text('Purple');
    await tester.scrollUntilVisible(
      purpleOption,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(purpleOption);
    await tester.pumpAndSettle();
    await tester.tap(purpleOption);
    await tester.pumpAndSettle();

    expect(settings.paletteId, purplePalette.id);
    expect(themes.last.scaffoldBackgroundColor, purplePalette.background);
    expect(themes.last.colorScheme.primary, purplePalette.accent);

    // And it is stored for the next launch.
    final reloaded = await SettingsStore.load();
    expect(reloaded.paletteId, purplePalette.id);
  });
}
