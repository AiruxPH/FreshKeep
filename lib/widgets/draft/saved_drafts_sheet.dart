import 'package:flutter/material.dart';

import '../../data/inventory_database.dart';
import '../../domain/draft/grocery_draft_models.dart';

class SavedDraftsSheetResult {
  const SavedDraftsSheetResult({this.resumeDraftId, this.startNew = false});

  final int? resumeDraftId;
  final bool startNew;
}

/// Modal sheet listing all locally saved grocery drafts, allowing the user to
/// resume any draft, delete individual drafts, or start a fresh entry.
Future<SavedDraftsSheetResult?> showSavedDraftsSheet(
  BuildContext context, {
  required InventoryDatabase database,
}) => showModalBottomSheet<SavedDraftsSheetResult>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _SavedDraftsSheet(database: database),
);

class _SavedDraftsSheet extends StatefulWidget {
  const _SavedDraftsSheet({required this.database});

  final InventoryDatabase database;

  @override
  State<_SavedDraftsSheet> createState() => _SavedDraftsSheetState();
}

class _SavedDraftsSheetState extends State<_SavedDraftsSheet> {
  List<SavedGroceryDraftSummary> _drafts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final drafts = await widget.database.listSavedGroceryDrafts();
      if (mounted) setState(() => _drafts = drafts);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(int draftId) async {
    await widget.database.deleteGroceryDraft(draftId);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Saved grocery drafts',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_drafts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No saved drafts.'),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _drafts.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final draft = _drafts[index];
                    final local = draft.updatedAt.toLocal();
                    final timeText =
                        '${loc.formatMediumDate(local)} · ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.edit_note_outlined),
                      title: Text(draft.displayTitle),
                      subtitle: Text(
                        '${draft.itemCount} ${draft.itemCount == 1 ? 'item' : 'items'} · $timeText',
                      ),
                      trailing: IconButton(
                        tooltip: 'Delete draft ${draft.displayTitle}',
                        onPressed: () => _delete(draft.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                      onTap: () => Navigator.pop(
                        context,
                        SavedDraftsSheetResult(resumeDraftId: draft.id),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('start-new-grocery-entry'),
              onPressed: () => Navigator.pop(
                context,
                const SavedDraftsSheetResult(startNew: true),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Start new entry'),
            ),
          ],
        ),
      ),
    );
  }
}
