import '../food_category.dart';
import '../guidance/guidance_selection.dart';
import '../quantity/quantity_math.dart';
import '../reminder.dart';

/// How a validated backup should be applied to the local database.
enum BackupImportMode { merge, replace }

/// Thrown when backup JSON fails structural or invariant validation.
class BackupValidationException implements Exception {
  const BackupValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Serializable snapshot of a single grocery batch row and optional photo.
class BackupBatchRecord {
  BackupBatchRecord({
    required this.id,
    required this.name,
    required num startingQty,
    required this.unit,
    required this.storage,
    String? category,
    Iterable<String>? categories,
    this.printedDate,
    this.printedTime,
    this.guidance,
    this.autoLeftoverDismissed = false,
    required this.createdAt,
    this.photoBase64,
  }) : categories = FoodCategory.normalizeList(
         categories ?? (category == null ? null : [category]),
       ),
       startingQty = normalizeQuantity(startingQty);

  final int id;
  final String name;
  final double startingQty;
  final String unit;
  final String storage;
  final List<String> categories;
  String get category => categories.first;
  final String? printedDate;
  final String? printedTime;
  final BatchGuidance? guidance;
  final bool autoLeftoverDismissed;
  final String createdAt;
  final String? photoBase64;
}

/// Serializable snapshot of a single append-only stock event row.
class BackupEventRecord {
  BackupEventRecord({
    required this.id,
    required this.batchId,
    required this.type,
    required num delta,
    this.reason,
    required this.createdAt,
    this.reversesId,
  }) : delta = normalizeQuantity(delta);

  final int id;
  final int batchId;
  final String type;
  final double delta;
  final String? reason;
  final String createdAt;
  final int? reversesId;
}

/// Serializable snapshot of a single append-only batch detail audit row.
class BackupBatchEditRecord {
  BackupBatchEditRecord({
    required this.id,
    required this.batchId,
    required this.oldName,
    required this.newName,
    required this.oldStorage,
    required this.newStorage,
    String? oldCategory,
    Iterable<String>? oldCategories,
    String? newCategory,
    Iterable<String>? newCategories,
    this.oldDate,
    this.newDate,
    required this.createdAt,
    this.photoChange,
    this.guidanceChange,
  }) : oldCategories = FoodCategory.normalizeList(
         oldCategories ?? (oldCategory == null ? null : [oldCategory]),
       ),
       newCategories = FoodCategory.normalizeList(
         newCategories ?? (newCategory == null ? null : [newCategory]),
       );

  final int id;
  final int batchId;
  final String oldName;
  final String newName;
  final String oldStorage;
  final String newStorage;
  final List<String> oldCategories;
  final List<String> newCategories;
  String get oldCategory => oldCategories.first;
  String get newCategory => newCategories.first;
  final String? oldDate;
  final String? newDate;
  final String createdAt;
  final String? photoChange;
  final String? guidanceChange;
}

/// Versioned offline JSON backup container for all FreshKeep local state.
class FreshKeepBackup {
  FreshKeepBackup({
    this.formatVersion = currentFormatVersion,
    this.dbSchemaVersion = currentDbSchemaVersion,
    this.appVersion = '1.0.0+1',
    required this.exportedAt,
    required this.includesPhotos,
    required this.batches,
    required this.events,
    required this.batchEdits,
    required this.reminderSettings,
    this.appPreferences = const {},
  });

  static const formatTag = 'freshkeep_backup';
  static const currentFormatVersion = 1;
  static const currentDbSchemaVersion = 11;

  final int formatVersion;
  final int dbSchemaVersion;
  final String appVersion;
  final DateTime exportedAt;
  final bool includesPhotos;
  final List<BackupBatchRecord> batches;
  final List<BackupEventRecord> events;
  final List<BackupBatchEditRecord> batchEdits;
  final ReminderSettings reminderSettings;
  final Map<String, String> appPreferences;

  int get photoCount =>
      batches.where((batch) => batch.photoBase64 != null).length;
}

/// Counts committed during an atomic backup import.
class BackupImportSummary {
  const BackupImportSummary({
    required this.batchesImported,
    required this.eventsImported,
    required this.editsImported,
    required this.photosImported,
    required this.mode,
  });

  final int batchesImported;
  final int eventsImported;
  final int editsImported;
  final int photosImported;
  final BackupImportMode mode;
}
