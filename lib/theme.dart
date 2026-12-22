// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'models/palette.dart';

/// Font family bundled in `assets/fonts`.
const String kFontFamily = 'DMSans';

const double kScreenPadding = 32;
const double kSpaceBetweenGroups = 24;
const double kSpaceBetweenSections = 48;
const double kSpaceWithinGroup = 16;
const double kButtonHeight = 64;
const double kButtonRadius = 24;

/// Builds the whole app theme from [palette]. Nothing falls back to a Material
/// default colour, so a palette change is visible on every screen and dialog.
ThemeData buildTheme(Palette palette) {
  final colorScheme = ColorScheme(
    brightness: palette.brightness,
    primary: palette.accent,
    onPrimary: palette.onAccent,
    secondary: palette.accent,
    onSecondary: palette.onAccent,
    error: palette.accent,
    onError: palette.onAccent,
    surface: palette.surface,
    onSurface: palette.foreground,
    surfaceTint: Colors.transparent,
    onSurfaceVariant: palette.muted,
    outline: palette.border,
    outlineVariant: palette.border,
    shadow: Colors.transparent,
    scrim: palette.foreground,
    inverseSurface: palette.foreground,
    onInverseSurface: palette.background,
    inversePrimary: palette.border,
    surfaceContainerHighest: palette.background,
  );

  final textTheme = const TextTheme(
    displayLarge: TextStyle(fontSize: 80, fontWeight: FontWeight.w300, height: 1),
    displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
    titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 18),
    bodyMedium: TextStyle(fontSize: 16),
    bodySmall: TextStyle(fontSize: 16),
    labelLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
  ).apply(
    bodyColor: palette.foreground,
    displayColor: palette.foreground,
    fontFamily: kFontFamily,
  );

  final secondaryTextTheme = textTheme.copyWith(
    bodyMedium: textTheme.bodyMedium?.copyWith(color: palette.muted),
    bodySmall: textTheme.bodySmall?.copyWith(color: palette.faint),
  );

  const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: kFontFamily,
    scaffoldBackgroundColor: palette.background,
    canvasColor: palette.background,
    disabledColor: palette.border,
    dividerColor: palette.border,
    splashFactory: InkRipple.splashFactory,
    textTheme: secondaryTextTheme,
    primaryTextTheme: secondaryTextTheme,
    iconTheme: IconThemeData(color: palette.foreground, size: 28),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineMedium,
      iconTheme: IconThemeData(color: palette.foreground, size: 28),
      actionsIconTheme: IconThemeData(color: palette.foreground, size: 28),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        disabledBackgroundColor: palette.border,
        disabledForegroundColor: palette.muted,
        minimumSize: const Size.fromHeight(kButtonHeight),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: palette.surface,
        foregroundColor: palette.foreground,
        disabledForegroundColor: palette.faint,
        side: BorderSide(color: palette.border, width: 1),
        minimumSize: const Size.fromHeight(kButtonHeight),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.muted,
        textStyle: textTheme.bodyLarge,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return palette.surface;
        }
        return states.contains(WidgetState.selected)
            ? palette.onAccent
            : palette.faint;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return palette.background;
        }
        return states.contains(WidgetState.selected)
            ? palette.accent
            : palette.border;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return palette.border;
        }
        return states.contains(WidgetState.selected)
            ? palette.accent
            : palette.faint;
      }),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)),
      ),
      titleTextStyle: textTheme.titleMedium,
      contentTextStyle: textTheme.bodyMedium,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: palette.background,
      headerForegroundColor: palette.foreground,
      headerHeadlineStyle: textTheme.headlineMedium,
      headerHelpStyle: secondaryTextTheme.bodyMedium,
      weekdayStyle: secondaryTextTheme.bodyMedium,
      dayStyle: textTheme.bodyLarge,
      yearStyle: textTheme.bodyLarge,
      dividerColor: palette.border,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)),
      ),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return palette.faint;
        }
        if (states.contains(WidgetState.selected)) {
          return palette.onAccent;
        }
        return palette.foreground;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? palette.accent
            : Colors.transparent;
      }),
      todayForegroundColor: WidgetStatePropertyAll<Color>(palette.foreground),
      todayBorder: BorderSide(color: palette.foreground, width: 1),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return palette.faint;
        }
        if (states.contains(WidgetState.selected)) {
          return palette.onAccent;
        }
        return palette.foreground;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? palette.accent
            : Colors.transparent;
      }),
      rangeSelectionBackgroundColor: palette.background,
      rangePickerBackgroundColor: palette.background,
      rangePickerHeaderBackgroundColor: palette.background,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.foreground,
      contentTextStyle:
          textTheme.bodyMedium?.copyWith(color: palette.background),
      actionTextColor: palette.border,
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      insetPadding: const EdgeInsets.all(kSpaceWithinGroup),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.accent),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: palette.surface,
      hourMinuteColor: palette.background,
      dialBackgroundColor: palette.background,
      dialHandColor: palette.accent,
      entryModeIconColor: palette.foreground,
      helpTextStyle: secondaryTextTheme.bodyMedium,
    ),
  );
}
