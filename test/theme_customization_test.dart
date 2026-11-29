import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshkeep/appearance_screen.dart';
import 'package:freshkeep/data/inventory_database.dart';
import 'package:freshkeep/domain/app_theme_preset.dart';
import 'package:freshkeep/domain/app_theme_settings.dart';
import 'package:freshkeep/domain/backup/backup_models.dart';
import 'package:freshkeep/domain/backup/parse_backup.dart';
import 'package:freshkeep/domain/backup/serialize_backup.dart';
import 'package:freshkeep/domain/parse_theme_seed_color.dart';
import 'package:freshkeep/domain/reminder.dart';
import 'package:freshkeep/main.dart';
import 'package:freshkeep/reminders/notification_service.dart';
import 'package:freshkeep/reminders/reminder_controller.dart';
import 'package:freshkeep/theme/build_freshkeep_theme.dart';
import 'package:freshkeep/theme/theme_controller.dart';

class _ThemeTestNotifications implements NotificationService {
  final List<Color> accentColors = [];

  @override
  bool get supported => true;

  @override
  void setAccentColor(Color color) {
    accentColors.add(color);
  }

  @override
  Future<String> replace(
    List<PlannedReminder> plan, {
    required bool enabled,
    bool requestPermission = false,
  }) async =>
      'Synced';

  @override
  Future<void> sendTest() async {}

  @override
  Future<void> openSettings() async {}
}

void main() {
  group('Theme domain parsing & presets', () {
    test('parseThemeSeedColor handles valid hex and invalid fallbacks', () {
      expect(parseThemeSeedColor('#1F5E8C'), const Color(0xFF1F5E8C));
      expect(parseThemeSeedColor('a63a64'), const Color(0xFFA63A64));
      expect(parseThemeSeedColor('not-a-color'), defaultThemeSeedColor);
      expect(parseThemeSeedColor(null), defaultThemeSeedColor);
    });

    test('formatSeedColorHex formats opaque uppercase RRGGBB', () {
      expect(formatSeedColorHex(const Color(0xFF1F5E8C)), '#1F5E8C');
      expect(formatSeedColorHex(defaultThemeSeedColor), '#28664B');
    });

    test('customSeedFromHsl produces high-contrast lightness seed color', () {
      final blue = customSeedFromHsl(hue: 210, saturation: 0.75);
      final hsl = HSLColor.fromColor(blue);
      expect(hsl.lightness, closeTo(0.36, 0.02));
      expect(hsl.saturation, closeTo(0.75, 0.02));
    });

    test('parseThemeMode & findThemePreset resolve and fall back cleanly', () {
      expect(parseThemeMode('dark'), ThemeMode.dark);
      expect(parseThemeMode('system'), ThemeMode.system);
      expect(parseThemeMode('light'), ThemeMode.light);
      expect(parseThemeMode('unexpected'), ThemeMode.light);

      expect(findThemePreset('ocean_blue')?.label, 'Ocean Blue');
      expect(findThemePreset('missing'), isNull);
    });

    test('buildFreshKeepTheme preserves saturation differences via fidelity scheme', () {
      const mutedSeed = Color(0xFF5A6D75);
      const vividSeed = Color(0xFF00A8E8);
      final mutedTheme = buildFreshKeepTheme(
        seedColor: mutedSeed,
        brightness: Brightness.light,
      );
      final vividTheme = buildFreshKeepTheme(
        seedColor: vividSeed,
        brightness: Brightness.light,
      );
      final mutedSat = HSVColor.fromColor(mutedTheme.colorScheme.primary).saturation;
      final vividSat = HSVColor.fromColor(vividTheme.colorScheme.primary).saturation;
      expect(vividSat, greaterThan(mutedSat));
    });
  });

  group('SQLite persistence & JSON backup round-trip', () {
    late InventoryDatabase db;

    setUp(() {
      db = InventoryDatabase(NativeDatabase.memory());
    });

    tearDown(() => db.close());

    test('defaults to Botanical Green Light and persists presets, custom hex, and modes', () async {
      final initial = await db.loadThemeSettings();
      expect(initial.colorValue, defaultThemePresetId);
      expect(initial.themeMode, ThemeMode.light);
      expect(initial.seedColor, defaultThemeSeedColor);

      await db.saveThemeSettings(
        const AppThemeSettings(
          colorValue: 'sakura_rose',
          themeMode: ThemeMode.dark,
        ),
      );
      final loadedPreset = await db.loadThemeSettings();
      expect(loadedPreset.colorValue, 'sakura_rose');
      expect(loadedPreset.themeMode, ThemeMode.dark);
      expect(loadedPreset.seedColor, const Color(0xFFA63A64));

      await db.saveThemeSettings(
        const AppThemeSettings(
          colorValue: '#3B6E8C',
          themeMode: ThemeMode.system,
        ),
      );
      final loadedCustom = await db.loadThemeSettings();
      expect(loadedCustom.colorValue, '#3B6E8C');
      expect(loadedCustom.isCustomColor, isTrue);
      expect(loadedCustom.themeMode, ThemeMode.system);
      expect(loadedCustom.seedColor, const Color(0xFF3B6E8C));
    });

    test('backup export/replace restores theme preferences and notifies ThemeController', () async {
      await db.saveThemeSettings(
        const AppThemeSettings(
          colorValue: 'lavender_plum',
          themeMode: ThemeMode.dark,
        ),
      );
      final jsonText = serializeBackup(await db.exportBackup());
      final parsed = parseBackup(jsonText);

      final restoredDb = InventoryDatabase(NativeDatabase.memory());
      addTearDown(restoredDb.close);

      final controller = ThemeController(restoredDb);
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.settings.colorValue, defaultThemePresetId);

      await restoredDb.importBackup(parsed, mode: BackupImportMode.replace);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(controller.settings.colorValue, 'lavender_plum');
      expect(controller.settings.themeMode, ThemeMode.dark);
    });

    test('ReminderController forwards saved theme seed color to NotificationService', () async {
      await db.saveThemeSettings(
        const AppThemeSettings(
          colorValue: 'ocean_blue',
          themeMode: ThemeMode.light,
        ),
      );
      final fakeNotifications = _ThemeTestNotifications();
      final reminders = ReminderController(db, fakeNotifications);
      addTearDown(reminders.dispose);

      await reminders.refresh();
      expect(fakeNotifications.accentColors, isNotEmpty);
      expect(fakeNotifications.accentColors.last, const Color(0xFF1F5E8C));
    });
  });

  group('Appearance & theme UI', () {
    late InventoryDatabase db;

    setUp(() {
      db = InventoryDatabase(NativeDatabase.memory());
    });

    tearDown(() => db.close());

    testWidgets('opens from Dashboard palette button and More menu, applies preset/custom/dark/reset', (
      tester,
    ) async {
      await tester.pumpWidget(FreshKeepApp(database: db));
      await tester.pumpAndSettle();

      // Open Appearance via Dashboard quick palette button.
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Appearance & theme'));
      await tester.pumpAndSettle();

      expect(find.byType(AppearanceScreen), findsOneWidget);
      expect(find.text('Live preview'), findsOneWidget);

      // Select Ocean Blue preset and Dark mode.
      await tester.tap(find.text('Ocean Blue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(app.darkTheme?.colorScheme.primary, isNot(defaultThemeSeedColor));

      final persistedAfterPreset = await db.loadThemeSettings();
      expect(persistedAfterPreset.colorValue, 'ocean_blue');
      expect(persistedAfterPreset.themeMode, ThemeMode.dark);

      // Open 2D visual color picker dialog, apply a custom #RRGGBB color, and verify persistence.
      final customizeButton = find.byKey(const Key('open-custom-color-picker'));
      await tester.ensureVisible(customizeButton);
      await tester.tap(customizeButton);
      await tester.pumpAndSettle();

      expect(find.byType(ColorPicker), findsOneWidget);
      final hexField = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(hexField, 'FF5722');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      final persistedCustom = await db.loadThemeSettings();
      expect(persistedCustom.isCustomColor, isTrue);
      expect(persistedCustom.colorValue, '#FF5722');

      // Reset to FreshKeep Green.
      final resetButton = find.text('Reset to FreshKeep Green');
      await tester.ensureVisible(resetButton);
      await tester.tap(resetButton);
      await tester.pumpAndSettle();

      final resetPersisted = await db.loadThemeSettings();
      expect(resetPersisted.colorValue, defaultThemePresetId);
      expect(resetPersisted.themeMode, ThemeMode.light);

      // Navigate back and verify entry point under More -> Appearance & theme.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.text('Appearance & theme'), findsOneWidget);

      await tester.tap(find.text('Appearance & theme'));
      await tester.pumpAndSettle();
      expect(find.byType(AppearanceScreen), findsOneWidget);
    });
  });
}
