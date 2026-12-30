import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_settings_storage.dart';

abstract interface class SleepReminderScheduler {
  bool get isSupported;

  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> applySettings(SleepReminderSettings settings);
}

class SleepNotificationService implements SleepReminderScheduler {
  SleepNotificationService._();

  static final instance = SleepNotificationService._();

  static const bedtimeNotificationId = 1101;
  static const wakeUpNotificationId = 1102;
  static const dailyTipNotificationId = 1103;

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  @override
  Future<void> initialize() async {
    if (!isSupported) {
      throw UnsupportedError('Scheduled reminders are supported on Android.');
    }
    if (_isInitialized) return;

    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    try {
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } on tz.LocationNotFoundException catch (error) {
      throw StateError('The device time zone could not be loaded: $error');
    }

    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('sleep_pilot_splash_logo'),
      ),
    );
    if (initialized != true) {
      throw StateError('Local notifications could not be initialized.');
    }
    _isInitialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) {
      throw StateError('Android notification support is unavailable.');
    }
    return await androidPlugin.requestNotificationsPermission() ?? true;
  }

  @override
  Future<void> applySettings(SleepReminderSettings settings) async {
    if (!_isInitialized) {
      throw StateError('Initialize notifications before scheduling reminders.');
    }

    await _scheduleDaily(
      id: bedtimeNotificationId,
      enabled: settings.bedtimeEnabled,
      time: settings.bedtime,
      title: 'Bedtime reminder',
      body: 'It is time to start your gentle wind-down routine.',
    );
    await _scheduleDaily(
      id: wakeUpNotificationId,
      enabled: settings.wakeUpEnabled,
      time: settings.wakeUp,
      title: 'Good morning',
      body: 'Your wake-up reminder is here. Have a gentle start to the day.',
    );
    await _scheduleDaily(
      id: dailyTipNotificationId,
      enabled: settings.dailyTipEnabled,
      time: settings.dailyTip,
      title: 'Your daily sleep tip',
      body: 'Open Sleep Pilot for a simple idea to support restful sleep.',
    );
  }

  Future<void> _scheduleDaily({
    required int id,
    required bool enabled,
    required ReminderTime time,
    required String title,
    required String body,
  }) async {
    if (!enabled) {
      await _plugin.cancel(id: id);
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!scheduledDate.isAfter(now)) {
      scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        time.hour,
        time.minute,
      );
    }

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'sleep_pilot_daily_reminders',
          'Sleep Pilot reminders',
          channelDescription: 'Daily bedtime, wake-up, and sleep tip reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
