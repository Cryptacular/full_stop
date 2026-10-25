import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/theme.dart';

bool _isGrey(Color color) => color.r == color.g && color.g == color.b;

void main() {
  testWidgets('switch and progress indicator resolve to greys', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Column(
            children: [
              Switch(value: true, onChanged: (_) {}),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    final theme = buildTheme();
    final switchTheme = theme.switchTheme;
    final stateSets = <Set<WidgetState>>[
      <WidgetState>{},
      <WidgetState>{WidgetState.selected},
      <WidgetState>{WidgetState.disabled},
      <WidgetState>{WidgetState.disabled, WidgetState.selected},
    ];
    for (final states in stateSets) {
      expect(_isGrey(switchTheme.thumbColor!.resolve(states)!), isTrue);
      expect(_isGrey(switchTheme.trackColor!.resolve(states)!), isTrue);
      expect(_isGrey(switchTheme.trackOutlineColor!.resolve(states)!), isTrue);
    }

    expect(_isGrey(theme.progressIndicatorTheme.color!), isTrue);
    expect(_isGrey(theme.colorScheme.surfaceTint), isTrue);
  });

  test('every palette colour is greyscale', () {
    for (final color in [ink, grey700, grey500, grey300, grey100, white]) {
      expect(_isGrey(color), isTrue);
    }
  });

  test('the date picker uses greys', () {
    final picker = buildTheme().datePickerTheme;
    expect(_isGrey(picker.backgroundColor!), isTrue);
    expect(_isGrey(picker.headerBackgroundColor!), isTrue);
    expect(_isGrey(picker.headerForegroundColor!), isTrue);
    expect(
      _isGrey(picker.dayForegroundColor!.resolve({WidgetState.selected})!),
      isTrue,
    );
  });
}
