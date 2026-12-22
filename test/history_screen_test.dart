// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/models/palette.dart';
import 'package:full_stop/screens/edit_period_screen.dart';
import 'package:full_stop/screens/history_screen.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:full_stop/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpHistory(WidgetTester tester, PeriodStore periods) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: HistoryScreen(periods: periods),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an empty history says so and offers to add a period',
      (tester) async {
    final periods = await PeriodStore.load();
    await pumpHistory(tester, periods);

    expect(find.text('History'), findsOneWidget);
    expect(find.text('No periods logged yet.'), findsOneWidget);
    expect(find.text('Log a past period'), findsOneWidget);
  });

  testWidgets('lists periods newest first with their dates', (tester) async {
    final periods = await PeriodStore.load();
    final olderStart = addDays(today(), -40);
    final newerStart = addDays(today(), -10);
    await periods.addPastPeriod(
      start: olderStart,
      end: addDays(olderStart, 4),
    );
    await periods.addPastPeriod(
      start: newerStart,
      end: addDays(newerStart, 4),
    );
    await pumpHistory(tester, periods);

    final newer = '${formatMedium(newerStart)} – '
        '${formatMedium(addDays(newerStart, 4))}';
    final older = '${formatMedium(olderStart)} – '
        '${formatMedium(addDays(olderStart, 4))}';
    expect(find.text(newer), findsOneWidget);
    expect(find.text(older), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(newer)).dy,
      lessThan(tester.getTopLeft(find.text(older)).dy),
    );
    expect(find.text('5 days'), findsNWidgets(2));
  });

  testWidgets('shows an open period as ongoing', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -3);
    await periods.startPeriod(start);
    await pumpHistory(tester, periods);

    expect(find.text('${formatMedium(start)} – ongoing'), findsOneWidget);
    expect(find.text('Ongoing'), findsOneWidget);
  });

  testWidgets('an open period past its estimate shows an end date', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -8);
    await periods.startPeriod(start);
    await pumpHistory(tester, periods);

    final end = addDays(start, 4);
    expect(
      find.text('${formatMedium(start)} – ${formatMedium(end)}'),
      findsOneWidget,
    );
    expect(find.text('5 days'), findsOneWidget);
    expect(find.text('Ongoing'), findsNothing);
  });

  testWidgets('tapping a period opens it for editing', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -12);
    final end = addDays(start, 4);
    await periods.addPastPeriod(start: start, end: end);
    await pumpHistory(tester, periods);

    await tester.tap(find.text('${formatMedium(start)} – ${formatMedium(end)}'));
    await tester.pumpAndSettle();

    expect(find.byType(EditPeriodScreen), findsOneWidget);
    expect(find.text('Edit period'), findsOneWidget);
    expect(find.text(formatLong(start)), findsOneWidget);
    expect(find.text(formatLong(end)), findsOneWidget);
  });

  testWidgets('logging a past period adds it', (tester) async {
    final periods = await PeriodStore.load();
    await pumpHistory(tester, periods);

    await tester.tap(find.text('Log a past period'));
    await tester.pumpAndSettle();

    expect(find.byType(EditPeriodScreen), findsOneWidget);
    expect(find.text('Choose a date'), findsNWidgets(2));

    // Save is disabled until a start date is chosen.
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.tap(find.text('Choose a date').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(periods.records, hasLength(1));
    expect(periods.records.single.start, today());
    expect(periods.records.single.end, today());
  });

  testWidgets('deleting a period asks first and can be cancelled', (
    tester,
  ) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -12);
    await periods.addPastPeriod(start: start, end: addDays(start, 4));
    await pumpHistory(tester, periods);

    await tester.tap(find.byTooltip('Delete period'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this period?'), findsOneWidget);
    expect(
      find.textContaining('will be removed from your history'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this period?'), findsNothing);
    expect(periods.records, hasLength(1));
  });

  testWidgets('confirming the dialog deletes the period', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -12);
    await periods.addPastPeriod(start: start, end: addDays(start, 4));
    await pumpHistory(tester, periods);

    await tester.tap(find.byTooltip('Delete period'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this period?'), findsNothing);
    expect(find.text('No periods logged yet.'), findsOneWidget);
    expect(periods.records, isEmpty);
  });

  testWidgets('an edited period can be saved without changes', (tester) async {
    final periods = await PeriodStore.load();
    final start = addDays(today(), -12);
    final end = addDays(start, 4);
    await periods.addPastPeriod(start: start, end: end);
    await pumpHistory(tester, periods);

    await tester.tap(find.text('${formatMedium(start)} – ${formatMedium(end)}'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(periods.records.single.start, start);
    expect(periods.records.single.end, end);
  });
}
