import '../domain/auto_leftover_rules.dart';
import '../domain/food_category.dart';
import 'auto_leftover_preferences.dart';
import 'inventory_database.dart';

/// Appends `Leftovers & Prepared` to aging high-perishability active batches
/// when enabled, recording a transparent `batch_edits` audit entry for each.
Future<int> applyAutoLeftoverCategories(
  InventoryDatabase db,
  DateTime now,
) async {
  final enabled = await loadAutoLeftoverEnabled(db);
  if (!enabled) return 0;

  var updated = 0;
  await db.transaction(() async {
    final batches = await db.loadBatches();
    for (final batch in batches) {
      final match = evaluateAutoLeftover(batch, now);
      if (match == null) continue;

      final nextCategories = FoodCategory.normalizeList([
        ...batch.draft.categories,
        FoodCategory.leftoversCategory,
      ]);
      final oldEncoded = FoodCategory.encodeStorage(batch.draft.categories);
      final newEncoded = FoodCategory.encodeStorage(nextCategories);
      if (oldEncoded == newEncoded) continue;

      await db.customStatement(
        'UPDATE batches SET category = ? WHERE id = ?',
        [newEncoded, batch.id],
      );
      await db.customStatement(
        '''INSERT INTO batch_edits(
          batch_id, old_name, new_name, old_storage, new_storage,
          old_category, new_category, old_date, new_date, created_at,
          photo_change, guidance_change
        ) VALUES(?,?,?,?,?,?,?,?,?,?,?,?)''',
        [
          batch.id,
          batch.draft.name,
          batch.draft.name,
          batch.draft.storage,
          batch.draft.storage,
          oldEncoded,
          newEncoded,
          batch.draft.printedDate,
          batch.draft.printedDate,
          now.toUtc().toIso8601String(),
          null,
          'Auto-categorized as ${FoodCategory.leftoversCategory} after ${match.thresholdDays} day(s)',
        ],
      );
      updated++;
    }
  });
  return updated;
}
