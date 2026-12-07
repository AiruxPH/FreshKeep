import '../suggest_food_categories.dart';
import 'ocr_models.dart';

final RegExp _dateLikeLineRegex = RegExp(
  r'^(?:EXP(?:IRY|IRES|IRATION)?|BEST\s*BEFORE|BEST\s*BY|BBE|BB|USE\s*BEFORE|USE\s*BY|CONSUME\s*BY|SELL\s*BY|MFG|MFD|PROD(?:UCTION)?|PKD|PACKED|LOT|BATCH|SKU|BARCODE)\b',
  caseSensitive: false,
);

final RegExp _standaloneDateRegex = RegExp(
  r'^(?:20\d{2}[/\.\-\s]\d{1,2}[/\.\-\s]\d{1,2}|\d{1,2}[/\.\-\s]\d{1,2}[/\.\-\s]\d{2,4}|\d{1,2}\s+[A-Za-z]{3,9}\s+\d{2,4}|[A-Za-z]{3,9}\s+\d{1,2},?\s+\d{2,4})$',
  caseSensitive: false,
);

final RegExp _weightOrPriceRegex = RegExp(
  r'^(?:NET\s*WT\.?\s*|WT\.?\s*|VOL\.?\s*|PRICE\s*)?(?:[\$₱€£]|PHP|USD)?\s*\d+(?:[.,]\d+)?\s*(?:G|KG|MG|ML|L|OZ|LB|PCS?|PC)?$',
  caseSensitive: false,
);

final RegExp _urlOrEmailRegex = RegExp(
  r'(?:https?:\/\/|www\.|\.com\b|\.ph\b|\.net\b|\.org\b|@)',
  caseSensitive: false,
);

final RegExp _longDigitsRegex = RegExp(r'\d{5,}');

final RegExp _twoLettersRegex = RegExp(r'[A-Za-z].*[A-Za-z]');

const List<String> _marketingSlogans = [
  '100% natural',
  'new!',
  'new look',
  'family size',
  'value pack',
  'buy 1 take 1',
  'fda reg',
  'bfad',
  'serving suggestion',
  'keep dry',
  'refrigerate after opening',
];

const List<String> _boilerplatePrefixes = [
  'nutrition facts',
  'nutrition information',
  'ingredients',
  'serving size',
  'servings per',
  'calories',
  'total fat',
  'saturated fat',
  'cholesterol',
  'sodium',
  'total carbohydrate',
  'dietary fiber',
  'protein',
  'keep refrigerated',
  'keep frozen',
  'store in',
  'storage',
  'product of',
  'manufactured by',
  'distributed by',
  'packed by',
  'imported by',
  'allergen',
  'contains:',
  'shake well',
  'open here',
  'tear here',
  'best before',
  'use by',
  'expiry',
  'manufactured',
];

/// Extracts a clean top-ranked candidate food/product name from packaging OCR.
String? parseFoodName(
  String rawText, {
  List<OcrTextLineMeta> lines = const [],
}) {
  final candidates = parseFoodNameCandidates(rawText, lines: lines);
  return candidates.isEmpty ? null : candidates.first;
}

/// Extracts up to 5 ranked candidate product names from packaging OCR [rawText],
/// using optional ML Kit line heights and offline category keyword scoring.
List<String> parseFoodNameCandidates(
  String rawText, {
  List<OcrTextLineMeta> lines = const [],
}) {
  if (rawText.trim().isEmpty) return const [];

  final heightByLine = <String, double>{};
  var maxHeight = 0.0;
  for (final meta in lines) {
    final clean = meta.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty) continue;
    final prev = heightByLine[clean] ?? 0.0;
    if (meta.height > prev) heightByLine[clean] = meta.height;
    if (meta.height > maxHeight) maxHeight = meta.height;
  }

  final scored = <({String text, double score, int order})>[];
  final seenLower = <String>{};
  var order = 0;

  for (final rawLine in rawText.split(RegExp(r'\r?\n'))) {
    var line = rawLine.trim().replaceAll(RegExp(r'\s+'), ' ');
    line = line
        .replaceAll(RegExp(r'^[,.;:\-_|/*•·]+|[,.;:\-_|/*•·]+$'), '')
        .trim();
    if (line.length < 2 || line.length > 100) continue;
    if (!_twoLettersRegex.hasMatch(line)) continue;
    if (_urlOrEmailRegex.hasMatch(line)) continue;
    if (_longDigitsRegex.hasMatch(line)) continue;
    if (_dateLikeLineRegex.hasMatch(line)) continue;
    if (_standaloneDateRegex.hasMatch(line)) continue;
    if (_weightOrPriceRegex.hasMatch(line)) continue;

    final lower = line.toLowerCase();
    if (_boilerplatePrefixes.any((prefix) => lower.startsWith(prefix))) {
      continue;
    }
    if (_marketingSlogans.any((slogan) => lower == slogan)) {
      continue;
    }

    final normalized = _normalizeCasing(line);
    final clipped = normalized.length > 100
        ? normalized.substring(0, 100)
        : normalized;
    if (!seenLower.add(clipped.toLowerCase())) continue;

    var score = 10.0;
    if (maxHeight > 0 && heightByLine.containsKey(line)) {
      score += (heightByLine[line]! / maxHeight) * 20.0;
    }
    if (suggestFoodCategories(clipped).isNotEmpty) {
      score += 12.0;
    }
    // Prefer concise product titles (2-5 words) over long sentences.
    final wordCount = clipped.split(' ').length;
    if (wordCount >= 1 && wordCount <= 5) {
      score += 4.0;
    }
    scored.add((text: clipped, score: score, order: order++));
  }

  scored.sort((a, b) {
    final cmp = b.score.compareTo(a.score);
    return cmp != 0 ? cmp : a.order.compareTo(b.order);
  });
  return [for (final item in scored.take(5)) item.text];
}

String _normalizeCasing(String text) {
  final letters = text.replaceAll(RegExp(r'[^A-Za-z]'), '');
  if (letters.isEmpty || letters != letters.toUpperCase()) {
    return text;
  }
  final words = text.split(' ');
  return [
    for (final word in words)
      word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase(),
  ].join(' ');
}
