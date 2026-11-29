import 'package:flutter/material.dart';

import '../../domain/parse_theme_seed_color.dart';
import 'custom_color_picker_dialog.dart';

/// Displays the active custom color details (Hex, Saturation, Brightness) and
/// opens the interactive 2D color picker dialog on tap.
class CustomColorPickerCard extends StatelessWidget {
  const CustomColorPickerCard({
    super.key,
    required this.seedColor,
    required this.isCustomActive,
    required this.onColorSelected,
  });

  final Color seedColor;
  final bool isCustomActive;
  final ValueChanged<String> onColorSelected;

  Future<void> _openPicker(BuildContext context) async {
    final picked = await showCustomColorPickerDialog(
      context,
      initialColor: seedColor,
    );
    if (picked != null) {
      onColorSelected(formatSeedColorHex(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hsv = HSVColor.fromColor(seedColor);
    final saturationPct = (hsv.saturation * 100).round();
    final brightnessPct = (hsv.value * 100).round();
    final activeHex = formatSeedColorHex(seedColor);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: seedColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Custom color',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        isCustomActive
                            ? '$activeHex · Saturation $saturationPct% · Brightness $brightnessPct%'
                            : 'Pick any hue, saturation, and brightness ($activeHex)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              key: const Key('open-custom-color-picker'),
              onPressed: () => _openPicker(context),
              icon: const Icon(Icons.colorize_outlined),
              label: const Text('Customize color'),
            ),
          ],
        ),
      ),
    );
  }
}
