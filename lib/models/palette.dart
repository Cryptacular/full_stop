// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// A colour palette for the whole app.
///
/// Every palette is described by the three colours the human picks in Settings
/// — [background], [foreground] and [accent] — plus a few supporting shades so
/// that every surface, border and disabled state stays readable.
class Palette {
  const Palette({
    required this.id,
    required this.name,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.foreground,
    required this.muted,
    required this.faint,
    required this.border,
    required this.accent,
    required this.onAccent,
  });

  /// Stored in `shared_preferences`; never shown.
  final String id;

  /// Shown next to the swatches in Settings.
  final String name;

  final Brightness brightness;

  /// Scaffold, app bar and date picker header.
  final Color background;

  /// Cards, outlined buttons, dialogs.
  final Color surface;

  /// Body text and icons.
  final Color foreground;

  /// Secondary text.
  final Color muted;

  /// Disabled text and unselected switch thumbs.
  final Color faint;

  /// Outlines, dividers, disabled fills.
  final Color border;

  /// Primary buttons, selected switches, the selected date.
  final Color accent;

  /// Text and icons drawn on top of [accent].
  final Color onAccent;
}

/// Default palette (the original greyscale design).
const Palette monoPalette = Palette(
  id: 'mono',
  name: 'Greyscale',
  brightness: Brightness.light,
  background: Color(0xFFF2F2F2),
  surface: Color(0xFFFFFFFF),
  foreground: Color(0xFF111111),
  muted: Color(0xFF555555),
  faint: Color(0xFF8A8A8A),
  border: Color(0xFFD0D0D0),
  accent: Color(0xFF111111),
  onAccent: Color(0xFFFFFFFF),
);

const Palette creamTealPalette = Palette(
  id: 'cream_teal',
  name: 'Cream & teal',
  brightness: Brightness.light,
  background: Color(0xFFF6F1E3),
  surface: Color(0xFFFFFDF7),
  foreground: Color(0xFF2B2A26),
  muted: Color(0xFF5D594E),
  faint: Color(0xFF8C8779),
  border: Color(0xFFDCD5C3),
  accent: Color(0xFF1F6F6B),
  onAccent: Color(0xFFFFFFFF),
);

const Palette darkOrangePalette = Palette(
  id: 'dark_orange',
  name: 'Dark grey & orange',
  brightness: Brightness.dark,
  background: Color(0xFF23272B),
  surface: Color(0xFF2C3136),
  foreground: Color(0xFFF4EEE2),
  muted: Color(0xFFC4BEB2),
  faint: Color(0xFF938E84),
  border: Color(0xFF444A50),
  accent: Color(0xFFE08A45),
  onAccent: Color(0xFF1E2226),
);

const Palette purplePalette = Palette(
  id: 'purple',
  name: 'Purple',
  brightness: Brightness.light,
  background: Color(0xFFF2EDF7),
  surface: Color(0xFFFBF8FE),
  foreground: Color(0xFF2C2140),
  muted: Color(0xFF5A4A73),
  faint: Color(0xFF8B7DA3),
  border: Color(0xFFDBD0E7),
  accent: Color(0xFF6A4C99),
  onAccent: Color(0xFFFFFFFF),
);

const Palette bluePalette = Palette(
  id: 'blue',
  name: 'Blue',
  brightness: Brightness.light,
  background: Color(0xFFECF1F6),
  surface: Color(0xFFF8FBFD),
  foreground: Color(0xFF16263A),
  muted: Color(0xFF40586F),
  faint: Color(0xFF7C92A7),
  border: Color(0xFFCBD7E3),
  accent: Color(0xFF2B5F8C),
  onAccent: Color(0xFFFFFFFF),
);

const Palette maroonPalette = Palette(
  id: 'maroon',
  name: 'Maroon',
  brightness: Brightness.light,
  background: Color(0xFFF5EAE9),
  surface: Color(0xFFFDF7F6),
  foreground: Color(0xFF341A1C),
  muted: Color(0xFF6B4547),
  faint: Color(0xFF9C7C7D),
  border: Color(0xFFE0CDCB),
  accent: Color(0xFF7E2B36),
  onAccent: Color(0xFFFFFFFF),
);

/// Every palette, in the order shown in Settings.
const List<Palette> palettes = [
  monoPalette,
  creamTealPalette,
  darkOrangePalette,
  purplePalette,
  bluePalette,
  maroonPalette,
];

/// Used on first launch and whenever a stored id is not recognised.
const Palette defaultPalette = monoPalette;

Palette paletteById(String? id) {
  for (final palette in palettes) {
    if (palette.id == id) return palette;
  }
  return defaultPalette;
}
