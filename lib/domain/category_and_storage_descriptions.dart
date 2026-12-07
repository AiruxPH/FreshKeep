/// Returns a concise, user-friendly explanation of what belongs in [category].
String foodCategoryDescription(String category) => switch (category) {
  'Produce' => 'Fresh fruits, vegetables, leafy greens, and culinary herbs.',
  'Meat & Seafood' => 'Raw or fresh poultry, pork, beef, fish, and shellfish.',
  'Dairy & Eggs' => 'Milk, cheese, butter, yogurt, cream, and shell eggs.',
  'Grains & Bakery' => 'Bread, pastries, rice, pasta, noodles, oats, and flour.',
  'Canned & Dry' => 'Canned goods, instant noodles, snacks, nuts, sugar, and dry staples.',
  'Beverages' => 'Water, juices, coffee, tea, soft drinks, and plant-based milks.',
  'Leftovers & Prepared' =>
    'Cooked meals, opened/day-old items, and aging or molded foods needing prompt review.',
  'Condiments & Sauces' => 'Oils, soy sauce, vinegar, dressings, jams, spreads, and spices.',
  'Non-Food & Household' =>
    'Expirable non-food items like medicine, vitamins, toiletries, cosmetics, cleaning supplies, pet food, and batteries.',
  _ => 'Items that do not fit another specific category.',
};

/// Returns a concise, user-friendly explanation of [storage].
String storageLocationDescription(String storage) => switch (storage) {
  'Pantry' =>
    'Cool, dry room-temperature shelf or cabinet away from heat and sunlight.',
  'Fridge' =>
    'Chilled refrigerator compartment (~1–4 °C) for fresh perishables and opened items.',
  'Freezer' =>
    'Frozen storage (≤ −18 °C) for long-term preservation of meats, bread, and meals.',
  _ => 'Storage location for this batch.',
};
