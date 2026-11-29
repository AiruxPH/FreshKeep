import 'package:flutter/material.dart';

import 'app_theme_preset.dart';

/// Parses a `#RRGGBB` hex string into an opaque [Color], falling back to
/// [defaultThemeSeedColor] if [raw] is null or invalid.
Color parseThemeSeedColor(String? raw) {
  if (raw == null) return defaultThemeSeedColor;
  final trimmed = raw.trim();
  final match = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(trimmed);
  if (match == null) return defaultThemeSeedColor;
  final rgb = int.parse(match.group(1)!, radix: 16);
  return Color(0xFF000000 | rgb);
}

/// Formats [color] as an uppercase `#RRGGBB` hex string.
String formatSeedColorHex(Color color) {
  final argb = color.toARGB32();
  final rgb = (argb & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();
  return '#$rgb';
}

/// Derives a balanced, high-contrast Material 3 seed color from [hue] (`0..360`)
/// and [saturation] (`0.20..0.90`) at a fixed accessible lightness (`0.36`).
Color customSeedFromHsl({
  required double hue,
  required double saturation,
}) {
  final clampedHue = ((hue % 360) + 360) % 360;
  final clampedSat = saturation.clamp(0.20, 0.90);
  return HSLColor.fromAHSL(1.0, clampedHue, clampedSat, 0.36).toColor();
}

/// Parses a persisted theme mode key (`'light'`, `'dark'`, `'system'`),
/// defaulting to [ThemeMode.light].
ThemeMode parseThemeMode(String? raw) {
  return switch (raw?.trim().toLowerCase()) {
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => ThemeMode.light,
  };
}
