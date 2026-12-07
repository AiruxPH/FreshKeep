import 'batch.dart';
import 'food_category.dart';

class AutoLeftoverMatch {
  const AutoLeftoverMatch({
    required this.thresholdDays,
    required this.matchedKeyword,
  });

  final int thresholdDays;
  final String matchedKeyword;
}

const List<String> _oneDayKeywords = [
  'cooked rice',
  'fried rice',
  'opened milk',
  'fresh milk',
  'soup',
  'broth',
  'stew',
  'curry',
  'adobo',
  'sinigang',
  'ulam',
  'viand',
  'pancit',
  'pasta',
  'spaghetti',
  'noodle',
  'noodles',
  'salad',
  'leftover',
  'leftovers',
  'cooked',
];

const List<String> _twoDayKeywords = [
  'soy milk',
  'oat milk',
  'almond milk',
  'milk',
  'cream',
  'yogurt',
  'yoghurt',
  'juice',
  'smoothie',
  'shake',
  'bread',
  'pandesal',
  'pastry',
  'pastries',
  'cake',
  'bun',
  'buns',
  'rice',
  'tofu',
  'fish',
  'chicken',
  'pork',
  'beef',
  'meat',
];

const List<String> _dryUncookedCues = [
  'uncooked',
  'raw',
  'dry',
  'sack',
  'grain',
  'jasmine',
  'basmati',
  'sinandomeng',
];

/// Evaluates whether an active, non-frozen [batch] has aged enough to be
/// automatically tagged with [FoodCategory.leftoversCategory].
AutoLeftoverMatch? evaluateAutoLeftover(InventoryBatch batch, DateTime now) {
  if (batch.depleted) return null;
  if (batch.createdAt == null) return null;
  if (batch.autoLeftoverDismissed) return null;
  if (batch.draft.storage == 'Freezer') return null;
  if (batch.draft.categories.contains(FoodCategory.leftoversCategory)) {
    return null;
  }
  if (batch.draft.categories.contains(FoodCategory.nonFoodCategory)) {
    return null;
  }

  final normalized = batch.draft.name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (normalized.isEmpty) return null;

  final createdLocal = batch.createdAt!.toLocal();
  final nowLocal = now.toLocal();
  final createdDay = DateTime(
    createdLocal.year,
    createdLocal.month,
    createdLocal.day,
  );
  final nowDay = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
  final elapsedDays = nowDay.difference(createdDay).inDays;
  if (elapsedDays < 1) return null;

  for (final keyword in _oneDayKeywords) {
    final pattern = RegExp('(^|\\s)${RegExp.escape(keyword)}(\\s|\$)');
    if (pattern.hasMatch(normalized)) {
      return AutoLeftoverMatch(thresholdDays: 1, matchedKeyword: keyword);
    }
  }

  if (elapsedDays < 2) return null;

  // Avoid flagging dry/uncooked pantry rice stored in bulk grams unless cooked.
  final isDryPantryRice =
      batch.draft.storage == 'Pantry' &&
      (batch.draft.unit == 'g' ||
          _dryUncookedCues.any(
            (cue) => RegExp('(^|\\s)$cue(\\s|\$)').hasMatch(normalized),
          ));

  for (final keyword in _twoDayKeywords) {
    if (keyword == 'rice' && isDryPantryRice) continue;
    final pattern = RegExp('(^|\\s)${RegExp.escape(keyword)}(\\s|\$)');
    if (pattern.hasMatch(normalized)) {
      return AutoLeftoverMatch(thresholdDays: 2, matchedKeyword: keyword);
    }
  }

  return null;
}
