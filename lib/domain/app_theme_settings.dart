import 'package:flutter/material.dart';

import 'app_theme_preset.dart';
import 'parse_theme_seed_color.dart';

/// Immutable appearance settings persisted locally in `app_preferences`.
class AppThemeSettings {
  const AppThemeSettings({
    this.colorValue = defaultThemePresetId,
    this.themeMode = ThemeMode.light,
  });

  final String colorValue;
  final ThemeMode themeMode;

  /// Resolves the active Material 3 seed color from either a curated preset ID
  /// or a custom `#RRGGBB` hex value.
  Color get seedColor {
    final preset = findThemePreset(colorValue);
    if (preset != null) return preset.seedColor;
    return parseThemeSeedColor(colorValue);
  }

  /// Whether [colorValue] is a valid custom hex color rather than a preset.
  bool get isCustomColor =>
      findThemePreset(colorValue) == null &&
      RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(colorValue.trim());

  /// Human-readable label for the selected color preset or custom hex code.
  String get colorLabel {
    final preset = findThemePreset(colorValue);
    if (preset != null) return preset.label;
    if (isCustomColor) return 'Custom (${formatSeedColorHex(seedColor)})';
    return appThemePresets.first.label;
  }

  /// Serialized storage key for [themeMode].
  String get themeModeKey => switch (themeMode) {
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
    ThemeMode.light => 'light',
  };

  AppThemeSettings copyWith({String? colorValue, ThemeMode? themeMode}) =>
      AppThemeSettings(
        colorValue: colorValue ?? this.colorValue,
        themeMode: themeMode ?? this.themeMode,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppThemeSettings &&
          other.colorValue == colorValue &&
          other.themeMode == themeMode;

  @override
  int get hashCode => Object.hash(colorValue, themeMode);
}
