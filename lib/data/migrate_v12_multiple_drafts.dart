import 'dart:typed_data';

import 'inventory_database.dart';

/// Migrates schema `v11 -> v12` to support multiple saved grocery drafts:
/// - Removes the `CHECK(id = 1)` single-row restriction on `grocery_drafts`
///   and adds an optional `title TEXT` column.
/// - Upgrades `grocery_draft_photos` to `(draft_id, row_index)` composite PK
///   with `ON DELETE CASCADE`.
/// - Preserves any existing `v11` draft and its photos losslessly.
Future<void> migrateToV12MultipleDrafts(InventoryDatabase db) async {
  final photoCols = await db
      .customSelect('PRAGMA table_info(grocery_draft_photos)')
      .get();
  final hasDraftIdCol = photoCols.any(
    (row) => row.read<String>('name') == 'draft_id',
  );
  if (hasDraftIdCol) {
    final draftCols = await db
        .customSelect('PRAGMA table_info(grocery_drafts)')
        .get();
    final hasTitleCol = draftCols.any(
      (row) => row.read<String>('name') == 'title',
    );
    if (!hasTitleCol) {
      await db.customStatement('ALTER TABLE grocery_drafts ADD COLUMN title TEXT');
    }
    return;
  }

  final existingDrafts = await db
      .customSelect('SELECT id, payload, updated_at FROM grocery_drafts')
      .get();
  final existingPhotos = await db
      .customSelect('SELECT row_index, bytes FROM grocery_draft_photos')
      .get();

  await db.customStatement('DROP TABLE IF EXISTS grocery_draft_photos');
  await db.customStatement('DROP TABLE IF EXISTS grocery_drafts');

  await db.customStatement('''
    CREATE TABLE grocery_drafts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      payload TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');
  await db.customStatement('''
    CREATE TABLE grocery_draft_photos (
      draft_id INTEGER NOT NULL REFERENCES grocery_drafts(id) ON DELETE CASCADE,
      row_index INTEGER NOT NULL,
      bytes BLOB NOT NULL CHECK(length(bytes) BETWEEN 1 AND 5242880),
      PRIMARY KEY (draft_id, row_index)
    )
  ''');

  for (final row in existingDrafts) {
    await db.customStatement(
      'INSERT INTO grocery_drafts(id, title, payload, updated_at) VALUES(?, NULL, ?, ?)',
      [
        row.read<int>('id'),
        row.read<String>('payload'),
        row.read<String>('updated_at'),
      ],
    );
  }
  final targetDraftId = existingDrafts.isNotEmpty
      ? existingDrafts.first.read<int>('id')
      : null;
  if (targetDraftId != null) {
    for (final row in existingPhotos) {
      await db.customStatement(
        'INSERT INTO grocery_draft_photos(draft_id, row_index, bytes) VALUES(?, ?, ?)',
        [
          targetDraftId,
          row.read<int>('row_index'),
          row.read<Uint8List>('bytes'),
        ],
      );
    }
  }
}
