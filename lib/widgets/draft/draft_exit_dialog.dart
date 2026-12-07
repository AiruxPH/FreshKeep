import 'package:flutter/material.dart';

import '../../domain/draft/grocery_draft_models.dart';

enum DraftExitAction { saveDraft, discard, keepEditing }

/// Prompts the user when leaving `Add groceries` with unsaved rows.
Future<DraftExitAction> showDraftExitDialog(BuildContext context) async {
  final result = await showDialog<DraftExitAction>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Save grocery draft?'),
      content: const Text(
        'You have unsaved entries. Save them as a draft to continue later, or discard them?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, DraftExitAction.keepEditing),
          child: const Text('Keep editing'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, DraftExitAction.discard),
          child: Text(
            'Discard',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, DraftExitAction.saveDraft),
          child: const Text('Save draft'),
        ),
      ],
    ),
  );
  return result ?? DraftExitAction.keepEditing;
}

/// Prompts the user when opening `Add groceries` while a saved draft exists.
Future<bool> showResumeDraftDialog(
  BuildContext context,
  SavedGroceryDraft draft,
) async {
  final count = draft.rows.length;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('Resume saved draft?'),
      content: Text(
        'You have an unsaved grocery draft ($count ${count == 1 ? 'item' : 'items'}). Would you like to continue where you left off?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Start fresh'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Resume draft'),
        ),
      ],
    ),
  );
  return result ?? true;
}
