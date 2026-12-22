// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/models/palette.dart';
import 'package:full_stop/theme.dart';

import '../widgetbook/main.directories.g.dart';
import '../widgetbook/support/catalog_nodes.dart';

/// Guards the catalog against drifting from Home: every use case must still
/// show the state its name promises.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final useCases = useCasesOf(directories, 'HomeScreen');

  /// The text each use case must show, keyed by use case name.
  final expectedText = <String, List<String>>{
    'Empty: no periods logged': [
      'No periods logged yet',
      'Log your first period to see an estimate',
      'Period started',
    ],
    'On period: day 1': [
      'Day 1',
      'of your period',
      'Estimated finish ${formatShort(addDays(today(), 4))}',
      'Next period expected in 29 days '
          '(${formatShortNoBreak(addDays(today(), 29))})',
      'Based on a typical 29-day cycle',
      'Period finished',
    ],
    'On period: day 4 of a 28-day cycle': [
      'Day 4',
      'Estimated finish ${formatShort(addDays(today(), 1))}',
      'Next period expected in 25 days '
          '(${formatShortNoBreak(addDays(today(), 25))})',
      'Based on your last 3 cycles',
    ],
    'On period: estimated finish today': ['Day 5', 'Estimated finish today'],
    'On period: past the estimated finish': [
      'Next period expected in 20 days '
          '(${formatShortNoBreak(addDays(today(), 20))})',
      'Period finished',
    ],
    'Finished: next period in 18 days': [
      'Next period expected in 18 days '
          '(${formatShortNoBreak(addDays(today(), 18))})',
      'Based on your last cycle',
      'Period started',
    ],
    'Finished: next period expected today': ['Expected today'],
    'Finished: next period overdue': ['Expected 3 days ago'],
    'Finished: too old to predict': [
      'Log your first period to see an estimate',
    ],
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

  testWidgets('the layouts that hide the day counter show no day number', (
    tester,
  ) async {
    const names = {
      'On period: past the estimated finish',
      'Finished: next period in 18 days',
      'Finished: next period expected today',
      'Finished: next period overdue',
      'Finished: too old to predict',
    };
    for (final useCase in useCases.where(
      (useCase) => names.contains(useCase.name),
    )) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(monoPalette),
          home: Builder(builder: useCase.builder),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Day '), findsNothing);
      expect(find.text('of your period'), findsNothing);
    }
  });
}
