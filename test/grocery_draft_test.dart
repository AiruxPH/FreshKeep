import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshkeep/add_groceries_dialog.dart';
import 'package:freshkeep/data/inventory_database.dart';
import 'package:freshkeep/domain/draft/grocery_draft_models.dart';
import 'package:freshkeep/domain/food_photo.dart';
import 'package:freshkeep/inventory_screen.dart';
import 'package:freshkeep/widgets/dismiss_keyboard_on_tap.dart';
import 'package:freshkeep/widgets/local_day_scope.dart';

void main() {
  group('Add Groceries local drafting, auto-save & tap-outside unfocus', () {
    test('draft round-trips in SQLite including photo BLOBs', () async {
      final db = InventoryDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      expect(await db.hasSavedGroceryDraft(), isFalse);

      final photo = FoodPhoto(Uint8List.fromList([1, 2, 3, 4]));
      final draft = SavedGroceryDraft(
        updatedAt: DateTime(2026, 12, 7, 14, 0),
        rows: [
          SavedGroceryDraftRow(
            name: 'Leftover milk',
            quantityText: '250',
            unit: 'mL',
            storage: 'Fridge',
            categories: ['Dairy & Eggs', 'Leftovers & Prepared'],
            categoryManuallySet: true,
            printedDate: '2026-12-08',
            hasPhoto: true,
            photo: photo,
          ),
        ],
      );
      await db.saveGroceryDraft(draft);
      expect(await db.hasSavedGroceryDraft(), isTrue);

      final loaded = await db.loadSavedGroceryDraft();
      expect(loaded, isNotNull);
      expect(loaded!.rows.single.name, 'Leftover milk');
      expect(loaded.rows.single.categories, [
        'Dairy & Eggs',
        'Leftovers & Prepared',
      ]);
      expect(loaded.rows.single.photo?.bytes, [1, 2, 3, 4]);

      await db.clearSavedGroceryDraft();
      expect(await db.hasSavedGroceryDraft(), isFalse);
    });

    testWidgets('Back button prompts Save draft / Discard / Keep editing and resumes', (tester) async {
      final db = InventoryDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<bool>(
                    builder: (_) => AddGroceriesScreen(database: db),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Biscuits');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Save grocery draft?'), findsOneWidget);

      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(await db.hasSavedGroceryDraft(), isTrue);

      // Reopen AddGroceriesScreen and verify Resume draft prompt restores text.
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Resume saved draft?'), findsOneWidget);

      await tester.tap(find.text('Resume draft'));
      await tester.pumpAndSettle();
      expect(find.text('Biscuits'), findsOneWidget);
    });

    testWidgets('DismissKeyboardOnTap unfocuses active text field when tapping outside', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              DismissKeyboardOnTap(child: child ?? const SizedBox.shrink()),
          home: Scaffold(
            body: Column(
              children: [
                TextField(focusNode: focus),
                const SizedBox(height: 120),
                const Text('Outside target'),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focus.hasFocus, isTrue);

      await tester.tap(find.text('Outside target'));
      await tester.pump();
      expect(focus.hasFocus, isFalse);
    });

    test('supports multiple independent drafts, updates in place, and deletes selectively', () async {
      final db = InventoryDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final id1 = await db.saveGroceryDraft(
        SavedGroceryDraft(
          title: 'Weekend Market',
          updatedAt: DateTime(2026, 12, 7, 10, 0),
          rows: [
            const SavedGroceryDraftRow(name: 'Mangoes'),
            const SavedGroceryDraftRow(name: 'Bananas'),
          ],
        ),
      );
      final id2 = await db.saveGroceryDraft(
        SavedGroceryDraft(
          updatedAt: DateTime(2026, 12, 7, 11, 0),
          rows: [const SavedGroceryDraftRow(name: 'Fresh Milk')],
        ),
      );

      expect(await db.countSavedGroceryDrafts(), 2);
      final summaries = await db.listSavedGroceryDrafts();
      expect(summaries.map((s) => s.displayTitle).toList(), [
        'Fresh Milk',
        'Weekend Market',
      ]);

      // Updating draft 1 in place does not create a 3rd draft.
      final updatedId1 = await db.saveGroceryDraft(
        SavedGroceryDraft(
          id: id1,
          title: 'Weekend Market',
          updatedAt: DateTime(2026, 12, 7, 12, 0),
          rows: [const SavedGroceryDraftRow(name: 'Mangoes')],
        ),
        savePhotos: false,
      );
      expect(updatedId1, id1);
      expect(await db.countSavedGroceryDrafts(), 2);

      // Deleting draft 1 preserves draft 2.
      await db.deleteGroceryDraft(id1);
      expect(await db.countSavedGroceryDrafts(), 1);
      final remaining = await db.loadGroceryDraftById(id2);
      expect(remaining?.rows.single.name, 'Fresh Milk');
    });

    testWidgets('Inventory shows Drafts (N) and SavedDraftsSheet resumes, deletes, or starts new', (tester) async {
      final db = InventoryDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.saveGroceryDraft(
        SavedGroceryDraft(
          title: 'Bakery Run',
          updatedAt: DateTime(2026, 12, 7, 10, 0),
          rows: [const SavedGroceryDraftRow(name: 'Pandesal')],
        ),
      );
      await db.saveGroceryDraft(
        SavedGroceryDraft(
          updatedAt: DateTime(2026, 12, 7, 11, 0),
          rows: [const SavedGroceryDraftRow(name: 'Eggs')],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LocalDayScope(child: InventoryScreen(database: db)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Drafts (2)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('inventory-drafts-button')));
      await tester.pumpAndSettle();

      expect(find.text('Saved grocery drafts'), findsOneWidget);
      expect(find.text('Bakery Run'), findsOneWidget);
      expect(find.text('Eggs'), findsOneWidget);

      // Delete 'Eggs' draft inside the sheet.
      await tester.tap(find.byTooltip('Delete draft Eggs'));
      await tester.pumpAndSettle();
      expect(find.text('Eggs'), findsNothing);
      expect(find.text('Bakery Run'), findsOneWidget);

      // Resume 'Bakery Run' into AddGroceriesScreen.
      await tester.tap(find.text('Bakery Run'));
      await tester.pumpAndSettle();
      expect(find.text('Pandesal'), findsOneWidget);
    });
  });
}
