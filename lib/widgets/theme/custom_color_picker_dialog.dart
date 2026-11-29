import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../domain/parse_theme_seed_color.dart';

/// Opens a modal 2D Saturation × Brightness + Hue color picker dialog with an
/// editable `#RRGGBB` hex field, returning the chosen opaque color or `null`
/// if cancelled.
Future<Color?> showCustomColorPickerDialog(
  BuildContext context, {
  required Color initialColor,
}) {
  var draft = initialColor.withValues(alpha: 1.0);
  return showDialog<Color>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: draft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(child: Text('Choose custom color')),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColorPicker(
                  pickerColor: draft,
                  onColorChanged: (color) => setState(() {
                    draft = color.withValues(alpha: 1.0);
                  }),
                  paletteType: PaletteType.hsvWithHue,
                  enableAlpha: false,
                  hexInputBar: true,
                  portraitOnly: true,
                  labelTypes: const [],
                  pickerAreaHeightPercent: 0.72,
                  pickerAreaBorderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selected: ${formatSeedColorHex(draft)} · Saturation affects overall vibrancy while keeping text readable.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(draft),
            child: const Text('Apply'),
          ),
        ],
      ),
    ),
  );
}
