import 'suggest_food_categories.dart';

/// Suggests an offline primary category for [foodName] using prioritized
/// word-boundary/phrase matching, or returns `null` when unrecognized.
String? suggestFoodCategory(String foodName) =>
    primarySuggestedCategory(foodName);

/// Returns a helpful mismatch warning when [foodName] maps strongly to a
/// different category than [selectedCategory], or `null` when aligned/unknown.
String? categoryMismatchWarning(String foodName, String selectedCategory) {
  final suggested = suggestFoodCategory(foodName);
  if (suggested == null || suggested == selectedCategory) return null;
  return 'Suggested category for "${foodName.trim()}" is $suggested (currently $selectedCategory).';
}

/// Returns a mismatch warning when [foodName] maps to categories that are not
/// included in [selectedCategories], or `null` when aligned/unknown.
String? categoriesMismatchWarning(
  String foodName,
  List<String> selectedCategories,
) {
  final suggested = suggestFoodCategories(foodName);
  if (suggested.isEmpty) return null;
  final missing = suggested
      .where((category) => !selectedCategories.contains(category))
      .toList();
  if (missing.isEmpty) return null;
  return 'Suggested for "${foodName.trim()}": ${missing.join(', ')}.';
}
