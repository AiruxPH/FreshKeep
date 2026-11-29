import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/format_reminder_notification.dart';
import '../domain/reminder.dart';
import 'resolve_local_timezone.dart';

abstract class NotificationService {
  bool get supported;
  void setAccentColor(Color color);
  Future<String> replace(
    List<PlannedReminder> plan, {
    required bool enabled,
    bool requestPermission = false,
  });
  Future<void> sendTest();
  Future<void> openSettings();
}

class PreviewNotifications implements NotificationService {
  @override
  bool get supported => false;
  @override
  void setAccentColor(Color color) {}
  @override
  Future<String> replace(
    List<PlannedReminder> plan, {
    required bool enabled,
    bool requestPermission = false,
  }) async =>
      'Preview only on web. No device notifications are scheduled in this browser.';
  @override
  Future<void> sendTest() async =>
      throw UnsupportedError('Android notification test only.');
  @override
  Future<void> openSettings() async {}
}

NotificationService createNotificationService() =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android
    ? AndroidNotifications()
    : PreviewNotifications();

class AndroidNotifications implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Color _accentColor = const Color(0xFF28664B);
  @override
  bool get supported => true;
  @override
  void setAccentColor(Color color) {
    _accentColor = color;
  }

  static const _maxScheduledAlarms = 64;
  NotificationDetails get _testDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      'freshkeep_dates',
      'Food expiry reminders',
      channelDescription: 'Reminders for upcoming food expiry dates.',
      icon: 'ic_stat_freshkeep',
      color: _accentColor,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  NotificationDetails _detailsFor(String title, String body) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          'freshkeep_dates',
          'Food expiry reminders',
          channelDescription: 'Reminders for upcoming food expiry dates.',
          icon: 'ic_stat_freshkeep',
          color: _accentColor,
          importance: Importance.high,
          priority: Priority.high,
          groupKey: 'freshkeep_expiry_alerts',
          styleInformation: BigTextStyleInformation(body, contentTitle: title),
        ),
      );

  Future<void> _initialize() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_freshkeep'),
      ),
    );
    tzdata.initializeTimeZones();
    _initialized = true;
  }

  @override
  Future<String> replace(
    List<PlannedReminder> plan, {
    required bool enabled,
    bool requestPermission = false,
  }) async {
    await _initialize();
    // FreshKeep currently owns all notifications created by this plugin instance.
    await _plugin.cancelAll();
    if (!enabled) return 'Reminders are off. Pending alerts have been cleared.';
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!;
    var notificationsEnabled = await android.areNotificationsEnabled() == true;
    if (!notificationsEnabled && requestPermission) {
      await android.requestNotificationsPermission();
      notificationsEnabled = await android.areNotificationsEnabled() == true;
    }
    if (!notificationsEnabled) {
      return 'Settings saved, but Android notifications are blocked. Allow notifications in Android settings, then resync.';
    }
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(resolveLocalTimezone(zone.identifier));
    try {
      for (final reminder in plan.take(_maxScheduledAlarms)) {
        final at = tz.TZDateTime.from(reminder.at, tz.local);
        if (!at.isAfter(tz.TZDateTime.now(tz.local))) continue;
        final title = formatReminderTitle(reminder);
        final body = formatReminderBody(reminder);
        await _plugin.zonedSchedule(
          id: reminder.id,
          title: title,
          body: body,
          scheduledDate: at,
          notificationDetails: _detailsFor(title, body),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: '${reminder.batchId}',
        );
      }
    } catch (_) {
      await _plugin.cancelAll();
      rethrow;
    }
    return 'Android reminders synchronized. Delivery may be delayed by battery settings.';
  }

  @override
  Future<void> sendTest() async {
    await _initialize();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!;
    var enabled = await android.areNotificationsEnabled() == true;
    if (!enabled) {
      await android.requestNotificationsPermission();
      enabled = await android.areNotificationsEnabled() == true;
    }
    if (!enabled) {
      throw StateError('Notifications are disabled in Android settings.');
    }
    await _plugin.show(
      id: 2147483640,
      title: 'FreshKeep test reminder',
      body:
          'Expiry notifications are enabled. You will be alerted based on your chosen lead window and frequency.',
      notificationDetails: _testDetails,
    );
  }

  @override
  Future<void> openSettings() async {
    await _initialize();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.openAppNotificationSettings();
  }
}
