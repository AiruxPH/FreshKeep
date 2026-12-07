import 'package:flutter/material.dart';

import '../domain/category_and_storage_descriptions.dart';
import '../domain/food_category.dart';

/// Shows a concise reference dialog explaining all curated categories.
Future<void> showCategoryGuideDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Category guide'),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'You can select one or more categories for any entry (for example, "Leftovers & Prepared" + "Dairy & Eggs").',
            ),
            const SizedBox(height: 12),
            for (final category in FoodCategory.all) ...[
              Text(
                category,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                foodCategoryDescription(category),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  ),
);

/// Interactive multi-select `FilterChip` picker for 1+ categories with hover/
/// long-press tooltips and a 1-tap category guide button.
class CategoryChipsSelector extends StatelessWidget {
  const CategoryChipsSelector({
    super.key,
    required this.selectedCategories,
    required this.onChanged,
    this.enabled = true,
  });

  final List<String> selectedCategories;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;

  void _toggle(String category, bool selected) {
    final next = List<String>.of(selectedCategories);
    if (category == FoodCategory.defaultCategory) {
      onChanged(const [FoodCategory.defaultCategory]);
      return;
    }
    if (selected) {
      next.remove(FoodCategory.defaultCategory);
      if (!next.contains(category)) next.add(category);
    } else {
      next.remove(category);
    }
    onChanged(FoodCategory.normalizeList(next));
  }

  @override
  Widget build(BuildContext context) {
    final normalized = FoodCategory.normalizeList(selectedCategories);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Categories (pick 1 or more)',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            IconButton(
              tooltip: 'Explain categories',
              visualDensity: VisualDensity.compact,
              onPressed: () => showCategoryGuideDialog(context),
              icon: const Icon(Icons.help_outline, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final category in FoodCategory.all)
              Tooltip(
                message: foodCategoryDescription(category),
                child: FilterChip(
                  label: Text(category),
                  selected: normalized.contains(category),
                  onSelected: enabled
                      ? (selected) => _toggle(category, selected)
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
