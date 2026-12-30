import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ReminderTime {
  const ReminderTime({required this.hour, required this.minute});

  final int hour;
  final int minute;

  factory ReminderTime.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved reminder time is invalid.');
    }

    final hour = value['hour'];
    final minute = value['minute'];
    if (hour is! int || hour < 0 || hour > 23) {
      throw const FormatException('Saved reminder hour is invalid.');
    }
    if (minute is! int || minute < 0 || minute > 59) {
      throw const FormatException('Saved reminder minute is invalid.');
    }
    return ReminderTime(hour: hour, minute: minute);
  }

  Map<String, int> toJson() => {'hour': hour, 'minute': minute};
}

class SleepReminderSettings {
  const SleepReminderSettings({
    this.bedtimeEnabled = false,
    this.wakeUpEnabled = false,
    this.dailyTipEnabled = false,
    this.bedtime = const ReminderTime(hour: 21, minute: 30),
    this.wakeUp = const ReminderTime(hour: 6, minute: 30),
    this.dailyTip = const ReminderTime(hour: 9, minute: 0),
  });

  final bool bedtimeEnabled;
  final bool wakeUpEnabled;
  final bool dailyTipEnabled;
  final ReminderTime bedtime;
  final ReminderTime wakeUp;
  final ReminderTime dailyTip;

  factory SleepReminderSettings.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved notification settings are invalid.');
    }

    final bedtimeEnabled = value['bedtimeEnabled'];
    final wakeUpEnabled = value['wakeUpEnabled'];
    final dailyTipEnabled = value['dailyTipEnabled'];
    if (bedtimeEnabled is! bool ||
        wakeUpEnabled is! bool ||
        dailyTipEnabled is! bool) {
      throw const FormatException('Saved notification switches are invalid.');
    }

    return SleepReminderSettings(
      bedtimeEnabled: bedtimeEnabled,
      wakeUpEnabled: wakeUpEnabled,
      dailyTipEnabled: dailyTipEnabled,
      bedtime: ReminderTime.fromJson(value['bedtime']),
      wakeUp: ReminderTime.fromJson(value['wakeUp']),
      dailyTip: ReminderTime.fromJson(value['dailyTip']),
    );
  }

  SleepReminderSettings copyWith({
    bool? bedtimeEnabled,
    bool? wakeUpEnabled,
    bool? dailyTipEnabled,
    ReminderTime? bedtime,
    ReminderTime? wakeUp,
    ReminderTime? dailyTip,
  }) {
    return SleepReminderSettings(
      bedtimeEnabled: bedtimeEnabled ?? this.bedtimeEnabled,
      wakeUpEnabled: wakeUpEnabled ?? this.wakeUpEnabled,
      dailyTipEnabled: dailyTipEnabled ?? this.dailyTipEnabled,
      bedtime: bedtime ?? this.bedtime,
      wakeUp: wakeUp ?? this.wakeUp,
      dailyTip: dailyTip ?? this.dailyTip,
    );
  }

  Map<String, Object> toJson() => {
    'bedtimeEnabled': bedtimeEnabled,
    'wakeUpEnabled': wakeUpEnabled,
    'dailyTipEnabled': dailyTipEnabled,
    'bedtime': bedtime.toJson(),
    'wakeUp': wakeUp.toJson(),
    'dailyTip': dailyTip.toJson(),
  };
}

class ReminderSettingsStorage {
  static const _settingsKey = 'sleep_pilot.reminder_settings.v1';

  Future<SleepReminderSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString(_settingsKey);
    if (json == null) return const SleepReminderSettings();

    return SleepReminderSettings.fromJson(jsonDecode(json));
  }

  Future<void> save(SleepReminderSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _settingsKey,
      jsonEncode(settings.toJson()),
    );
    if (!saved) {
      throw StateError('Notification settings could not be saved.');
    }
  }
}
