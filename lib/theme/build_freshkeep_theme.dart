import 'package:flutter/material.dart';

/// Builds FreshKeep's Material 3 [ThemeData] for [seedColor] and [brightness],
/// using warm off-white surfaces in Light mode and soft tinted Material 3
/// surfaces in Dark mode.
ThemeData buildFreshKeepTheme({
  required Color seedColor,
  required Brightness brightness,
}) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  );
  final scaffoldBackground = isDark
      ? scheme.surface
      : Color.alphaBlend(
          scheme.primary.withValues(alpha: 0.03),
          const Color(0xFFF9FAF7),
        );
  final cardColor = isDark ? scheme.surfaceContainerLow : Colors.white;
  final cardBorder = scheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.65);
  final navBackground = isDark ? scheme.surfaceContainer : Colors.white;
  final inputFill = isDark
      ? scheme.surfaceContainerHighest.withValues(alpha: 0.5)
      : Colors.white;

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffoldBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: scaffoldBackground,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cardBorder),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: navBackground,
      indicatorColor: scheme.primaryContainer,
      height: 76,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: navBackground,
      indicatorColor: scheme.primaryContainer,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: isDark ? scheme.primaryContainer : scheme.primary,
      foregroundColor: isDark ? scheme.onPrimaryContainer : scheme.onPrimary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      filled: true,
      fillColor: inputFill,
    ),
    useMaterial3: true,
  );
}
