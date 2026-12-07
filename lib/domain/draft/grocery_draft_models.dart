import '../food_category.dart';
import '../food_photo.dart';

/// Serializable snapshot of a single row in `AddGroceriesScreen`.
class SavedGroceryDraftRow {
  const SavedGroceryDraftRow({
    this.name = '',
    this.quantityText = '1',
    this.unit = 'pieces',
    this.storage = 'Pantry',
    this.categories = const [FoodCategory.defaultCategory],
    this.categoryManuallySet = false,
    this.printedDate,
    this.printedTime,
    this.hasPhoto = false,
    this.photo,
  });

  final String name;
  final String quantityText;
  final String unit;
  final String storage;
  final List<String> categories;
  final bool categoryManuallySet;
  final String? printedDate;
  final String? printedTime;
  final bool hasPhoto;
  final FoodPhoto? photo;

  bool get isMeaningful {
    final normalizedCats = FoodCategory.normalizeList(categories);
    final hasSpecificCategory =
        normalizedCats.length > 1 ||
        normalizedCats.first != FoodCategory.defaultCategory;
    return name.trim().isNotEmpty ||
        quantityText.trim() != '1' ||
        unit != 'pieces' ||
        storage != 'Pantry' ||
        hasSpecificCategory ||
        printedDate != null ||
        printedTime != null ||
        hasPhoto ||
        photo != null;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'quantityText': quantityText,
    'unit': unit,
    'storage': storage,
    'categories': FoodCategory.normalizeList(categories),
    'categoryManuallySet': categoryManuallySet,
    'printedDate': printedDate,
    'printedTime': printedTime,
    'hasPhoto': hasPhoto || photo != null,
  };

  factory SavedGroceryDraftRow.fromJson(
    Map<String, dynamic> json, {
    FoodPhoto? photo,
  }) {
    final rawCategories = json['categories'];
    final categories = rawCategories is List
        ? FoodCategory.normalizeList(rawCategories.map((e) => e.toString()))
        : const [FoodCategory.defaultCategory];
    return SavedGroceryDraftRow(
      name: (json['name'] as String?) ?? '',
      quantityText: (json['quantityText'] as String?) ?? '1',
      unit: (json['unit'] as String?) ?? 'pieces',
      storage: (json['storage'] as String?) ?? 'Pantry',
      categories: categories,
      categoryManuallySet: (json['categoryManuallySet'] as bool?) ?? false,
      printedDate: json['printedDate'] as String?,
      printedTime: json['printedTime'] as String?,
      hasPhoto: ((json['hasPhoto'] as bool?) ?? false) || photo != null,
      photo: photo,
    );
  }
}

/// Crash-safe local draft of unsaved `AddGroceriesScreen` rows.
class SavedGroceryDraft {
  const SavedGroceryDraft({
    this.id,
    this.title,
    required this.updatedAt,
    required this.rows,
  });

  final int? id;
  final String? title;
  final DateTime updatedAt;
  final List<SavedGroceryDraftRow> rows;

  bool get isMeaningful =>
      rows.length > 1 || rows.any((row) => row.isMeaningful);

  String get displayTitle => computeDraftDisplayTitle(title, rows);

  Map<String, dynamic> toJson() => {
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'rows': [for (final row in rows) row.toJson()],
  };

  factory SavedGroceryDraft.fromJson(
    Map<String, dynamic> json, {
    int? id,
    String? title,
    Map<int, FoodPhoto> photosByRow = const {},
  }) {
    final rawRows = (json['rows'] as List?) ?? const [];
    final rows = <SavedGroceryDraftRow>[];
    for (var i = 0; i < rawRows.length; i++) {
      final item = rawRows[i];
      if (item is Map<String, dynamic>) {
        rows.add(SavedGroceryDraftRow.fromJson(item, photo: photosByRow[i]));
      }
    }
    return SavedGroceryDraft(
      id: id,
      title: title,
      updatedAt:
          DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          DateTime.now().toUtc(),
      rows: rows,
    );
  }
}

/// Lightweight summary for listing saved drafts without loading photo BLOBs.
class SavedGroceryDraftSummary {
  const SavedGroceryDraftSummary({
    required this.id,
    required this.displayTitle,
    required this.itemCount,
    required this.updatedAt,
    required this.hasPhotos,
  });

  final int id;
  final String displayTitle;
  final int itemCount;
  final DateTime updatedAt;
  final bool hasPhotos;
}

String computeDraftDisplayTitle(
  String? customTitle,
  List<SavedGroceryDraftRow> rows,
) {
  final trimmed = customTitle?.trim();
  if (trimmed != null && trimmed.isNotEmpty) return trimmed;
  final firstNamed = rows
      .map((r) => r.name.trim())
      .firstWhere((n) => n.isNotEmpty, orElse: () => '');
  if (firstNamed.isEmpty) {
    return rows.length > 1 ? 'Untitled draft (${rows.length} items)' : 'Untitled draft';
  }
  return rows.length > 1
      ? '$firstNamed + ${rows.length - 1} more'
      : firstNamed;
}
