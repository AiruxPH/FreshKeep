import 'package:flutter/material.dart';

import 'domain/app_theme_preset.dart';
import 'theme/theme_controller.dart';
import 'widgets/theme/custom_color_picker_card.dart';
import 'widgets/theme/theme_preview_card.dart';

/// Allows users to personalize FreshKeep's accent color (from curated palettes
/// or custom sliders) and switch between Light, Dark, and System modes.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key, required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance & theme')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final settings = controller.settings;
          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
          final scheme = Theme.of(context).colorScheme;
          final isDefault =
              settings.colorValue == defaultThemePresetId &&
              settings.themeMode == ThemeMode.light;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ThemePreviewCard(
                      colorLabel: settings.colorLabel,
                      isDarkMode: isDarkMode,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Display mode',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Soft dark surfaces subtly reflect your chosen color.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<ThemeMode>(
                                segments: const [
                                  ButtonSegment(
                                    value: ThemeMode.light,
                                    icon: Icon(Icons.light_mode_outlined),
                                    label: Text('Light'),
                                  ),
                                  ButtonSegment(
                                    value: ThemeMode.dark,
                                    icon: Icon(Icons.dark_mode_outlined),
                                    label: Text('Dark'),
                                  ),
                                  ButtonSegment(
                                    value: ThemeMode.system,
                                    icon: Icon(Icons.brightness_auto_outlined),
                                    label: Text('System'),
                                  ),
                                ],
                                selected: {settings.themeMode},
                                onSelectionChanged: (selection) =>
                                    controller.updateThemeMode(selection.first),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Color presets',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pick a curated palette. Expiry & waste badges stay color-coded for safety.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final columns = constraints.maxWidth >= 560
                                    ? 4
                                    : 2;
                                final itemWidth =
                                    (constraints.maxWidth - (columns - 1) * 10) /
                                    columns;
                                return Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    for (final preset in appThemePresets)
                                      _PresetTile(
                                        width: itemWidth,
                                        preset: preset,
                                        selected:
                                            settings.colorValue == preset.id,
                                        selectedBorderColor: scheme.primary,
                                        onTap: () =>
                                            controller.updateColor(preset.id),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomColorPickerCard(
                      seedColor: settings.seedColor,
                      isCustomActive: settings.isCustomColor,
                      onColorSelected: controller.updateColor,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: isDefault ? null : controller.resetToDefault,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Reset to FreshKeep Green'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.width,
    required this.preset,
    required this.selected,
    required this.selectedBorderColor,
    required this.onTap,
  });

  final double width;
  final AppThemePreset preset;
  final bool selected;
  final Color selectedBorderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.45)
                : scheme.surfaceContainerHighest.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? selectedBorderColor : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: preset.seedColor,
                  shape: BoxShape.circle,
                ),
                child: selected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  preset.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
