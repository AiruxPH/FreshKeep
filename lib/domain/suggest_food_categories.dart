import 'food_category.dart';

class _CategoryRule {
  const _CategoryRule(this.category, this.keywords);
  final String category;
  final List<String> keywords;
}

/// Ordered so compound/specific phrases are matched and masked before base
/// ingredient words (e.g., "corned beef" -> Canned & Dry without also tagging
/// Meat & Seafood; "soy milk" -> Beverages without tagging Dairy & Eggs).
const List<_CategoryRule> _categoryRules = [
  _CategoryRule('Leftovers & Prepared', [
    'leftover',
    'leftovers',
    'cooked',
    'fried rice',
    'adobo',
    'sinigang',
    'ulam',
    'viand',
    'bento',
    'meal',
    'meals',
    'pizza',
    'burger',
    'burgers',
    'sandwich',
    'sandwiches',
    'curry',
    'stew',
    'mold',
    'molded',
    'moldy',
    'spoiled',
    'stale',
    'soured',
    'panis',
    'reheated',
    'opened',
    'day old',
  ]),
  _CategoryRule('Condiments & Sauces', [
    'soy sauce',
    'fish sauce',
    'oyster sauce',
    'hot sauce',
    'cooking oil',
    'olive oil',
    'sesame oil',
    'peanut butter',
    'vinegar',
    'ketchup',
    'mayo',
    'mayonnaise',
    'mustard',
    'patis',
    'bagoong',
    'oil',
    'dressing',
    'jam',
    'jelly',
    'honey',
    'syrup',
    'gravy',
    'sauce',
    'sauces',
    'seasoning',
    'spice',
    'spices',
  ]),
  _CategoryRule('Canned & Dry', [
    'corned beef',
    'canned tuna',
    'canned sardines',
    'canned',
    'instant',
    'ramen',
    'beans',
    'lentil',
    'lentils',
    'peanut',
    'peanuts',
    'almond',
    'almonds',
    'cashew',
    'cashews',
    'nut',
    'nuts',
    'sugar',
    'salt',
    'chips',
    'chip',
    'snack',
  ]),
  _CategoryRule('Beverages', [
    'soy milk',
    'oat milk',
    'almond milk',
    'water',
    'juice',
    'juices',
    'coffee',
    'tea',
    'soda',
    'cola',
    'softdrink',
    'beer',
    'wine',
    'smoothie',
    'smoothies',
    'shake',
    'shakes',
    'milo',
    'yakult',
    'drink',
    'drinks',
  ]),
  _CategoryRule('Non-Food & Household', [
    'dog food',
    'cat food',
    'pet food',
    'pet treat',
    'eye drops',
    'contact lens',
    'fabric conditioner',
    'insect spray',
    'paracetamol',
    'ibuprofen',
    'biogesic',
    'medicine',
    'medicines',
    'vitamin',
    'vitamins',
    'supplement',
    'supplements',
    'ointment',
    'bandaid',
    'alcohol',
    'antiseptic',
    'tablet',
    'tablets',
    'capsule',
    'capsules',
    'shampoo',
    'conditioner',
    'soap',
    'toothpaste',
    'toothbrush',
    'lotion',
    'sunscreen',
    'deodorant',
    'perfume',
    'lipstick',
    'foundation',
    'skincare',
    'serum',
    'moisturizer',
    'cosmetic',
    'cosmetics',
    'makeup',
    'diaper',
    'diapers',
    'wipes',
    'tissue',
    'detergent',
    'bleach',
    'disinfectant',
    'dishwashing',
    'cleaner',
    'baygon',
    'candle',
    'candles',
    'battery',
    'batteries',
  ]),
  _CategoryRule('Dairy & Eggs', [
    'egg',
    'eggs',
    'milk',
    'cheese',
    'cheddar',
    'mozzarella',
    'butter',
    'yogurt',
    'yoghurt',
    'cream',
    'margarine',
  ]),
  _CategoryRule('Meat & Seafood', [
    'chicken',
    'pork',
    'beef',
    'fish',
    'tuna',
    'salmon',
    'shrimp',
    'shrimps',
    'prawn',
    'prawns',
    'squid',
    'crab',
    'crabs',
    'bacon',
    'ham',
    'sausage',
    'sausages',
    'hotdog',
    'hotdogs',
    'tocino',
    'longganisa',
    'sardines',
    'bangus',
    'tilapia',
    'meat',
    'steak',
    'steaks',
    'turkey',
    'duck',
  ]),
  _CategoryRule('Produce', [
    'mango',
    'mangoes',
    'banana',
    'bananas',
    'apple',
    'apples',
    'orange',
    'oranges',
    'calamansi',
    'lemon',
    'lemons',
    'lime',
    'limes',
    'grape',
    'grapes',
    'tomato',
    'tomatoes',
    'potato',
    'potatoes',
    'onion',
    'onions',
    'garlic',
    'ginger',
    'carrot',
    'carrots',
    'cabbage',
    'lettuce',
    'spinach',
    'kangkong',
    'malunggay',
    'pechay',
    'broccoli',
    'cucumber',
    'cucumbers',
    'eggplant',
    'eggplants',
    'okra',
    'squash',
    'avocado',
    'avocados',
    'papaya',
    'papayas',
    'pineapple',
    'pineapples',
    'watermelon',
    'strawberry',
    'strawberries',
    'vegetable',
    'vegetables',
    'fruit',
    'fruits',
    'chili',
    'chilies',
    'pepper',
    'peppers',
    'herb',
    'herbs',
  ]),
  _CategoryRule('Grains & Bakery', [
    'rice',
    'bread',
    'loaf',
    'pandesal',
    'pasta',
    'spaghetti',
    'macaroni',
    'noodle',
    'noodles',
    'pancit',
    'oats',
    'oatmeal',
    'flour',
    'cereal',
    'tortilla',
    'bun',
    'buns',
    'bagel',
    'bagels',
    'cracker',
    'crackers',
    'biscuit',
    'biscuits',
    'cookie',
    'cookies',
    'cake',
    'cakes',
    'pastry',
    'pastries',
  ]),
];

/// Suggests one or more matching categories for [itemName] ordered canonically
/// by [FoodCategory.all], or returns an empty list when unrecognized.
///
/// Compound names like `"Leftover milk"` or `"Molded bread"` return multiple
/// categories (`['Dairy & Eggs', 'Leftovers & Prepared']`).
List<String> suggestFoodCategories(String itemName) {
  var working = itemName
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (working.isEmpty) return const [];

  final matched = <String>[];
  for (final rule in _categoryRules) {
    for (final keyword in rule.keywords) {
      final pattern = RegExp('(^|\\s)${RegExp.escape(keyword)}(\\s|\$)');
      if (pattern.hasMatch(working)) {
        if (!matched.contains(rule.category)) {
          matched.add(rule.category);
        }
        // Mask the matched phrase so compound tokens (e.g. "soy milk", "corned beef")
        // do not falsely trigger base-ingredient rules later in the list.
        working = working
            .replaceAll(pattern, ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
      }
    }
  }
  if (matched.isEmpty) return const [];
  return FoodCategory.normalizeList(matched);
}

/// Returns the highest-priority single category for [itemName] (matching the
/// rule table priority order), or `null` when unrecognized.
String? primarySuggestedCategory(String itemName) {
  var working = itemName
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (working.isEmpty) return null;
  for (final rule in _categoryRules) {
    for (final keyword in rule.keywords) {
      final pattern = RegExp('(^|\\s)${RegExp.escape(keyword)}(\\s|\$)');
      if (pattern.hasMatch(working)) return rule.category;
    }
  }
  return null;
}
