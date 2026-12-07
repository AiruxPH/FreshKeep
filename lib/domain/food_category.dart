import 'dart:convert';

/// Curated offline categories for organizing and searching inventory.
class FoodCategory {
  const FoodCategory._();

  static const defaultCategory = 'Other';
  static const leftoversCategory = 'Leftovers & Prepared';
  static const nonFoodCategory = 'Non-Food & Household';

  static const all = [
    'Produce',
    'Meat & Seafood',
    'Dairy & Eggs',
    'Grains & Bakery',
    'Canned & Dry',
    'Beverages',
    'Leftovers & Prepared',
    'Condiments & Sauces',
    'Non-Food & Household',
    'Other',
  ];

  /// Returns a valid category from [all], defaulting to [defaultCategory] when
  /// [raw] is null or blank. Throws [ArgumentError] for unrecognized non-empty
  /// categories.
  static String normalize(String? raw) {
    if (raw == null || raw.trim().isEmpty) return defaultCategory;
    final trimmed = raw.trim();
    if (!all.contains(trimmed)) {
      throw ArgumentError('Choose a supported food category.');
    }
    return trimmed;
  }

  /// Normalizes 1+ categories: validates each entry, deduplicates, preserves
  /// canonical [all] ordering, and removes `'Other'` when any specific category
  /// is selected. Defaults to `const ['Other']` when empty.
  static List<String> normalizeList(Iterable<String>? raw) {
    if (raw == null) return const [defaultCategory];
    final selected = <String>{};
    for (final item in raw) {
      final trimmed = item.trim();
      if (trimmed.isEmpty) continue;
      selected.add(normalize(trimmed));
    }
    if (selected.isEmpty) return const [defaultCategory];
    if (selected.length > 1) {
      selected.remove(defaultCategory);
    }
    return List<String>.unmodifiable(
      all.where((category) => selected.contains(category)),
    );
  }

  /// Encodes normalized categories as a JSON array string for SQLite storage.
  static String encodeStorage(Iterable<String> categories) =>
      jsonEncode(normalizeList(categories));

  /// Decodes either a JSON array string (`'["Dairy & Eggs","Leftovers & Prepared"]'`)
  /// or a legacy single-category string (`'Dairy & Eggs'`) into a normalized list.
  static List<String> decodeStorage(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [defaultCategory];
    final trimmed = raw.trim();
    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return normalizeList(decoded.map((e) => e.toString()));
        }
      } catch (_) {
        // Fall through to single-string handling if malformed.
      }
    }
    return normalizeList([trimmed]);
  }
}
