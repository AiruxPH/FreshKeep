import 'package:drift/drift.dart';

import 'inventory_database.dart';

const String _autoLeftoverPrefKey = 'auto_leftover_enabled';

/// Loads whether automatic 1–2 day tagging into `Leftovers & Prepared` is enabled.
Future<bool> loadAutoLeftoverEnabled(InventoryDatabase db) async {
  final rows = await db
      .customSelect(
        'SELECT value FROM app_preferences WHERE key = ?',
        variables: [Variable.withString(_autoLeftoverPrefKey)],
      )
      .get();
  if (rows.isEmpty) return true;
  return rows.single.read<String>('value') != '0';
}

/// Persists the automatic `Leftovers & Prepared` tagging preference locally.
Future<void> saveAutoLeftoverEnabled(InventoryDatabase db, bool enabled) =>
    db.customStatement(
      'INSERT OR REPLACE INTO app_preferences(key, value) VALUES(?, ?)',
      [_autoLeftoverPrefKey, enabled ? '1' : '0'],
    );
