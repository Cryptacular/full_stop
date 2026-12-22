// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/screens/home_screen.dart';
import 'package:full_stop/screens/history_screen.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:full_stop/theme.dart';
import 'package:full_stop/models/palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpHome(WidgetTester tester, PeriodStore periods) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: HomeScreen(
          periods: periods,
          settingsScreenBuilder: (_) => const Scaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no records shows the empty state', (tester) async {
    final periods = await PeriodStore.load();
    await pumpHome(tester, periods);

    expect(find.text('No periods logged yet'), findsOneWidget);
    expect(find.text('Period started'), findsOneWidget);
    expect(
      find.text('Log your first period to see an estimate'),
      findsOneWidget,
    );
    expect(find.text('–'), findsOneWidget);
  });

  testWidgets('an open period counts days and offers to finish', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(addDays(today(), -3));
    await pumpHome(tester, periods);

    expect(find.text('Day 4'), findsOneWidget);
    expect(find.text('of your period'), findsOneWidget);
    expect(
      find.text('Estimated finish ${formatShort(addDays(today(), 1))}'),
      findsOneWidget,
    );
    expect(find.text('Period finished'), findsOneWidget);

    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('Day 4')).label,
      'Day 4 of your period',
    );
    semantics.dispose();
  });

  testWidgets('a late estimate says how late', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -40);
    await periods.startPeriod(start);
    await periods.endPeriod(addDays(start, 4));
    await pumpHome(tester, periods);

    expect(find.text('Expected 11 days ago'), findsOneWidget);
  });

  testWidgets('a period from long ago leaves no estimate', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -100);
    await periods.startPeriod(start);
    await periods.endPeriod(addDays(start, 4));
    await pumpHome(tester, periods);

    expect(
      find.text('Log your first period to see an estimate'),
      findsOneWidget,
    );
    expect(find.textContaining('Next period expected'), findsNothing);
    expect(find.textContaining('Based on a typical'), findsNothing);
  });

  testWidgets('home fits at text scale 1.5', (tester) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(addDays(today(), -3));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: HomeScreen(
            periods: periods,
            settingsScreenBuilder: (_) => const Scaffold(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Period finished'), findsOneWidget);
  });

  testWidgets('a period started today is day 1', (tester) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(today());
    await pumpHome(tester, periods);

    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('of your period'), findsOneWidget);
    expect(
      find.text('Estimated finish ${formatShort(addDays(today(), 4))}'),
      findsOneWidget,
    );
  });

  testWidgets('an estimated finish today says so', (tester) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(addDays(today(), -4));
    await pumpHome(tester, periods);

    expect(find.text('Estimated finish today'), findsOneWidget);
  });

  testWidgets('a period past its estimated finish hides the day counter', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -8);
    await periods.startPeriod(start);
    await pumpHome(tester, periods);

    expect(find.text('Day 9'), findsNothing);
    expect(find.text('of your period'), findsNothing);
    expect(find.textContaining('Estimated finish'), findsNothing);
    expect(find.text('Period finished'), findsOneWidget);
    expect(
      find.text(
        'Next period expected in 21 days '
        '(${formatShortNoBreak(addDays(start, 29))})',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a finished period shows no estimated finish', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -10);
    await periods.startPeriod(start);
    await periods.endPeriod(addDays(start, 4));
    await pumpHome(tester, periods);

    expect(find.textContaining('Estimated finish'), findsNothing);
  });

  testWidgets('a finished period offers a start and an estimate', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -5);
    await periods.startPeriod(start);
    await periods.endPeriod(addDays(today(), -1));
    await pumpHome(tester, periods);

    expect(find.text('of your period'), findsNothing);
    expect(find.textContaining('Day '), findsNothing);
    expect(find.text('Period started'), findsOneWidget);
    expect(
      find.text(
        'Next period expected in 24 days '
        '(${formatShortNoBreak(addDays(start, 29))})',
      ),
      findsOneWidget,
    );
    expect(find.text('Based on a typical 29-day cycle'), findsOneWidget);
  });

  testWidgets('an estimate one day away says "in 1 day"', (tester) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(addDays(today(), -28));
    await pumpHome(tester, periods);

    expect(
      find.text(
        'Next period expected in 1 day '
        '(${formatShortNoBreak(addDays(today(), 1))})',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a finished period hides the current-period section', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -10);
    await periods.startPeriod(start);
    await periods.endPeriod(addDays(start, 4));
    await pumpHome(tester, periods);

    expect(find.text('Day 11'), findsNothing);
    expect(find.text('of your period'), findsNothing);
    expect(find.text('No periods logged yet'), findsNothing);
    expect(find.textContaining('Estimated finish'), findsNothing);
  });

  testWidgets('the estimated finish line uses the estimate caption style', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(addDays(today(), -3));
    await pumpHome(tester, periods);

    final finish = tester.widget<Text>(find.textContaining('Estimated finish'));
    final caption = tester.widget<Text>(
      find.text('Based on a typical 29-day cycle'),
    );
    expect(finish.style?.fontSize, caption.style?.fontSize);
    expect(finish.style?.color, caption.style?.color);
  });

  testWidgets('a two-digit day fits a phone screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final periods = await PeriodStore.load();
    // A 14-day average keeps the day counter on screen long enough to reach
    // two digits.
    await periods.addPastPeriod(
      start: addDays(today(), -60),
      end: addDays(today(), -47),
    );
    await periods.startPeriod(addDays(today(), -13));
    await pumpHome(tester, periods);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.text('Day 14')).width,
      lessThanOrEqualTo(390 - 2 * kScreenPadding),
    );
  });

  testWidgets('the History button opens the history screen', (tester) async {
    final periods = await PeriodStore.load();
    await pumpHome(tester, periods);

    expect(find.byTooltip('History'), findsOneWidget);
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.text('Log a past period'), findsOneWidget);
  });
}
