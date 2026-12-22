// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/models/palette.dart';
import 'package:full_stop/theme.dart';
import 'package:widgetbook/widgetbook.dart';

/// Controls shared by every use case: the six app palettes, phone-sized
/// viewports and a text scale slider for checking large text.
List<WidgetbookAddon> catalogAddons() => [
  ThemeAddon<Palette>(
    themes: [
      for (final palette in palettes)
        WidgetbookTheme(name: palette.name, data: palette),
    ],
    themeBuilder: (context, palette, child) =>
        Theme(data: buildTheme(palette), child: child),
  ),
  ViewportAddon([
    Viewports.none,
    IosViewports.iPhoneSE,
    IosViewports.iPhone12,
    AndroidViewports.samsungGalaxyS20,
  ]),
  TextScaleAddon(),
];
