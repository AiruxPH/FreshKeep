import 'dart:async';

import 'package:flutter/material.dart';

import '../data/inventory_database.dart';
import '../domain/app_theme_settings.dart';

/// Manages the active FreshKeep theme color and light/dark/system mode,
/// staying synchronized with SQLite `app_preferences` across restarts and
/// local JSON backup imports.
class ThemeController extends ChangeNotifier {
  ThemeController(this.database, {this.onColorChanged});

  final InventoryDatabase database;
  final void Function(Color color)? onColorChanged;

  AppThemeSettings settings = const AppThemeSettings();
  bool _disposed = false;
  StreamSubscription<void>? _subscription;

  Future<void> load() {
    _subscription ??= database.inventoryChanges.listen((_) {
      unawaited(reloadFromDatabase());
    });
    return reloadFromDatabase();
  }

  /// Reloads theme preferences from SQLite and notifies listeners only if the
  /// stored values changed (for example after a Replace backup restore).
  Future<void> reloadFromDatabase() async {
    try {
      final loaded = await database.loadThemeSettings();
      if (_disposed) return;
      if (loaded != settings) {
        settings = loaded;
        onColorChanged?.call(settings.seedColor);
        notifyListeners();
      }
    } catch (_) {
      // Keep active in-memory theme if database is unavailable or closed.
    }
  }

  /// Updates the active preset ID or custom `#RRGGBB` color immediately and
  /// persists it locally.
  Future<void> updateColor(String colorValue) =>
      _apply(settings.copyWith(colorValue: colorValue));

  /// Updates the Light / Dark / System mode immediately and persists it locally.
  Future<void> updateThemeMode(ThemeMode mode) =>
      _apply(settings.copyWith(themeMode: mode));

  /// Restores FreshKeep's default Botanical Green Light theme.
  Future<void> resetToDefault() => _apply(const AppThemeSettings());

  Future<void> _apply(AppThemeSettings next) async {
    final previous = settings;
    settings = next;
    if (previous.seedColor != next.seedColor) {
      onColorChanged?.call(next.seedColor);
    }
    if (!_disposed) notifyListeners();
    try {
      await database.saveThemeSettings(next);
    } catch (_) {
      // Avoid crashing UI interactions if persistence fails transiently.
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
