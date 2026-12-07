import 'data/inventory_database.dart';
import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'intro/freshkeep_entry_gate.dart';
import 'reminders/notification_service.dart';
import 'reminders/reminder_controller.dart';
import 'reminders/reminder_lifecycle.dart';
import 'theme/build_freshkeep_theme.dart';
import 'theme/theme_controller.dart';
import 'widgets/dismiss_keyboard_on_tap.dart';
import 'widgets/local_day_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = InventoryDatabase();
  runApp(
    FreshKeepApp(
      database: database,
      reminders: ReminderController(database, createNotificationService()),
      showSplash: true,
      showOnboardingIfNeeded: true,
    ),
  );
}

class FreshKeepApp extends StatefulWidget {
  const FreshKeepApp({
    super.key,
    required this.database,
    this.reminders,
    this.themeController,
    this.showSplash = false,
    this.showOnboardingIfNeeded = false,
    this.splashDuration = const Duration(milliseconds: 1100),
  });
  final InventoryDatabase database;
  final ReminderController? reminders;
  final ThemeController? themeController;
  final bool showSplash;
  final bool showOnboardingIfNeeded;
  final Duration splashDuration;

  @override
  State<FreshKeepApp> createState() => _FreshKeepAppState();
}

class _FreshKeepAppState extends State<FreshKeepApp> {
  late final ThemeController _theme;
  late final bool _ownsThemeController;

  @override
  void initState() {
    super.initState();
    _ownsThemeController = widget.themeController == null;
    _theme =
        widget.themeController ??
        ThemeController(
          widget.database,
          onColorChanged: widget.reminders?.updateAccentColor,
        );
    _theme.load();
  }

  @override
  void dispose() {
    if (_ownsThemeController) _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LocalDayScope(
    child: ReminderLifecycle(
      controller: widget.reminders,
      child: ListenableBuilder(
        listenable: _theme,
        builder: (context, _) {
          final seedColor = _theme.settings.seedColor;
          return MaterialApp(
            title: 'FreshKeep',
            debugShowCheckedModeBanner: false,
            builder: (context, child) => DismissKeyboardOnTap(
              child: child ?? const SizedBox.shrink(),
            ),
            theme: buildFreshKeepTheme(
              seedColor: seedColor,
              brightness: Brightness.light,
            ),
            darkTheme: buildFreshKeepTheme(
              seedColor: seedColor,
              brightness: Brightness.dark,
            ),
            themeMode: _theme.settings.themeMode,
            home: FreshKeepEntryGate(
              database: widget.database,
              showSplash: widget.showSplash,
              showOnboardingIfNeeded: widget.showOnboardingIfNeeded,
              splashDuration: widget.splashDuration,
              child: AppShell(
                database: widget.database,
                reminders: widget.reminders,
                themeController: _theme,
              ),
            ),
          );
        },
      ),
    ),
  );
}
