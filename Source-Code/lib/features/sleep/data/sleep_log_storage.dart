import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SleepLog {
  const SleepLog({
    required this.bedtime,
    required this.wakeUp,
    this.disturbanceCount = 0,
  });

  final DateTime bedtime;
  final DateTime wakeUp;
  final int disturbanceCount;

  Duration get duration => wakeUp.difference(bedtime);

  factory SleepLog.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved sleep log must be a JSON object.');
    }

    final bedtimeValue = value['bedtime'];
    final wakeUpValue = value['wakeUp'];
    final disturbanceValue = value['disturbanceCount'] ?? 0;
    if (bedtimeValue is! String || wakeUpValue is! String) {
      throw const FormatException('Saved sleep log times are invalid.');
    }
    if (disturbanceValue is! int || disturbanceValue < 0) {
      throw const FormatException('Saved sleep disturbance count is invalid.');
    }

    final bedtime = DateTime.tryParse(bedtimeValue);
    final wakeUp = DateTime.tryParse(wakeUpValue);
    if (bedtime == null || wakeUp == null || !wakeUp.isAfter(bedtime)) {
      throw const FormatException('Saved sleep log times are invalid.');
    }

    return SleepLog(
      bedtime: bedtime,
      wakeUp: wakeUp,
      disturbanceCount: disturbanceValue,
    );
  }

  Map<String, Object> toJson() => {
    'bedtime': bedtime.toIso8601String(),
    'wakeUp': wakeUp.toIso8601String(),
    'disturbanceCount': disturbanceCount,
  };
}

class SleepLogStorage {
  static const _logsKey = 'sleep_pilot.sleep_logs.v1';

  Future<List<SleepLog>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString(_logsKey);
    if (json == null) return [];

    final decoded = jsonDecode(json);
    if (decoded is! List) {
      throw const FormatException('Saved sleep logs must be a JSON list.');
    }

    final logs = decoded.map(SleepLog.fromJson).toList();
    logs.sort((left, right) => right.wakeUp.compareTo(left.wakeUp));
    return logs;
  }

  Future<void> save(SleepLog log) async {
    final logs = await load();
    logs.removeWhere(
      (existing) =>
          existing.wakeUp.year == log.wakeUp.year &&
          existing.wakeUp.month == log.wakeUp.month &&
          existing.wakeUp.day == log.wakeUp.day,
    );
    logs.add(log);
    logs.sort((left, right) => right.wakeUp.compareTo(left.wakeUp));

    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _logsKey,
      jsonEncode(logs.map((entry) => entry.toJson()).toList()),
    );
    if (!saved) {
      throw StateError('The sleep log could not be saved on this device.');
    }
  }
}
