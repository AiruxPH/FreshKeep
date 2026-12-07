import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshkeep/data/inventory_database.dart';
import 'package:freshkeep/domain/auto_leftover_rules.dart';
import 'package:freshkeep/domain/batch.dart';
import 'package:freshkeep/domain/food_category.dart';

void main() {
  group('Time-based auto-categorization into Leftovers & Prepared', () {
    test('evaluateAutoLeftover applies 1-day and 2-day rules and exclusions', () {
      final day0 = DateTime(2026, 12, 5, 9, 0);
      final day1 = DateTime(2026, 12, 6, 9, 0);
      final day2 = DateTime(2026, 12, 7, 9, 0);

      final cookedRice = InventoryBatch(
        id: 1,
        remaining: 2,
        createdAt: day0,
        draft: BatchDraft(
          name: 'Cooked rice',
          quantity: 2,
          unit: 'pieces',
          storage: 'Fridge',
          categories: ['Grains & Bakery'],
        ),
      );
      expect(evaluateAutoLeftover(cookedRice, day0), isNull);
      expect(evaluateAutoLeftover(cookedRice, day1)?.thresholdDays, 1);

      final milk = InventoryBatch(
        id: 2,
        remaining: 500,
        createdAt: day0,
        draft: BatchDraft(
          name: 'Fresh milk',
          quantity: 500,
          unit: 'mL',
          storage: 'Fridge',
          categories: ['Dairy & Eggs'],
        ),
      );
      expect(evaluateAutoLeftover(milk, day1)?.thresholdDays, 1);

      final bread = InventoryBatch(
        id: 3,
        remaining: 6,
        createdAt: day0,
        draft: BatchDraft(
          name: 'Loaf bread',
          quantity: 6,
          unit: 'pieces',
          storage: 'Pantry',
          categories: ['Grains & Bakery'],
        ),
      );
      expect(evaluateAutoLeftover(bread, day1), isNull);
      expect(evaluateAutoLeftover(bread, day2)?.thresholdDays, 2);

      final dryRice = InventoryBatch(
        id: 4,
        remaining: 2000,
        createdAt: day0,
        draft: BatchDraft(
          name: 'Jasmine rice',
          quantity: 2000,
          unit: 'g',
          storage: 'Pantry',
          categories: ['Grains & Bakery'],
        ),
      );
      expect(evaluateAutoLeftover(dryRice, day2), isNull);

      final frozenMeat = InventoryBatch(
        id: 5,
        remaining: 500,
        createdAt: day0,
        draft: BatchDraft(
          name: 'Pork belly',
          quantity: 500,
          unit: 'g',
          storage: 'Freezer',
          categories: ['Meat & Seafood'],
        ),
      );
      expect(evaluateAutoLeftover(frozenMeat, day2), isNull);
    });

    test('database applies auto-leftover, logs audit, and respects manual removal', () async {
      final db = InventoryDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.addBatch(
        BatchDraft(
          name: 'Cooked rice',
          quantity: 1,
          unit: 'pieces',
          storage: 'Fridge',
          categories: ['Grains & Bakery'],
        ),
      );
      // Backdate created_at by 2 days.
      final twoDaysAgo = DateTime.now()
          .toUtc()
          .subtract(const Duration(days: 2))
          .toIso8601String();
      await db.customStatement(
        'UPDATE batches SET created_at = ? WHERE id = 1',
        [twoDaysAgo],
      );

      final updated = await db.applyAutoLeftoverCategories();
      expect(updated, 1);

      var batch = await db.loadBatch(1);
      expect(
        batch.draft.categories,
        ['Grains & Bakery', FoodCategory.leftoversCategory],
      );
      final edits = await db.loadDetailsHistory(1);
      expect(edits, hasLength(1));
      expect(
        edits.single.guidanceChange,
        contains('Auto-categorized as Leftovers & Prepared'),
      );

      // Manually removing Leftovers & Prepared prevents re-tagging.
      await db.editBatchDetails(
        1,
        BatchDetailsDraft(
          name: batch.draft.name,
          storage: batch.draft.storage,
          categories: const ['Grains & Bakery'],
        ),
        expected: batch.draft,
      );
      batch = await db.loadBatch(1);
      expect(batch.autoLeftoverDismissed, isTrue);
      expect(await db.applyAutoLeftoverCategories(), 0);

      // Disabling preference also skips auto-tagging.
      await db.saveAutoLeftoverEnabled(false);
      expect(await db.loadAutoLeftoverEnabled(), isFalse);
    });
  });
}
