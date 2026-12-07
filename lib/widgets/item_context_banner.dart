import 'package:flutter/material.dart';

import '../domain/item_context_advisory.dart';

/// Non-blocking context banner clarifying expirable non-food items or gently
/// advising when an entry looks like a non-expirable household object.
class ItemContextBanner extends StatelessWidget {
  const ItemContextBanner({super.key, required this.advisory});

  final ItemContextAdvisory advisory;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isAdvisory = advisory.tone == ItemContextTone.advisory;
    final bg = isAdvisory
        ? scheme.tertiaryContainer
        : scheme.secondaryContainer;
    final fg = isAdvisory
        ? scheme.onTertiaryContainer
        : scheme.onSecondaryContainer;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isAdvisory ? Icons.info_outline : Icons.inventory_2_outlined,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              advisory.message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
