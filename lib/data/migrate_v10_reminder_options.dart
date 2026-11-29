import 'inventory_database.dart';

/// Non-destructively upgrades `reminder_settings` to schema v10 inside an active
/// transaction, expanding `lead_days` to `(1, 3, 7, 14)` and adding `frequency`.
Future<void> migrateToV10ReminderOptions(InventoryDatabase db) async {
  await db.customStatement('''
    CREATE TABLE reminder_settings_v10 (
      id INTEGER PRIMARY KEY CHECK(id=1),
      enabled INTEGER NOT NULL CHECK(enabled IN (0,1)),
      hour INTEGER NOT NULL CHECK(hour BETWEEN 0 AND 23),
      minute INTEGER NOT NULL CHECK(minute BETWEEN 0 AND 59),
      lead_days INTEGER NOT NULL CHECK(lead_days IN (1,3,7,14)),
      frequency TEXT NOT NULL DEFAULT 'daily' CHECK(frequency IN ('daily','startAndExpiry','leadOnly'))
    )
  ''');
  await db.customStatement('''
    INSERT INTO reminder_settings_v10 (id, enabled, hour, minute, lead_days, frequency)
    SELECT id, enabled, hour, minute, lead_days, 'daily' FROM reminder_settings
  ''');
  await db.customStatement('DROP TABLE reminder_settings');
  await db.customStatement(
    'ALTER TABLE reminder_settings_v10 RENAME TO reminder_settings',
  );
}
