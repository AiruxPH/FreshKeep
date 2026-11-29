import 'package:flutter/material.dart';

import '../../domain/parse_theme_seed_color.dart';

/// Interactive Hue & Saturation sliders allowing users to pick any custom color
/// while keeping lightness balanced for WCAG-readable Material 3 palettes.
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

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(seedColor);
    final hue = hsl.hue.clamp(0.0, 359.0);
    final saturation = hsl.saturation.clamp(0.20, 0.90);
    final activeHex = formatSeedColorHex(seedColor);

    void update(double nextHue, double nextSaturation) {
      final derived = customSeedFromHsl(
        hue: nextHue,
        saturation: nextSaturation,
      );
      onColorSelected(formatSeedColorHex(derived));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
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
                            ? 'Using custom tint ($activeHex)'
                            : 'Slide hue & saturation to create your own palette',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Hue · ${hue.round()}°',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Container(
              height: 8,
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [
                    for (var h = 0.0; h <= 360.0; h += 60.0)
                      customSeedFromHsl(hue: h % 360, saturation: saturation),
                  ],
                ),
              ),
            ),
            Slider(
              key: const Key('custom-color-hue-slider'),
              min: 0,
              max: 359,
              value: hue,
              label: '${hue.round()}°',
              onChanged: (value) => update(value, saturation),
            ),
            Text(
              'Vibrancy · ${(saturation * 100).round()}%',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Slider(
              key: const Key('custom-color-saturation-slider'),
              min: 0.20,
              max: 0.90,
              value: saturation,
              label: '${(saturation * 100).round()}%',
              onChanged: (value) => update(hue, value),
            ),
          ],
        ),
      ),
    );
  }
}
