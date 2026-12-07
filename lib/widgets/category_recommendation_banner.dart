import 'package:flutter/material.dart';

import '../domain/food_category.dart';
import '../domain/suggest_food_categories.dart';
import '../domain/suggest_food_category.dart';

/// Displays an offline, 1-tap category recommendation banner when the food name
/// matches categories that are not yet included in [selectedCategories].
class CategoryRecommendationBanner extends StatelessWidget {
  const CategoryRecommendationBanner({
    super.key,
    required this.foodName,
    required this.selectedCategories,
    required this.enabled,
    required this.onApply,
  });

  final String foodName;
  final List<String> selectedCategories;
  final bool enabled;
  final ValueChanged<List<String>> onApply;

  @override
  Widget build(BuildContext context) {
    final suggested = suggestFoodCategories(foodName);
    final warning = categoriesMismatchWarning(foodName, selectedCategories);
    if (suggested.isEmpty || warning == null) {
      return const SizedBox.shrink();
    }

    final merged = FoodCategory.normalizeList([
      ...selectedCategories,
      ...suggested,
    ]);
    final actionLabel = suggested.length == 1
        ? 'Use ${suggested.first}'
        : 'Add ${suggested.join(' + ')}';

    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  size: 18,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  warning,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: enabled ? () => onApply(merged) : null,
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
