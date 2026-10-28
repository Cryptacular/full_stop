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
    expect(find.text('Log your first period to see an estimate'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
  });

  testWidgets('an open period counts days and offers to finish', (tester) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(addDays(today(), -3));
    await pumpHome(tester, periods);

    expect(find.text('3'), findsOneWidget);
    expect(find.text('3 days since your period started'), findsOneWidget);
    expect(
      find.text('Estimated finish ${formatShort(addDays(today(), 1))}'),
      findsOneWidget,
    );
    expect(find.text('Period finished'), findsOneWidget);

    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('3')).label,
      '3 days since your period started',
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

  testWidgets('a period started today says so', (tester) async {
    final periods = await PeriodStore.load();
    await periods.startPeriod(today());
    await pumpHome(tester, periods);

    expect(find.text('0'), findsOneWidget);
    expect(find.text('Your period started today'), findsOneWidget);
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

  testWidgets('a period running long says the estimate has passed', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -8);
    await periods.startPeriod(start);
    await pumpHome(tester, periods);

    expect(
      find.text('Estimated finish was ${formatShort(addDays(start, 4))}'),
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

  testWidgets('a finished period offers a start and an estimate', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -5);
    await periods.startPeriod(start);
    await periods.endPeriod(addDays(today(), -1));
    await pumpHome(tester, periods);

    expect(find.text('5'), findsOneWidget);
    expect(find.text('Period started'), findsOneWidget);
    expect(find.textContaining('Next period expected around'), findsOneWidget);
    expect(find.text('Based on a typical 29-day cycle'), findsOneWidget);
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
