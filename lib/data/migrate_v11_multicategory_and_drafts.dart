import '../domain/food_category.dart';
import 'inventory_database.dart';

/// Migrates schema `v10 -> v11`:
/// 1. Adds `auto_leftover_dismissed` on `batches` (idempotent via `PRAGMA table_info`).
/// 2. Converts legacy plain-string `batches.category` and `batch_edits.old_category`/
///    `new_category` values into JSON array strings.
/// 3. Creates `grocery_drafts` and `grocery_draft_photos` for crash-safe local drafts.
Future<void> migrateToV11MulticategoryAndDrafts(
  InventoryDatabase db, {
  required int from,
}) async {
  final batchColumns = await db.customSelect('PRAGMA table_info(batches)').get();
  final existingBatchColumns = {
    for (final row in batchColumns) row.read<String>('name'),
  };

  if (!existingBatchColumns.contains('auto_leftover_dismissed')) {
    await db.customStatement(
      'ALTER TABLE batches ADD COLUMN auto_leftover_dismissed INTEGER NOT NULL DEFAULT 0',
    );
  }

  final batchRows = await db
      .customSelect('SELECT id, category FROM batches')
      .get();
  for (final row in batchRows) {
    final id = row.read<int>('id');
    final raw = row.readNullable<String>('category');
    if (raw != null && raw.trim().startsWith('[')) continue;
    final encoded = FoodCategory.encodeStorage(FoodCategory.decodeStorage(raw));
    await db.customStatement(
      'UPDATE batches SET category = ? WHERE id = ?',
      [encoded, id],
    );
  }

  if (from >= 4) {
    final editColumns = await db
        .customSelect('PRAGMA table_info(batch_edits)')
        .get();
    final existingEditColumns = {
      for (final row in editColumns) row.read<String>('name'),
    };
    if (existingEditColumns.contains('old_category') &&
        existingEditColumns.contains('new_category')) {
      final editRows = await db
          .customSelect(
            'SELECT id, old_category, new_category FROM batch_edits',
          )
          .get();
      if (editRows.isNotEmpty) {
        await db.customStatement('DROP TRIGGER IF EXISTS batch_edits_no_update');
        try {
          for (final row in editRows) {
            final id = row.read<int>('id');
            final oldRaw = row.readNullable<String>('old_category');
            final newRaw = row.readNullable<String>('new_category');
            if ((oldRaw == null || !oldRaw.trim().startsWith('[')) ||
                (newRaw == null || !newRaw.trim().startsWith('['))) {
              await db.customStatement(
                'UPDATE batch_edits SET old_category = ?, new_category = ? WHERE id = ?',
                [
                  FoodCategory.encodeStorage(FoodCategory.decodeStorage(oldRaw)),
                  FoodCategory.encodeStorage(FoodCategory.decodeStorage(newRaw)),
                  id,
                ],
              );
            }
          }
        } finally {
          await db.customStatement(
            "CREATE TRIGGER batch_edits_no_update BEFORE UPDATE ON batch_edits BEGIN SELECT RAISE(ABORT,'Details history is append-only'); END",
          );
        }
      }
    }
  }

  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS grocery_drafts (
      id INTEGER PRIMARY KEY CHECK(id = 1),
      payload TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');
  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS grocery_draft_photos (
      row_index INTEGER PRIMARY KEY,
      bytes BLOB NOT NULL CHECK(length(bytes) BETWEEN 1 AND 5242880)
    )
  ''');
}
