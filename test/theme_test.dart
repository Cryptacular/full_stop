// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/models/palette.dart';
import 'package:full_stop/theme.dart';

/// WCAG contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('every palette is readable', () {
    for (final palette in palettes) {
      expect(
        _contrast(palette.foreground, palette.background),
        greaterThan(7),
        reason: '${palette.id}: text on background',
      );
      expect(
        _contrast(palette.muted, palette.background),
        greaterThan(4.5),
        reason: '${palette.id}: secondary text on background',
      );
      expect(
        _contrast(palette.accent, palette.onAccent),
        greaterThan(4.5),
        reason: '${palette.id}: on-accent text',
      );
    }
  });

  test('every palette has a unique id and name', () {
    expect(palettes.map((p) => p.id).toSet(), hasLength(palettes.length));
    expect(palettes.map((p) => p.name).toSet(), hasLength(palettes.length));
    expect(palettes.first, defaultPalette);
  });

  test('an unknown stored id falls back to the default palette', () {
    expect(paletteById('nope'), defaultPalette);
    expect(paletteById(null), defaultPalette);
    expect(paletteById(purplePalette.id), purplePalette);
  });

  test('the theme uses the palette colours', () {
    for (final palette in palettes) {
      final theme = buildTheme(palette);
      final reason = palette.id;
      expect(theme.scaffoldBackgroundColor, palette.background, reason: reason);
      expect(theme.canvasColor, palette.background, reason: reason);
      expect(theme.colorScheme.primary, palette.accent, reason: reason);
      expect(theme.colorScheme.surface, palette.surface, reason: reason);
      expect(theme.colorScheme.brightness, palette.brightness, reason: reason);
      expect(theme.appBarTheme.backgroundColor, palette.background,
          reason: reason);
      expect(theme.appBarTheme.foregroundColor, palette.foreground,
          reason: reason);
      expect(theme.progressIndicatorTheme.color, palette.accent,
          reason: reason);
      expect(theme.datePickerTheme.backgroundColor, palette.surface,
          reason: reason);
      expect(theme.datePickerTheme.headerBackgroundColor, palette.background,
          reason: reason);
      expect(theme.snackBarTheme.backgroundColor, palette.foreground,
          reason: reason);
      expect(
        theme.switchTheme.trackColor!.resolve({WidgetState.selected}),
        palette.accent,
        reason: reason,
      );
      expect(
        theme.switchTheme.trackColor!.resolve({}),
        palette.border,
        reason: reason,
      );
      expect(
        theme.filledButtonTheme.style!.backgroundColor!.resolve({}),
        palette.accent,
        reason: reason,
      );
      expect(
        theme.outlinedButtonTheme.style!.backgroundColor!.resolve({}),
        palette.surface,
        reason: reason,
      );
      expect(
        theme.datePickerTheme.dayBackgroundColor!.resolve({WidgetState.selected}),
        palette.accent,
        reason: reason,
      );
    }
  });

  testWidgets('a dark palette builds a switch and a progress indicator',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(darkOrangePalette),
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
  });
}
