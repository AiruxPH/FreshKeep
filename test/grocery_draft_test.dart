import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshkeep/add_groceries_dialog.dart';
import 'package:freshkeep/data/inventory_database.dart';
import 'package:freshkeep/domain/draft/grocery_draft_models.dart';
import 'package:freshkeep/domain/food_photo.dart';
import 'package:freshkeep/widgets/dismiss_keyboard_on_tap.dart';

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
  });
}
