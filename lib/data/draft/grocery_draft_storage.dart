import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/draft/grocery_draft_models.dart';
import '../../domain/food_photo.dart';
import '../inventory_database.dart';

/// Returns the total number of locally saved Add Groceries drafts.
Future<int> countSavedGroceryDrafts(InventoryDatabase db) async {
  final rows = await db
      .customSelect('SELECT COUNT(*) AS cnt FROM grocery_drafts')
      .get();
  return rows.isEmpty ? 0 : rows.single.read<int>('cnt');
}

/// Fast check used to display a draft badge on the Add groceries button.
Future<bool> hasSavedGroceryDraft(InventoryDatabase db) async =>
    (await countSavedGroceryDrafts(db)) > 0;

/// Lists all saved drafts newest-first without loading photo BLOBs.
Future<List<SavedGroceryDraftSummary>> listSavedGroceryDrafts(
  InventoryDatabase db,
) async {
  final rows = await db
      .customSelect(
        'SELECT id, title, payload, updated_at FROM grocery_drafts ORDER BY updated_at DESC, id DESC',
      )
      .get();
  final summaries = <SavedGroceryDraftSummary>[];
  for (final row in rows) {
    final id = row.read<int>('id');
    final title = row.readNullable<String>('title');
    final rawPayload = row.read<String>('payload');
    final updatedAt =
        DateTime.tryParse(row.read<String>('updated_at')) ??
        DateTime.now().toUtc();
    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is! Map<String, dynamic>) continue;
      final parsed = SavedGroceryDraft.fromJson(
        decoded,
        id: id,
        title: title,
      );
      if (parsed.rows.isEmpty) continue;
      summaries.add(
        SavedGroceryDraftSummary(
          id: id,
          displayTitle: parsed.displayTitle,
          itemCount: parsed.rows.length,
          updatedAt: updatedAt,
          hasPhotos: parsed.rows.any((r) => r.hasPhoto),
        ),
      );
    } catch (_) {
      continue;
    }
  }
  return summaries;
}

/// Loads a specific saved draft by [draftId], including its attached row photos.
Future<SavedGroceryDraft?> loadGroceryDraftById(
  InventoryDatabase db,
  int draftId,
) async {
  final draftRows = await db
      .customSelect(
        'SELECT id, title, payload FROM grocery_drafts WHERE id = ?',
        variables: [Variable.withInt(draftId)],
      )
      .get();
  if (draftRows.isEmpty) return null;
  final row = draftRows.single;
  return _decodeDraftRow(db, row);
}

/// Loads the most recently updated saved draft, or `null` if none exists.
Future<SavedGroceryDraft?> loadSavedGroceryDraft(InventoryDatabase db) async {
  final draftRows = await db
      .customSelect(
        'SELECT id, title, payload FROM grocery_drafts ORDER BY updated_at DESC, id DESC LIMIT 1',
      )
      .get();
  if (draftRows.isEmpty) return null;
  return _decodeDraftRow(db, draftRows.single);
}

Future<SavedGroceryDraft?> _decodeDraftRow(
  InventoryDatabase db,
  QueryRow row,
) async {
  final id = row.read<int>('id');
  final title = row.readNullable<String>('title');
  final rawPayload = row.read<String>('payload');
  final Map<String, dynamic> decoded;
  try {
    final parsed = jsonDecode(rawPayload);
    if (parsed is! Map<String, dynamic>) return null;
    decoded = parsed;
  } catch (_) {
    return null;
  }

  final photoRows = await db
      .customSelect(
        'SELECT row_index, bytes FROM grocery_draft_photos WHERE draft_id = ?',
        variables: [Variable.withInt(id)],
      )
      .get();
  final photos = <int, FoodPhoto>{};
  for (final photoRow in photoRows) {
    final index = photoRow.read<int>('row_index');
    final bytes = photoRow.read<Uint8List>('bytes');
    if (bytes.isNotEmpty) {
      photos[index] = FoodPhoto(bytes);
    }
  }

  final draft = SavedGroceryDraft.fromJson(
    decoded,
    id: id,
    title: title,
    photosByRow: photos,
  );
  return draft.rows.isEmpty ? null : draft;
}

/// Atomically persists [draft] into `grocery_drafts` (updating in place when
/// `draft.id` already exists, or inserting a new row) and returns its ID.
Future<int> saveGroceryDraft(
  InventoryDatabase db,
  SavedGroceryDraft draft, {
  bool savePhotos = true,
}) => db.transaction(() async {
  final normalizedTitle = draft.title?.trim().isEmpty ?? true
      ? null
      : draft.title!.trim();
  final payloadJson = jsonEncode(draft.toJson());
  final updatedIso = draft.updatedAt.toUtc().toIso8601String();

  int draftId;
  if (draft.id != null) {
    final existing = await db
        .customSelect(
          'SELECT id FROM grocery_drafts WHERE id = ?',
          variables: [Variable.withInt(draft.id!)],
        )
        .get();
    if (existing.isNotEmpty) {
      await db.customStatement(
        'UPDATE grocery_drafts SET title = ?, payload = ?, updated_at = ? WHERE id = ?',
        [normalizedTitle, payloadJson, updatedIso, draft.id!],
      );
      draftId = draft.id!;
    } else {
      await db.customStatement(
        'INSERT INTO grocery_drafts(title, payload, updated_at) VALUES(?, ?, ?)',
        [normalizedTitle, payloadJson, updatedIso],
      );
      draftId = (await db
              .customSelect('SELECT last_insert_rowid() AS id')
              .getSingle())
          .read<int>('id');
    }
  } else {
    await db.customStatement(
      'INSERT INTO grocery_drafts(title, payload, updated_at) VALUES(?, ?, ?)',
      [normalizedTitle, payloadJson, updatedIso],
    );
    draftId = (await db
            .customSelect('SELECT last_insert_rowid() AS id')
            .getSingle())
        .read<int>('id');
  }

  if (savePhotos) {
    await db.customStatement(
      'DELETE FROM grocery_draft_photos WHERE draft_id = ?',
      [draftId],
    );
    for (var i = 0; i < draft.rows.length; i++) {
      final photo = draft.rows[i].photo;
      if (photo != null) {
        await db.customStatement(
          'INSERT INTO grocery_draft_photos(draft_id, row_index, bytes) VALUES(?, ?, ?)',
          [draftId, i, photo.bytes],
        );
      }
    }
  }
  return draftId;
});

/// Deletes a single saved draft and its temporary photo BLOBs.
Future<void> deleteGroceryDraft(InventoryDatabase db, int draftId) =>
    db.transaction(() async {
      await db.customStatement(
        'DELETE FROM grocery_draft_photos WHERE draft_id = ?',
        [draftId],
      );
      await db.customStatement(
        'DELETE FROM grocery_drafts WHERE id = ?',
        [draftId],
      );
    });

/// Removes all saved Add Groceries drafts and their temporary photo BLOBs.
Future<void> clearSavedGroceryDraft(InventoryDatabase db) =>
    db.transaction(() async {
      await db.customStatement('DELETE FROM grocery_draft_photos');
      await db.customStatement('DELETE FROM grocery_drafts');
    });
