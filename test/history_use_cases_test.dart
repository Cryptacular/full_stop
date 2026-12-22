// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/models/palette.dart';
import 'package:full_stop/theme.dart';

import '../widgetbook/main.directories.g.dart';
import '../widgetbook/support/catalog_nodes.dart';

/// Guards the catalog against drifting from History: every use case must still
/// show the state its name promises.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final useCases = useCasesOf(directories, 'HistoryScreen');

  /// A finished period that starts [startOffset] days from today and lasts
  /// [length] days, as History prints it.
  String rangeLabel(int startOffset, {int length = 5}) =>
      '${formatMedium(addDays(today(), startOffset))} – '
      '${formatMedium(addDays(today(), startOffset + length - 1))}';

  /// The text each use case must show, keyed by use case name.
  final expectedText = <String, List<String>>{
    'Empty: no periods logged': [
      'History',
      'No periods logged yet.',
      'Log a past period',
    ],
    'One finished period': [rangeLabel(-10), '5 days'],
    'Several finished periods, newest first': [rangeLabel(-10)],
    'Open period: ongoing': [
      '${formatMedium(addDays(today(), -3))} – ongoing',
      'Ongoing',
    ],
    'Open period: past its estimated finish': [rangeLabel(-9)],
    'Long list: eight periods': [rangeLabel(-10, length: 3)],
  };

  test('every use case has an expectation', () {
    expect(
      useCases.map((useCase) => useCase.name).toSet(),
      expectedText.keys.toSet(),
    );
  });

  for (final useCase in useCases) {
    testWidgets('${useCase.name} shows its state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(monoPalette),
          home: Builder(builder: useCase.builder),
        ),
      );
      await tester.pumpAndSettle();

      for (final text in expectedText[useCase.name] ?? const <String>[]) {
        expect(
          find.text(text),
          findsOneWidget,
          reason: '"${useCase.name}" should show "$text"',
        );
      }
    });
  }

  testWidgets('several periods are listed newest first', (tester) async {
    final useCase = useCases.firstWhere(
      (useCase) => useCase.name == 'Several finished periods, newest first',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: Builder(builder: useCase.builder),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5 days'), findsNWidgets(3));
    expect(
      tester.getTopLeft(find.text(rangeLabel(-10))).dy,
      lessThan(tester.getTopLeft(find.text(rangeLabel(-66))).dy),
    );
  });

  testWidgets('an overdue open period shows an end date, not "ongoing"', (
    tester,
  ) async {
    final useCase = useCases.firstWhere(
      (useCase) => useCase.name == 'Open period: past its estimated finish',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: Builder(builder: useCase.builder),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ongoing'), findsNothing);
    expect(find.text('5 days'), findsNWidgets(2));
  });

  testWidgets('the long list scrolls down to the oldest period', (
    tester,
  ) async {
    final useCase = useCases.firstWhere(
      (useCase) => useCase.name == 'Long list: eight periods',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: Builder(builder: useCase.builder),
      ),
    );
    await tester.pumpAndSettle();

    final oldest = rangeLabel(-10 - 7 * 28, length: 6);
    expect(find.text(oldest), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();

    expect(find.text(oldest), findsOneWidget);
    expect(find.text('6 days'), findsWidgets);
  });
}
