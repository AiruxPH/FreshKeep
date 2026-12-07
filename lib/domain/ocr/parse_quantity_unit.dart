class OcrQuantityGuess {
  const OcrQuantityGuess({required this.quantity, required this.unit});

  final double quantity;
  final String unit;
}

final RegExp _servingIgnoreRegex = RegExp(
  r'\b(?:serving|servings|calories|sodium|protein|sugar|fat|carb|fiber)\b',
  caseSensitive: false,
);

final RegExp _quantityUnitRegex = RegExp(
  r'\b(?:NET\s*WT\.?\s*|WT\.?\s*|NET\s*VOL\.?\s*)?(\d+(?:[.,]\d{1,2})?)\s*(KG|G|GM|GMS|GRAMS|ML|L|LITERS?|PCS?|PIECES?|PACKS?)\b',
  caseSensitive: false,
);

/// Extracts a net weight, volume, or piece count from packaging OCR [rawText],
/// skipping nutrition-panel per-serving lines.
OcrQuantityGuess? parseQuantityFromOcr(String rawText) {
  if (rawText.trim().isEmpty) return null;
  for (final rawLine in rawText.split(RegExp(r'\r?\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty || _servingIgnoreRegex.hasMatch(line)) continue;
    final match = _quantityUnitRegex.firstMatch(line);
    if (match == null) continue;
    final rawNum = match.group(1)!.replaceAll(',', '.');
    final parsed = double.tryParse(rawNum);
    if (parsed == null || parsed <= 0) continue;
    final rawUnit = match.group(2)!.toUpperCase();
    if (rawUnit == 'KG') {
      return OcrQuantityGuess(
        quantity: ((parsed * 1000) * 100).round() / 100,
        unit: 'g',
      );
    }
    if (rawUnit == 'L' || rawUnit.startsWith('LITER')) {
      return OcrQuantityGuess(
        quantity: ((parsed * 1000) * 100).round() / 100,
        unit: 'mL',
      );
    }
    if (rawUnit == 'ML') {
      return OcrQuantityGuess(quantity: parsed, unit: 'mL');
    }
    if (rawUnit == 'G' ||
        rawUnit == 'GM' ||
        rawUnit == 'GMS' ||
        rawUnit == 'GRAMS') {
      return OcrQuantityGuess(quantity: parsed, unit: 'g');
    }
    final whole = parsed.roundToDouble();
    if ((parsed - whole).abs() < 0.001 && whole >= 1) {
      return OcrQuantityGuess(quantity: whole, unit: 'pieces');
    }
  }
  return null;
}
