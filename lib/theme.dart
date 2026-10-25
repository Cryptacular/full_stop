import 'package:flutter/material.dart';

/// Greyscale palette. No hue is used anywhere in the app.
const Color ink = Color(0xFF111111);
const Color grey700 = Color(0xFF555555);
const Color grey500 = Color(0xFF8A8A8A);
const Color grey300 = Color(0xFFD0D0D0);
const Color grey100 = Color(0xFFF2F2F2);
const Color white = Color(0xFFFFFFFF);

/// Font family bundled in `assets/fonts`.
const String kFontFamily = 'DMSans';

const double kScreenPadding = 32;
const double kSpaceBetweenGroups = 24;
const double kSpaceWithinGroup = 16;
const double kButtonHeight = 64;
const double kButtonRadius = 24;

ThemeData buildTheme() {
  final colorScheme = const ColorScheme(
    brightness: Brightness.light,
    primary: ink,
    onPrimary: white,
    secondary: ink,
    onSecondary: white,
    error: ink,
    onError: white,
    surface: white,
    onSurface: ink,
    surfaceTint: Colors.transparent,
    onSurfaceVariant: grey700,
    outline: grey300,
    outlineVariant: grey300,
    shadow: Colors.transparent,
    scrim: ink,
    inverseSurface: ink,
    onInverseSurface: white,
    inversePrimary: grey300,
    surfaceContainerHighest: grey100,
  );

  final textTheme = const TextTheme(
    displayLarge: TextStyle(fontSize: 120, fontWeight: FontWeight.w300, height: 1),
    displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
    titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 18),
    bodyMedium: TextStyle(fontSize: 16),
    bodySmall: TextStyle(fontSize: 16),
    labelLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
  ).apply(
    bodyColor: ink,
    displayColor: ink,
    fontFamily: kFontFamily,
  );

  final secondaryTextTheme = textTheme.copyWith(
    bodyMedium: textTheme.bodyMedium?.copyWith(color: grey700),
    bodySmall: textTheme.bodySmall?.copyWith(color: grey500),
  );

  const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: kFontFamily,
    scaffoldBackgroundColor: grey100,
    canvasColor: grey100,
    disabledColor: grey300,
    dividerColor: grey300,
    splashFactory: InkRipple.splashFactory,
    textTheme: secondaryTextTheme,
    primaryTextTheme: secondaryTextTheme,
    iconTheme: const IconThemeData(color: ink, size: 28),
    appBarTheme: AppBarTheme(
      backgroundColor: grey100,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineMedium,
      iconTheme: const IconThemeData(color: ink, size: 28),
      actionsIconTheme: const IconThemeData(color: ink, size: 28),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: white,
        disabledBackgroundColor: grey300,
        disabledForegroundColor: white,
        minimumSize: const Size.fromHeight(kButtonHeight),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: white,
        foregroundColor: ink,
        disabledForegroundColor: grey500,
        side: const BorderSide(color: grey300, width: 1),
        minimumSize: const Size.fromHeight(kButtonHeight),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: grey700,
        textStyle: textTheme.bodyLarge,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return white;
        }
        return states.contains(WidgetState.selected) ? white : grey500;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return grey100;
        }
        return states.contains(WidgetState.selected) ? ink : grey300;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return grey300;
        }
        return states.contains(WidgetState.selected) ? ink : grey500;
      }),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: white,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)),
      ),
      titleTextStyle: textTheme.titleMedium,
      contentTextStyle: textTheme.bodyMedium,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: white,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: grey100,
      headerForegroundColor: ink,
      headerHeadlineStyle: textTheme.headlineMedium,
      headerHelpStyle: secondaryTextTheme.bodyMedium,
      weekdayStyle: secondaryTextTheme.bodyMedium,
      dayStyle: textTheme.bodyLarge,
      yearStyle: textTheme.bodyLarge,
      dividerColor: grey300,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)),
      ),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return grey300;
        }
        if (states.contains(WidgetState.selected)) {
          return white;
        }
        return ink;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? ink : Colors.transparent;
      }),
      todayForegroundColor: const WidgetStatePropertyAll<Color>(ink),
      todayBorder: const BorderSide(color: ink, width: 1),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return grey300;
        }
        if (states.contains(WidgetState.selected)) {
          return white;
        }
        return ink;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? ink : Colors.transparent;
      }),
      rangeSelectionBackgroundColor: grey100,
      rangePickerBackgroundColor: grey100,
      rangePickerHeaderBackgroundColor: grey100,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: white),
      actionTextColor: grey300,
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      insetPadding: const EdgeInsets.all(kSpaceWithinGroup),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: ink),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: white,
      hourMinuteColor: grey100,
      dialBackgroundColor: grey100,
      dialHandColor: ink,
      entryModeIconColor: ink,
      helpTextStyle: secondaryTextTheme.bodyMedium,
    ),
  );
}
