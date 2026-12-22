// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/models/palette.dart';
import 'package:full_stop/theme.dart';
import 'package:full_stop/widgets/palette_option.dart';

import '../widgetbook/main.directories.g.dart';
import '../widgetbook/support/catalog_nodes.dart';

/// Guards the catalog against drifting from Settings: every use case must
/// still show the state its name promises.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final useCases = useCasesOf(directories, 'SettingsScreen');

  /// The text each use case must show, keyed by use case name.
  final expectedText = <String, List<String>>{
    'Notifications off': [
      'Settings',
      'Notifications are off',
      'Allow notifications',
      'Expected period reminder',
      'Late period reminder',
    ],
    'Notifications allowed': [
      'Notifications are allowed',
      'Manage in system settings',
    ],
    'Notifications allowed, reminders off': ['Notifications are allowed'],
    'Google Calendar: not connected': [
      'Add your periods to a calendar called Full Stop',
      'Connect Google Calendar',
    ],
    'Google Calendar: connected': [
      'Connected as you@example.com',
      'Synced',
      'Disconnect',
    ],
    'Google Calendar: connected without an email': ['Connected', 'Synced'],
    'Google Calendar: sync failed': ['Sync failed. Will retry on next change'],
    'Palette: Purple selected': ['Purple'],
  };

  test('every use case has an expectation', () {
    expect(
      useCases.map((useCase) => useCase.name).toSet(),
      expectedText.keys.toSet(),
    );
  });

  /// A tall phone, so the whole scrolling screen is built at once.
  Future<void> pumpUseCase(WidgetTester tester, String name) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final useCase = useCases.firstWhere((useCase) => useCase.name == name);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(monoPalette),
        home: Builder(builder: useCase.builder),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final useCase in useCases) {
    testWidgets('${useCase.name} shows its state', (tester) async {
      await pumpUseCase(tester, useCase.name);

      for (final text in expectedText[useCase.name] ?? const <String>[]) {
        expect(
          find.text(text),
          findsOneWidget,
          reason: '"${useCase.name}" should show "$text"',
        );
      }
    });
  }

  testWidgets('reminder switches are disabled while notifications are off', (
    tester,
  ) async {
    await pumpUseCase(tester, 'Notifications off');

    final switches = tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(switches, hasLength(2));
    expect(switches.every((tile) => tile.onChanged == null), isTrue);
  });

  testWidgets('reminder switches are on and enabled once allowed', (
    tester,
  ) async {
    await pumpUseCase(tester, 'Notifications allowed');

    final switches = tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(switches, hasLength(2));
    expect(
      switches.every((tile) => tile.value && tile.onChanged != null),
      isTrue,
    );
  });

  testWidgets('stored reminders show as off', (tester) async {
    await pumpUseCase(tester, 'Notifications allowed, reminders off');

    final switches = tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(switches, hasLength(2));
    expect(switches.every((tile) => !tile.value), isTrue);
  });

  testWidgets('the stored palette is the selected one', (tester) async {
    await pumpUseCase(tester, 'Palette: Purple selected');

    final purple = tester.widget<PaletteOption>(
      find.widgetWithText(PaletteOption, 'Purple'),
    );
    final greyscale = tester.widget<PaletteOption>(
      find.widgetWithText(PaletteOption, 'Greyscale'),
    );
    expect(purple.selected, isTrue);
    expect(greyscale.selected, isFalse);
  });
}
