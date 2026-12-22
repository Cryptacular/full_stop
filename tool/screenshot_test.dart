// Renders app screens to PNG files.
// ignore_for_file: invalid_use_of_visible_for_testing_member
// Not part of `flutter test` (it lives outside test/); run it with:
//   flutter test --update-goldens tool/screenshot_test.dart
import 'dart:async';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/screens/edit_period_screen.dart';
import 'package:full_stop/screens/history_screen.dart';
import 'package:full_stop/screens/home_screen.dart';
import 'package:full_stop/screens/settings_screen.dart';
import 'package:full_stop/services/calendar_service.dart';
import 'package:full_stop/services/notification_service.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:full_stop/state/settings_store.dart';
import 'package:full_stop/theme.dart';
import 'package:full_stop/models/palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Four finished 30-day cycles. [lastStartDaysAgo] sets the latest start and
/// whether that latest period is still open.
List<Map<String, String?>> _cycles({
  required int lastStartDaysAgo,
  required bool lastIsOpen,
}) {
  final reference = today();
  final records = <Map<String, String?>>[];
  for (var i = 4; i >= 0; i--) {
    final start = addDays(reference, -lastStartDaysAgo - i * 30);
    records.add({
      'start': toIso(start),
      'end': (i == 0 && lastIsOpen) ? null : toIso(addDays(start, 4)),
    });
  }
  return records;
}

Future<void> _loadFonts() async {
  final fontBytes = File('assets/fonts/DMSans.ttf').readAsBytesSync();
  final fontLoader = FontLoader('DMSans')
    ..addFont(Future.value(ByteData.sublistView(fontBytes)));
  await fontLoader.load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.path;
  final iconFont = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (iconFont.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(iconFont.readAsBytesSync())));
    await iconLoader.load();
  }
}

/// The `periods_v1` value for a list of records. An open period has no `end`.
String _recordsJson(List<Map<String, String?>> records) {
  return records.map((record) {
    final end = record['end'];
    return end == null
        ? '{"start":"${record['start']}"}'
        : '{"start":"${record['start']}","end":"$end"}';
  }).join(',');
}

Future<void> _captureHome(
  WidgetTester tester,
  List<Map<String, String?>> records,
  String goldenPath, {
  Palette palette = monoPalette,
}) async {
  SharedPreferences.setMockInitialValues({
    'periods_v1': '[${_recordsJson(records)}]',
  });
  final periods = await PeriodStore.load();

  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(palette),
      home: HomeScreen(
        periods: periods,
        settingsScreenBuilder: (_) => const SizedBox(),
      ),
    ),
  );
  await tester.pumpAndSettle();

  await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenPath));
}

Future<void> _captureSettings(
  WidgetTester tester,
  String goldenPath, {
  Palette palette = monoPalette,
  double scrollBy = 0,
}) async {
  SharedPreferences.setMockInitialValues({'theme_palette': palette.id});
  final periods = await PeriodStore.load();
  final settings = await SettingsStore.load();
  final notifications = NotificationService();
  notifications.permissionGranted.value = true;
  final calendar = CalendarService(settings: settings);

  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(palette),
      home: const Scaffold(),
    ),
  );
  // `push` returns a future that completes only when the route is popped, so
  // it must not be awaited here.
  unawaited(
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(
            builder: (_) => SettingsScreen(
              periods: periods,
              settings: settings,
              notifications: notifications,
              calendar: calendar,
              onNotificationsChanged: () async {},
            ),
          ),
        ),
  );
  await tester.pumpAndSettle();

  if (scrollBy != 0) {
    await tester.drag(find.byType(ListView), Offset(0, -scrollBy));
    await tester.pumpAndSettle();
  }

  await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenPath));
}

Future<void> _captureHistory(
  WidgetTester tester,
  String goldenPath, {
  Palette palette = monoPalette,
  bool editor = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'periods_v1':
        '[${_recordsJson(_cycles(lastStartDaysAgo: 12, lastIsOpen: false))}]',
  });
  final periods = await PeriodStore.load();

  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(palette),
      home: editor
          ? EditPeriodScreen(store: periods, record: periods.records.last)
          : HistoryScreen(periods: periods),
    ),
  );
  await tester.pumpAndSettle();

  await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenPath));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('home, on period', (tester) async {
    await _captureHome(
      tester,
      _cycles(lastStartDaysAgo: 3, lastIsOpen: true),
      '../screenshots/home.png',
    );
  });

  testWidgets('home, period not started', (tester) async {
    await _captureHome(
      tester,
      _cycles(lastStartDaysAgo: 12, lastIsOpen: false),
      '../screenshots/home-not-started.png',
    );
  });

  testWidgets('settings, palette selector', (tester) async {
    await _captureSettings(
      tester,
      '../screenshots/settings.png',
      scrollBy: 470,
    );
  });

  testWidgets('settings, purple palette', (tester) async {
    await _captureSettings(
      tester,
      '../screenshots/settings-purple.png',
      palette: purplePalette,
      scrollBy: 470,
    );
  });

  testWidgets('home, cream and teal', (tester) async {
    await _captureHome(
      tester,
      _cycles(lastStartDaysAgo: 3, lastIsOpen: true),
      '../screenshots/home-cream-teal.png',
      palette: creamTealPalette,
    );
  });

  testWidgets('home, dark grey and orange', (tester) async {
    await _captureHome(
      tester,
      _cycles(lastStartDaysAgo: 12, lastIsOpen: false),
      '../screenshots/home-dark-orange.png',
      palette: darkOrangePalette,
    );
  });

  testWidgets('history', (tester) async {
    await _captureHistory(tester, '../screenshots/history.png');
  });

  testWidgets('history, edit a period', (tester) async {
    await _captureHistory(
      tester,
      '../screenshots/history-edit.png',
      editor: true,
    );
  });
}
