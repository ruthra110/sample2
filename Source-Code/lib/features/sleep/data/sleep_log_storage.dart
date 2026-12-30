import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SleepLog {
  static const disturbanceLabels = {
    'night_waking': 'Night waking',
    'noise': 'Noise',
    'pain': 'Pain',
    'other': 'Other',
  };

  const SleepLog({
    required this.bedtime,
    required this.wakeUp,
    this.disturbanceCount = 0,
    this.disturbanceTypes = const [],
    this.disturbanceNotes = '',
  });

  final DateTime bedtime;
  final DateTime wakeUp;
  final int disturbanceCount;
  final List<String> disturbanceTypes;
  final String disturbanceNotes;

  Duration get duration => wakeUp.difference(bedtime);

  factory SleepLog.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved sleep log must be a JSON object.');
    }

    final bedtimeValue = value['bedtime'];
    final wakeUpValue = value['wakeUp'];
    final disturbanceValue = value['disturbanceCount'] ?? 0;
    final typesValue = value['disturbanceTypes'] ?? const <Object>[];
    final notesValue = value['disturbanceNotes'] ?? '';
    if (bedtimeValue is! String || wakeUpValue is! String) {
      throw const FormatException('Saved sleep log times are invalid.');
    }
    if (disturbanceValue is! int || disturbanceValue < 0) {
      throw const FormatException('Saved sleep disturbance count is invalid.');
    }
    if (typesValue is! List ||
        typesValue.any(
          (type) => type is! String || !disturbanceLabels.containsKey(type),
        )) {
      throw const FormatException('Saved sleep disturbance types are invalid.');
    }
    if (notesValue is! String) {
      throw const FormatException('Saved sleep disturbance notes are invalid.');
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
      disturbanceTypes: List<String>.unmodifiable(typesValue.cast<String>()),
      disturbanceNotes: notesValue,
    );
  }

  Map<String, Object> toJson() => {
    'bedtime': bedtime.toIso8601String(),
    'wakeUp': wakeUp.toIso8601String(),
    'disturbanceCount': disturbanceCount,
    'disturbanceTypes': disturbanceTypes,
    'disturbanceNotes': disturbanceNotes,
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
    logs.removeWhere((existing) => _sameDate(existing.wakeUp, log.wakeUp));
    logs.add(log);
    await _saveLogs(logs);
  }

  Future<void> update(SleepLog original, SleepLog updated) async {
    final logs = await load();
    logs.removeWhere(
      (existing) =>
          _sameDate(existing.wakeUp, original.wakeUp) ||
          _sameDate(existing.wakeUp, updated.wakeUp),
    );
    logs.add(updated);
    await _saveLogs(logs);
  }

  Future<void> delete(SleepLog log) async {
    final logs = await load();
    logs.removeWhere((existing) => _sameDate(existing.wakeUp, log.wakeUp));
    await _saveLogs(logs);
  }

  bool _sameDate(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  Future<void> _saveLogs(List<SleepLog> logs) async {
    logs.sort((left, right) => right.wakeUp.compareTo(left.wakeUp));

    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _logsKey,
      jsonEncode(logs.map((entry) => entry.toJson()).toList()),
    );
    if (!saved) {
      throw StateError('Sleep records could not be updated on this device.');
    }
  }
}
