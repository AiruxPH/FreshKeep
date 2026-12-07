import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshkeep/data/inventory_database.dart';
import 'package:freshkeep/domain/backup/parse_backup.dart';
import 'package:freshkeep/domain/backup/serialize_backup.dart';
import 'package:freshkeep/domain/batch.dart';
import 'package:freshkeep/domain/category_and_storage_descriptions.dart';
import 'package:freshkeep/domain/food_category.dart';
import 'package:freshkeep/domain/inventory_query.dart';
import 'package:freshkeep/domain/item_context_advisory.dart';
import 'package:freshkeep/domain/stock_event.dart';
import 'package:freshkeep/domain/suggest_food_categories.dart';
import 'package:freshkeep/stock_action_dialog.dart';
import 'package:freshkeep/widgets/category_chips_selector.dart';

void main() {
  group('Multi-category, mold keywords, tooltips & context awareness', () {
    test('FoodCategory.normalizeList deduplicates, orders, and clears Other', () {
      expect(FoodCategory.normalizeList([]), ['Other']);
      expect(FoodCategory.normalizeList(['Other', 'Dairy & Eggs']), [
        'Dairy & Eggs',
      ]);
      expect(
        FoodCategory.normalizeList([
          'Leftovers & Prepared',
          'Dairy & Eggs',
          'Dairy & Eggs',
        ]),
        ['Dairy & Eggs', 'Leftovers & Prepared'],
      );
      expect(
        FoodCategory.decodeStorage('Dairy & Eggs'),
        ['Dairy & Eggs'],
      );
      expect(
        FoodCategory.decodeStorage(
          FoodCategory.encodeStorage(['Leftovers & Prepared', 'Dairy & Eggs']),
        ),
        ['Dairy & Eggs', 'Leftovers & Prepared'],
      );
    });

    test('suggestFoodCategories handles compound, mold, and non-food items', () {
      expect(
        suggestFoodCategories('Leftover milk'),
        ['Dairy & Eggs', 'Leftovers & Prepared'],
      );
      expect(
        suggestFoodCategories('Molded bread'),
        ['Grains & Bakery', 'Leftovers & Prepared'],
      );
      expect(suggestFoodCategories('Panis na kanin'), ['Leftovers & Prepared']);
      expect(suggestFoodCategories('Soy sauce'), ['Condiments & Sauces']);
      expect(suggestFoodCategories('Soy milk'), ['Beverages']);
      expect(suggestFoodCategories('Paracetamol'), ['Non-Food & Household']);
    });

    test('evaluateItemContext distinguishes expirable non-food vs non-expirable', () {
      final nonFood = evaluateItemContext('Paracetamol', [
        FoodCategory.nonFoodCategory,
      ]);
      expect(nonFood, isNotNull);
      expect(nonFood!.tone, ItemContextTone.info);

      final chair = evaluateItemContext('Wooden chair', ['Other']);
      expect(chair, isNotNull);
      expect(chair!.tone, ItemContextTone.advisory);

      expect(evaluateItemContext('Fresh milk', ['Dairy & Eggs']), isNull);
    });

    test('all 10 categories and 3 storages have non-empty descriptions', () {
      for (final category in FoodCategory.all) {
        expect(foodCategoryDescription(category).trim(), isNotEmpty);
      }
      for (final storage in BatchDraft.locations) {
        expect(storageLocationDescription(storage).trim(), isNotEmpty);
      }
    });

    test('queryInventory uses matches-any for multi-category batches', () {
      final batches = [
        InventoryBatch(
          id: 1,
          remaining: 1,
          draft: BatchDraft(
            name: 'Leftover milk',
            quantity: 1,
            unit: 'pieces',
            storage: 'Fridge',
            categories: ['Dairy & Eggs', 'Leftovers & Prepared'],
          ),
        ),
      ];
      expect(
        queryInventory(
          batches,
          DateTime(2026, 12, 7),
          category: 'Dairy & Eggs',
        ).length,
        1,
      );
      expect(
        queryInventory(
          batches,
          DateTime(2026, 12, 7),
          category: 'Leftovers & Prepared',
        ).length,
        1,
      );
      expect(
        queryInventory(
          batches,
          DateTime(2026, 12, 7),
          search: 'leftovers',
        ).length,
        1,
      );
    });

    test('v10 -> v11 migration & legacy single-category backup import', () async {
      final db = InventoryDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.addBatch(
        BatchDraft(
          name: 'Leftover milk',
          quantity: 500,
          unit: 'mL',
          storage: 'Fridge',
          categories: ['Dairy & Eggs', 'Leftovers & Prepared'],
        ),
      );

      final exported = await db.exportBackup();
      final json = serializeBackup(exported);
      final parsed = parseBackup(json);
      expect(
        parsed.batches.single.categories,
        ['Dairy & Eggs', 'Leftovers & Prepared'],
      );

      // Verify legacy single-category v10 JSON still parses cleanly.
      final legacyJson = json
          .replaceFirst(
            '"categories": [\n        "Dairy & Eggs",\n        "Leftovers & Prepared"\n      ],',
            '',
          )
          .replaceFirst('"dbSchemaVersion": 11', '"dbSchemaVersion": 10');
      final legacyParsed = parseBackup(legacyJson);
      expect(legacyParsed.batches.single.categories, ['Dairy & Eggs']);
    });

    testWidgets('CategoryChipsSelector toggles multi-category & tooltips', (tester) async {
      var selected = <String>['Other'];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => CategoryChipsSelector(
                selectedCategories: selected,
                onChanged: (next) => setState(() => selected = next),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(FilterChip, 'Dairy & Eggs'));
      await tester.pumpAndSettle();
      expect(selected, ['Dairy & Eggs']);

      await tester.tap(find.widgetWithText(FilterChip, 'Leftovers & Prepared'));
      await tester.pumpAndSettle();
      expect(selected, ['Dairy & Eggs', 'Leftovers & Prepared']);

      expect(find.byType(Tooltip), findsWidgets);
    });

    testWidgets('Discard sheet offers Moldy & Spoiled quick-reason chips', (tester) async {
      final db = InventoryDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.addBatch(
        BatchDraft(
          name: 'Bread',
          quantity: 4,
          unit: 'pieces',
          storage: 'Pantry',
          categories: ['Grains & Bakery'],
        ),
      );
      final batch = (await db.loadBatches()).single;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockActionDialog(
              database: db,
              batch: batch,
              action: StockAction.dispose,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ChoiceChip, 'Moldy'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Moldy'));
      await tester.pumpAndSettle();
      expect(find.text('Moldy'), findsWidgets);
    });
  });
}
