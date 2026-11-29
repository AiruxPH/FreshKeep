import 'package:drift/drift.dart';

import '../domain/app_theme_preset.dart';
import '../domain/app_theme_settings.dart';
import '../domain/parse_theme_seed_color.dart';
import 'inventory_database.dart';

const themeColorPreferenceKey = 'theme_color';
const themeModePreferenceKey = 'theme_mode';

/// Loads persisted appearance settings from `app_preferences` without requiring
/// a schema migration.
Future<AppThemeSettings> loadThemeSettings(InventoryDatabase db) async {
  final rows = await db
      .customSelect(
        'SELECT key, value FROM app_preferences WHERE key IN (?, ?)',
        variables: [
          Variable.withString(themeColorPreferenceKey),
          Variable.withString(themeModePreferenceKey),
        ],
      )
      .get();

  String? rawColor;
  String? rawMode;
  for (final row in rows) {
    final key = row.read<String>('key');
    final value = row.read<String>('value');
    if (key == themeColorPreferenceKey) rawColor = value;
    if (key == themeModePreferenceKey) rawMode = value;
  }

  final colorValue = _normalizeStoredColor(rawColor);
  final themeMode = parseThemeMode(rawMode);
  return AppThemeSettings(colorValue: colorValue, themeMode: themeMode);
}

/// Persists [settings] in `app_preferences` so it survives restarts and local
/// JSON backup round-trips.
Future<void> saveThemeSettings(
  InventoryDatabase db,
  AppThemeSettings settings,
) async {
  await db.transaction(() async {
    await db.customStatement(
      'INSERT OR REPLACE INTO app_preferences(key, value) VALUES(?, ?)',
      [themeColorPreferenceKey, _normalizeStoredColor(settings.colorValue)],
    );
    await db.customStatement(
      'INSERT OR REPLACE INTO app_preferences(key, value) VALUES(?, ?)',
      [themeModePreferenceKey, settings.themeModeKey],
    );
  });
}

String _normalizeStoredColor(String? raw) {
  if (raw == null || raw.trim().isEmpty) return defaultThemePresetId;
  final trimmed = raw.trim();
  if (findThemePreset(trimmed) != null) return trimmed;
  if (RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(trimmed)) {
    return formatSeedColorHex(parseThemeSeedColor(trimmed));
  }
  return defaultThemePresetId;
}
