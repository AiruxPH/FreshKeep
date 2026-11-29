import 'package:flutter/material.dart';

/// A curated, WCAG-friendly color palette option for FreshKeep.
class AppThemePreset {
  const AppThemePreset({
    required this.id,
    required this.label,
    required this.seedColor,
  });

  final String id;
  final String label;
  final Color seedColor;
}

const defaultThemePresetId = 'botanical_green';
const defaultThemeSeedColor = Color(0xFF28664B);

const appThemePresets = <AppThemePreset>[
  AppThemePreset(
    id: defaultThemePresetId,
    label: 'Botanical Green',
    seedColor: defaultThemeSeedColor,
  ),
  AppThemePreset(
    id: 'ocean_blue',
    label: 'Ocean Blue',
    seedColor: Color(0xFF1F5E8C),
  ),
  AppThemePreset(
    id: 'sakura_rose',
    label: 'Sakura Rose',
    seedColor: Color(0xFFA63A64),
  ),
  AppThemePreset(
    id: 'lavender_plum',
    label: 'Lavender Plum',
    seedColor: Color(0xFF674FA3),
  ),
  AppThemePreset(
    id: 'sunset_coral',
    label: 'Sunset Coral',
    seedColor: Color(0xFFB8502A),
  ),
  AppThemePreset(
    id: 'honey_amber',
    label: 'Honey Amber',
    seedColor: Color(0xFF8C6200),
  ),
  AppThemePreset(
    id: 'teal_mint',
    label: 'Teal Mint',
    seedColor: Color(0xFF1D6E6B),
  ),
  AppThemePreset(
    id: 'slate_graphite',
    label: 'Slate Graphite',
    seedColor: Color(0xFF455A64),
  ),
];

/// Returns the matching curated preset for [id], or `null` if none matches.
AppThemePreset? findThemePreset(String? id) {
  if (id == null) return null;
  for (final preset in appThemePresets) {
    if (preset.id == id) return preset;
  }
  return null;
}
