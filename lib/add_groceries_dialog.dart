import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data/inventory_database.dart';
import 'domain/batch.dart';
import 'domain/category_and_storage_descriptions.dart';
import 'domain/draft/grocery_draft_models.dart';
import 'domain/food_category.dart';
import 'domain/food_photo.dart';
import 'domain/item_context_advisory.dart';
import 'domain/ocr/ocr_models.dart';
import 'domain/quantity/format_quantity.dart';
import 'domain/quantity/validate_quantity.dart';
import 'domain/suggest_food_categories.dart';
import 'ocr/ocr_service.dart';
import 'ocr/pick_scan_image.dart';
import 'ocr/scan_label_screen.dart';
import 'widgets/category_chips_selector.dart';
import 'widgets/category_recommendation_banner.dart';
import 'widgets/draft/draft_exit_dialog.dart';
import 'widgets/food_photo.dart';
import 'widgets/item_context_banner.dart';
import 'widgets/storage_tooltip_helper.dart';

class AddGroceriesScreen extends StatefulWidget {
  const AddGroceriesScreen({
    super.key,
    required this.database,
    this.pickPhoto = pickFoodPhoto,
    this.takePhoto = takeFoodPhoto,
    this.initialDrafts = const [],
    this.initialDraftId,
    this.promptForExistingDrafts = true,
    this.ocrService,
    this.pickScanImage,
  });
  final InventoryDatabase database;
  final PickFoodPhoto pickPhoto;
  final PickFoodPhoto takePhoto;
  final List<OcrGroceryDraft> initialDrafts;
  final int? initialDraftId;
  final bool promptForExistingDrafts;
  final OcrService? ocrService;
  final PickScanImage? pickScanImage;
  @override
  State<AddGroceriesScreen> createState() => _AddGroceriesScreenState();
}

class _DraftRow {
  final key = GlobalKey();
  final name = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final focus = FocusNode();
  String unit = 'pieces';
  String storage = 'Pantry';
  List<String> categories = const [FoodCategory.defaultCategory];
  bool categoryManuallySet = false;
  bool storageExpanded = false;
  DateTime? date;
  TimeOfDay? time;
  FoodPhoto? photo;

  SavedGroceryDraftRow toSavedDraftRow() => SavedGroceryDraftRow(
    name: name.text,
    quantityText: quantity.text,
    unit: unit,
    storage: storage,
    categories: categories,
    categoryManuallySet: categoryManuallySet,
    printedDate: date == null ? null : BatchDraft.dateOnly(date!),
    printedTime: date == null || time == null
        ? null
        : BatchDraft.timeOnly(time!.hour, time!.minute),
    hasPhoto: photo != null,
    photo: photo,
  );

  BatchDraft toBatch() => BatchDraft(
    photo: photo,
    name: name.text,
    quantity: parseQuantityInput(quantity.text, unit)!,
    unit: unit,
    storage: storage,
    categories: categories,
    printedDate: date == null ? null : BatchDraft.dateOnly(date!),
    printedTime: date == null || time == null
        ? null
        : BatchDraft.timeOnly(time!.hour, time!.minute),
  );
  void dispose() {
    name.dispose();
    quantity.dispose();
    focus.dispose();
  }
}

class _AddGroceriesScreenState extends State<AddGroceriesScreen>
    with WidgetsBindingObserver {
  final _form = GlobalKey<FormState>();
  final _rows = <_DraftRow>[];
  // Retire removed controllers only after their fields leave the tree.
  final _retired = <_DraftRow>[];
  List<String> _names = [];
  bool _saving = false;
  bool _ocrDrafted = false;
  bool _draftSavedBadge = false;
  bool _dirtySinceDraftSave = false;
  bool _photosDirty = false;
  bool _promptingExit = false;
  int? _activeDraftId;
  String? _draftTitle;
  Timer? _autoSaveTimer;
  String? _error;
  bool _namesFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _activeDraftId = widget.initialDraftId;
    if (widget.initialDraftId != null) {
      _rows.add(_DraftRow());
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _loadDraftById(widget.initialDraftId!),
      );
    } else if (widget.initialDrafts.isEmpty) {
      _rows.add(_DraftRow());
      if (widget.promptForExistingDrafts) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _checkSavedDraft());
      }
    } else {
      _ocrDrafted = true;
      for (final draft in widget.initialDrafts) {
        final row = _DraftRow();
        row.name.text = draft.name;
        if (draft.quantity != null && draft.unit != null) {
          row.quantity.text = formatQuantityValue(draft.quantity!);
          row.unit = draft.unit!;
        }
        final suggested = suggestFoodCategories(draft.name);
        row.categories = suggested.isEmpty
            ? const [FoodCategory.defaultCategory]
            : suggested;
        row.date = draft.printedDate == null
            ? null
            : DateTime.tryParse(draft.printedDate!);
        row.storageExpanded = row.date != null;
        row.photo = draft.photo;
        _rows.add(row);
      }
    }
    _loadNames();
    if (widget.pickPhoto == pickFoodPhoto && widget.takePhoto == takeFoodPhoto) {
      _recoverLost();
    }
    _autoSaveTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _autoSaveDraftIfNeeded(),
    );
  }

  void _markDirty({bool photoChanged = false}) {
    _dirtySinceDraftSave = true;
    if (photoChanged) _photosDirty = true;
    if (_draftSavedBadge) {
      _draftSavedBadge = false;
    }
  }

  SavedGroceryDraft _buildSavedDraft() => SavedGroceryDraft(
    id: _activeDraftId,
    title: _draftTitle,
    updatedAt: DateTime.now().toUtc(),
    rows: [for (final row in _rows) row.toSavedDraftRow()],
  );

  bool get _hasUnsavedContent => _buildSavedDraft().isMeaningful;

  void _applySavedDraft(SavedGroceryDraft saved) {
    setState(() {
      _activeDraftId = saved.id;
      _draftTitle = saved.title;
      for (final old in _rows) {
        _retired.add(old);
      }
      _rows.clear();
      for (final item in saved.rows) {
        final row = _DraftRow();
        row.name.text = item.name;
        row.quantity.text = item.quantityText;
        row.unit = item.unit;
        row.storage = item.storage;
        row.categories = item.categories;
        row.categoryManuallySet = item.categoryManuallySet;
        row.date = item.printedDate == null
            ? null
            : DateTime.tryParse(item.printedDate!);
        if (item.printedTime != null) {
          final parts = item.printedTime!.split(':');
          if (parts.length == 2) {
            final h = int.tryParse(parts[0]);
            final m = int.tryParse(parts[1]);
            if (h != null && m != null) {
              row.time = TimeOfDay(hour: h, minute: m);
            }
          }
        }
        row.photo = item.photo;
        row.storageExpanded =
            row.date != null ||
            row.storage != 'Pantry' ||
            row.categories.length > 1 ||
            row.categories.first != FoodCategory.defaultCategory;
        _rows.add(row);
      }
      _draftSavedBadge = true;
      _dirtySinceDraftSave = false;
      _photosDirty = false;
    });
  }

  Future<void> _loadDraftById(int draftId) async {
    try {
      final saved = await widget.database.loadGroceryDraftById(draftId);
      if (!mounted || saved == null) return;
      _applySavedDraft(saved);
    } catch (_) {
      // Fall back to empty row if draft cannot be loaded.
    }
  }

  Future<void> _checkSavedDraft() async {
    try {
      final saved = await widget.database.loadSavedGroceryDraft();
      if (!mounted || saved == null || !saved.isMeaningful) return;
      final resume = await showResumeDraftDialog(context, saved);
      if (!mounted) return;
      if (resume) {
        _applySavedDraft(saved);
      } else {
        _activeDraftId = null;
        _draftTitle = null;
      }
    } catch (_) {
      // Ignore draft load errors so manual entry remains available.
    }
  }

  Future<void> _autoSaveDraftIfNeeded({bool force = false}) async {
    if (_saving) return;
    if (!force && !_dirtySinceDraftSave) return;
    final draft = _buildSavedDraft();
    if (!draft.isMeaningful) return;
    try {
      final savedId = await widget.database.saveGroceryDraft(
        draft,
        savePhotos: _photosDirty || force,
      );
      _activeDraftId = savedId;
      _dirtySinceDraftSave = false;
      _photosDirty = false;
      if (mounted) {
        setState(() => _draftSavedBadge = true);
      }
    } catch (_) {
      // Non-fatal; next interval or manual exit can retry.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_autoSaveDraftIfNeeded(force: true));
    }
  }

  Future<void> _handleExitRequest() async {
    if (_saving || _promptingExit) return;
    if (!_hasUnsavedContent) {
      if (_activeDraftId != null) {
        await widget.database.deleteGroceryDraft(_activeDraftId!);
      }
      if (mounted) Navigator.pop(context);
      return;
    }
    _promptingExit = true;
    try {
      final result = await showDraftExitDialog(
        context,
        initialTitle: _draftTitle,
      );
      if (!mounted) return;
      switch (result.action) {
        case DraftExitAction.saveDraft:
          _draftTitle = result.title;
          await _autoSaveDraftIfNeeded(force: true);
          if (mounted) Navigator.pop(context);
        case DraftExitAction.discard:
          if (_activeDraftId != null) {
            await widget.database.deleteGroceryDraft(_activeDraftId!);
          }
          if (mounted) Navigator.pop(context);
        case DraftExitAction.keepEditing:
          break;
      }
    } finally {
      _promptingExit = false;
    }
  }

  Future<void> _recoverLost() async {
    final recovered = await recoverLostPhoto();
    if (recovered != null &&
        mounted &&
        _rows.isNotEmpty &&
        _rows.first.photo == null) {
      setState(() => _rows.first.photo = recovered);
    }
  }

  Future<void> _loadNames() async {
    try {
      final names = await widget.database.previousFoodNames();
      if (mounted) {
        setState(() {
          _names = names;
          _namesFailed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _namesFailed = true);
    }
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    for (final row in [..._rows, ..._retired]) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_form.currentState!.validate()) {
      setState(
        () => _error = 'Check the highlighted rows. Nothing has been saved.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final drafts = _rows.map((row) => row.toBatch()).toList();
      await widget.database.addBatches(drafts);
      if (_activeDraftId != null) {
        await widget.database.deleteGroceryDraft(_activeDraftId!);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save your groceries. No rows were saved. Please try again.';
        });
      }
    }
  }

  Widget _foodName(_DraftRow row, int index) => RawAutocomplete<String>(
    textEditingController: row.name,
    focusNode: row.focus,
    onSelected: (selection) => setState(() {
      _markDirty();
      if (!row.categoryManuallySet) {
        final suggested = suggestFoodCategories(selection);
        row.categories = suggested.isEmpty
            ? const [FoodCategory.defaultCategory]
            : suggested;
      }
    }),
    optionsBuilder: (value) => _saving || value.text.trim().isEmpty
        ? const Iterable<String>.empty()
        : _names
              .where(
                (name) => name.toLowerCase().contains(
                  value.text.trim().toLowerCase(),
                ),
              )
              .take(8),
    fieldViewBuilder: (context, controller, focus, submit) => TextFormField(
      key: ValueKey('name-${row.key}'),
      controller: controller,
      focusNode: focus,
      enabled: !_saving,
      autofocus: index == 0 && widget.initialDrafts.isEmpty,
      maxLength: 100,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Food name',
        hintText: 'e.g. Eggs',
        counterText: '',
        suffixIcon: _FieldHelp(
          'Search names you have saved before. Reusing a name does not copy an old quantity or date.',
        ),
      ),
      validator: (value) => value == null || value.trim().isEmpty
          ? 'Enter a food name.'
          : value.trim().length > 100
          ? 'Use at most 100 characters.'
          : null,
      onChanged: (value) => setState(() {
        _markDirty();
        if (!row.categoryManuallySet) {
          final suggested = suggestFoodCategories(value);
          row.categories = suggested.isEmpty
              ? const [FoodCategory.defaultCategory]
              : suggested;
        }
      }),
      onFieldSubmitted: (_) => submit(),
    ),
    optionsViewBuilder: (context, select, options) => Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: 200,
            maxWidth: math.min(380, MediaQuery.sizeOf(context).width - 64),
          ),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: options
                .map(
                  (name) =>
                      ListTile(title: Text(name), onTap: () => select(name)),
                )
                .toList(),
          ),
        ),
      ),
    ),
  );

  Widget _entry(_DraftRow row, int index) => Card(
    key: row.key,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Food ${index + 1}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Remove grocery ${index + 1}',
                onPressed: _saving || _rows.length == 1
                    ? null
                    : () => setState(() {
                        _rows.remove(row);
                        _retired.add(row);
                        _markDirty(photoChanged: true);
                      }),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
          _foodName(row, index),
          FoodPhotoEditor(
            photo: row.photo,
            enabled: !_saving,
            pick: widget.pickPhoto,
            capture: widget.takePhoto,
            onChanged: (photo) => setState(() {
              row.photo = photo;
              _markDirty(photoChanged: true);
            }),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final allowsDecimal = unitAllowsDecimals(row.unit);
              final quantity = TextFormField(
                controller: row.quantity,
                enabled: !_saving,
                onChanged: (_) => _markDirty(),
                keyboardType: allowsDecimal
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  errorMaxLines: 3,
                  suffixIcon: _FieldHelp(
                    'Use whole numbers for pieces. Grams (g) and mL accept up to 2 decimal places.',
                  ),
                ),
                validator: (value) {
                  final parsed = parseQuantityInput(value ?? '', row.unit);
                  if (parsed == null) {
                    return allowsDecimal
                        ? 'Enter a number (up to 2 decimals) from 0.01 to 1,000,000,000.'
                        : 'Enter a whole number from 1 to 1,000,000,000.';
                  }
                  return validateQuantityForUnit(parsed, row.unit);
                },
              );
              final unit = DropdownButtonFormField<String>(
                initialValue: row.unit,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: BatchDraft.units
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: _saving
                    ? null
                    : (value) => setState(() {
                        row.unit = value!;
                        _markDirty();
                      }),
              );
              if (constraints.maxWidth < 280 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.5) {
                return Column(
                  children: [quantity, const SizedBox(height: 12), unit],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: quantity),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: unit),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
            maintainState: true,
            initiallyExpanded: row.storageExpanded,
            onExpansionChanged: (expanded) =>
                setState(() => row.storageExpanded = expanded),
            title: const Text('Storage & date'),
            subtitle: Text(
              '${row.categories.join(', ')} · ${row.storage} · ${row.date == null ? 'Date unknown' : row.date != null && row.time != null ? '${BatchDraft.dateOnly(row.date!)} ${BatchDraft.timeOnly(row.time!.hour, row.time!.minute)}' : BatchDraft.dateOnly(row.date!)}',
            ),
            children: [
              CategoryChipsSelector(
                selectedCategories: row.categories,
                enabled: !_saving,
                onChanged: (next) => setState(() {
                  row.categories = next;
                  row.categoryManuallySet = true;
                  _markDirty();
                }),
              ),
              CategoryRecommendationBanner(
                foodName: row.name.text,
                selectedCategories: row.categories,
                enabled: !_saving,
                onApply: (suggested) => setState(() {
                  row.categories = suggested;
                  row.categoryManuallySet = false;
                  _markDirty();
                }),
              ),
              if (evaluateItemContext(row.name.text, row.categories)
                  case final advisory?)
                ItemContextBanner(advisory: advisory),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: row.storage,
                      decoration: const InputDecoration(labelText: 'Storage'),
                      items: BatchDraft.locations
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Tooltip(
                                message: storageLocationDescription(value),
                                child: Text(value),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _saving
                          ? null
                          : (value) => setState(() {
                              row.storage = value!;
                              _markDirty();
                            }),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Explain storage locations',
                    onPressed: () => showStorageGuideDialog(context),
                    icon: const Icon(Icons.help_outline, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _saving
                    ? null
                    : () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: row.date ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100, 12, 31),
                        );
                        if (date != null && mounted) {
                          setState(() {
                            row.date = date;
                            _markDirty();
                          });
                        }
                      },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  row.date == null
                      ? 'Add expiry date'
                      : BatchDraft.dateOnly(row.date!),
                ),
              ),
              if (row.date != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _saving
                      ? null
                      : () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: row.time ?? TimeOfDay.now(),
                          );
                          if (picked != null && mounted) {
                            setState(() {
                              row.time = picked;
                              _markDirty();
                            });
                          }
                        },
                  icon: const Icon(Icons.access_time_outlined),
                  label: Text(
                    row.time == null
                        ? 'Add expiry time (optional)'
                        : BatchDraft.timeOnly(row.time!.hour, row.time!.minute),
                  ),
                ),
                if (row.time != null)
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                              row.time = null;
                              _markDirty();
                            }),
                    child: const Text('Clear time'),
                  ),
              ],
              if (row.date != null)
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => setState(() {
                            row.date = null;
                            row.time = null;
                            _markDirty();
                          }),
                  child: const Text('Clear date'),
                ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'No readable date? Leave it unknown. Use only the date on this packaging.',
                ),
              ),
            ],
          ),
          if (!row.storageExpanded) ...[
            CategoryRecommendationBanner(
              foodName: row.name.text,
              selectedCategories: row.categories,
              enabled: !_saving,
              onApply: (suggested) => setState(() {
                row.categories = suggested;
                row.categoryManuallySet = false;
                _markDirty();
              }),
            ),
            if (evaluateItemContext(row.name.text, row.categories)
                case final advisory?)
              ItemContextBanner(advisory: advisory),
          ],
        ],
      ),
    ),
  );

  void _addRow() {
    final row = _DraftRow();
    setState(() {
      _rows.add(row);
      _markDirty();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final context = row.key.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 250),
          alignment: 0.05,
        );
      }
      row.focus.requestFocus();
    });
  }

  Future<void> _scanLabel() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final draft = await Navigator.of(context).push<OcrGroceryDraft>(
      MaterialPageRoute<OcrGroceryDraft>(
        fullscreenDialog: true,
        builder: (_) => ScanLabelScreen(
          returnDraftOnly: true,
          ocrService: widget.ocrService,
          pickImage: widget.pickScanImage ?? pickScanImageFromSource,
        ),
      ),
    );
    if (!mounted || draft == null) return;
    setState(() {
      _error = null;
      _ocrDrafted = true;
      final last = _rows.last;
      final lastUntouched =
          last.name.text.trim().isEmpty &&
          last.quantity.text.trim() == '1' &&
          last.date == null &&
          last.photo == null;
      final target = lastUntouched ? last : _DraftRow();
      target.name.text = draft.name;
      if (draft.quantity != null && draft.unit != null) {
        target.quantity.text = formatQuantityValue(draft.quantity!);
        target.unit = draft.unit!;
      }
      if (!target.categoryManuallySet) {
        final suggested = suggestFoodCategories(draft.name);
        target.categories = suggested.isEmpty
            ? const [FoodCategory.defaultCategory]
            : suggested;
      }
      target.date = draft.printedDate == null
          ? null
          : DateTime.tryParse(draft.printedDate!);
      if (target.date != null) target.storageExpanded = true;
      target.photo = draft.photo;
      if (!lastUntouched) {
        _rows.add(target);
      }
      _markDirty(photoChanged: draft.photo != null);
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) {
        unawaited(_handleExitRequest());
      }
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _saving ? null : _handleExitRequest,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Add groceries'),
        actions: [
          if (_draftSavedBadge)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                visualDensity: VisualDensity.compact,
                label: const Text('Draft saved'),
              ),
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Use separate entries for different foods or expiry dates.',
                  ),
                  if (_ocrDrafted) ...[
                    const SizedBox(height: 10),
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Drafted from label scan. Review name, quantity, storage, and expiry date before saving.',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_namesFailed)
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Name suggestions are unavailable. You can still type.',
                          ),
                        ),
                        TextButton(
                          onPressed: _saving ? null : _loadNames,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  for (var index = 0; index < _rows.length; index++)
                    _entry(_rows[index], index),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const ValueKey('add-grocery-row'),
                    onPressed: _saving ? null : _addRow,
                    icon: const Icon(Icons.add),
                    label: const Text('Add another food'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('scan-label-button'),
                    onPressed: _saving ? null : _scanLabel,
                    icon: const Icon(Icons.document_scanner_outlined),
                    label: const Text('Scan label (beta)'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      Text(
                        '${_rows.length} ${_rows.length == 1 ? 'entry' : 'entries'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      if (MediaQuery.textScalerOf(context).scale(1) > 1.5) ...[
                        FilledButton(
                          key: const ValueKey('save-groceries'),
                          onPressed: _saving ? null : _save,
                          child: Text(_saving ? 'Saving…' : 'Save groceries'),
                        ),
                        TextButton(
                          onPressed: _saving ? null : _handleExitRequest,
                          child: const Text('Cancel'),
                        ),
                      ] else
                        Row(
                          children: [
                            TextButton(
                              onPressed: _saving ? null : _handleExitRequest,
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: FilledButton(
                                key: const ValueKey('save-groceries'),
                                onPressed: _saving ? null : _save,
                                child: Text(
                                  _saving ? 'Saving…' : 'Save groceries',
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _FieldHelp extends StatelessWidget {
  const _FieldHelp(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: message,
    triggerMode: TooltipTriggerMode.tap,
    waitDuration: const Duration(milliseconds: 400),
    showDuration: const Duration(seconds: 6),
    child: const Padding(
      padding: EdgeInsets.all(12),
      child: Icon(Icons.help_outline, size: 20),
    ),
  );
}
