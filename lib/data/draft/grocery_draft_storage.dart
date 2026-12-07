import 'dart:convert';
import 'dart:typed_data';

import '../../domain/draft/grocery_draft_models.dart';
import '../../domain/food_photo.dart';
import '../inventory_database.dart';

/// Fast check used to display a draft badge on the Add groceries button.
Future<bool> hasSavedGroceryDraft(InventoryDatabase db) async {
  final rows = await db
      .customSelect('SELECT COUNT(*) AS cnt FROM grocery_drafts WHERE id = 1')
      .get();
  return rows.isNotEmpty && rows.single.read<int>('cnt') > 0;
}

/// Loads the saved Add Groceries draft and any attached row photos, or `null`.
Future<SavedGroceryDraft?> loadSavedGroceryDraft(InventoryDatabase db) async {
  final draftRows = await db
      .customSelect('SELECT payload FROM grocery_drafts WHERE id = 1')
      .get();
  if (draftRows.isEmpty) return null;

  final rawPayload = draftRows.single.read<String>('payload');
  final Map<String, dynamic> decoded;
  try {
    final parsed = jsonDecode(rawPayload);
    if (parsed is! Map<String, dynamic>) return null;
    decoded = parsed;
  } catch (_) {
    return null;
  }

  final photoRows = await db
      .customSelect('SELECT row_index, bytes FROM grocery_draft_photos')
      .get();
  final photos = <int, FoodPhoto>{};
  for (final row in photoRows) {
    final index = row.read<int>('row_index');
    final bytes = row.read<Uint8List>('bytes');
    if (bytes.isNotEmpty) {
      photos[index] = FoodPhoto(bytes);
    }
  }

  final draft = SavedGroceryDraft.fromJson(decoded, photosByRow: photos);
  return draft.rows.isEmpty ? null : draft;
}

/// Atomically persists [draft] into `grocery_drafts`, optionally updating
/// `grocery_draft_photos` when photos changed.
Future<void> saveGroceryDraft(
  InventoryDatabase db,
  SavedGroceryDraft draft, {
  bool savePhotos = true,
}) => db.transaction(() async {
  await db.customStatement(
    '''INSERT OR REPLACE INTO grocery_drafts(id, payload, updated_at)
       VALUES(1, ?, ?)''',
    [jsonEncode(draft.toJson()), draft.updatedAt.toUtc().toIso8601String()],
  );
  if (savePhotos) {
    await db.customStatement('DELETE FROM grocery_draft_photos');
    for (var i = 0; i < draft.rows.length; i++) {
      final photo = draft.rows[i].photo;
      if (photo != null) {
        await db.customStatement(
          'INSERT INTO grocery_draft_photos(row_index, bytes) VALUES(?, ?)',
          [i, photo.bytes],
        );
      }
    }
  }
});

/// Removes any saved Add Groceries draft and its temporary photo BLOBs.
Future<void> clearSavedGroceryDraft(InventoryDatabase db) =>
    db.transaction(() async {
      await db.customStatement('DELETE FROM grocery_draft_photos');
      await db.customStatement('DELETE FROM grocery_drafts WHERE id = 1');
    });
