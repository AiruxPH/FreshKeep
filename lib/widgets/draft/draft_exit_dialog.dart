import 'package:flutter/material.dart';

import '../../domain/draft/grocery_draft_models.dart';

enum DraftExitAction { saveDraft, discard, keepEditing }

class DraftExitResult {
  const DraftExitResult({required this.action, this.title});

  final DraftExitAction action;
  final String? title;
}

/// Prompts the user when leaving `Add groceries` with unsaved rows, allowing
/// an optional custom draft title alongside Save draft / Discard / Keep editing.
Future<DraftExitResult> showDraftExitDialog(
  BuildContext context, {
  String? initialTitle,
}) async {
  final controller = TextEditingController(text: initialTitle ?? '');
  try {
    final result = await showDialog<DraftExitResult>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save grocery draft?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'You have unsaved entries. Save them as a draft to continue later, or discard them?',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Draft title (optional)',
                hintText: 'Auto-named from first food if blank',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              const DraftExitResult(action: DraftExitAction.keepEditing),
            ),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              const DraftExitResult(action: DraftExitAction.discard),
            ),
            child: Text(
              'Discard',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              DraftExitResult(
                action: DraftExitAction.saveDraft,
                title: controller.text.trim(),
              ),
            ),
            child: const Text('Save draft'),
          ),
        ],
      ),
    );
    return result ?? const DraftExitResult(action: DraftExitAction.keepEditing);
  } finally {
    controller.dispose();
  }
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
        'You have an unsaved grocery draft "${draft.displayTitle}" ($count ${count == 1 ? 'item' : 'items'}). Would you like to continue where you left off?',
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
