import 'package:flutter/material.dart';

import '../domain/batch.dart';
import '../domain/category_and_storage_descriptions.dart';

/// Shows a concise reference dialog explaining Pantry, Fridge, and Freezer.
Future<void> showStorageGuideDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Storage location guide'),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final location in BatchDraft.locations) ...[
            Text(
              location,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              storageLocationDescription(location),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
          ],
        ],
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
