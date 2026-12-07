import 'food_category.dart';

enum ItemContextTone { info, advisory }

class ItemContextAdvisory {
  const ItemContextAdvisory({required this.tone, required this.message});

  final ItemContextTone tone;
  final String message;
}

const List<String> _nonExpirableKeywords = [
  'chair',
  'table',
  'desk',
  'sofa',
  'couch',
  'phone',
  'smartphone',
  'laptop',
  'tablet',
  'charger',
  'cable',
  'earphones',
  'headphones',
  'hammer',
  'screwdriver',
  'wrench',
  'shoes',
  'sneakers',
  'shirt',
  'pants',
  'jeans',
  'jacket',
  'bag',
  'backpack',
  'notebook',
  'pen',
  'pencil',
  'umbrella',
  'plate',
  'cup',
  'mug',
  'spoon',
  'fork',
  'knife',
  'towel',
  'pillow',
  'blanket',
  'book',
  'key',
  'keys',
  'wallet',
];

/// Evaluates whether [itemName] or [selectedCategories] represents an expirable
/// non-food item or a likely non-expirable household object. Never blocks save.
ItemContextAdvisory? evaluateItemContext(
  String itemName,
  List<String> selectedCategories,
) {
  if (selectedCategories.contains(FoodCategory.nonFoodCategory)) {
    return const ItemContextAdvisory(
      tone: ItemContextTone.info,
      message:
          'Tracked as an expirable non-food item. Food storage guidance does not apply.',
    );
  }

  final normalized = itemName
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (normalized.isEmpty) return null;

  for (final keyword in _nonExpirableKeywords) {
    final pattern = RegExp('(^|\\s)${RegExp.escape(keyword)}(\\s|\$)');
    if (pattern.hasMatch(normalized)) {
      return const ItemContextAdvisory(
        tone: ItemContextTone.advisory,
        message:
            'This looks like a non-expirable item. FreshKeep is designed for groceries and expirable goods, but you can still save it if needed.',
      );
    }
  }
  return null;
}
