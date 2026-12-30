import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/habits/data/habit_entry.dart';
import '../../features/profile/data/user_profile.dart';
import '../../features/sleep/data/sleep_log.dart';
import 'legacy_storage_keys.dart';

class LegacyPreferencesMigrator {
  static Future<void> migrate(DatabaseExecutor database) async {
    final preferences = await SharedPreferences.getInstance();
    final profileJson = preferences.getString(LegacyStorageKeys.profile);
    final sleepLogsJson = preferences.getString(LegacyStorageKeys.sleepLogs);
    final habitEntriesJson = preferences.getString(
      LegacyStorageKeys.habitEntries,
    );

    final profile = profileJson == null
        ? null
        : UserProfile.fromJson(jsonDecode(profileJson));
    final sleepLogs = sleepLogsJson == null
        ? const <SleepLog>[]
        : _decodeList(sleepLogsJson, SleepLog.fromJson);
    final habitEntries = habitEntriesJson == null
        ? const <HabitEntry>[]
        : _decodeList(habitEntriesJson, HabitEntry.fromJson);

    if (profile != null) {
      await database.insert(
        'user_profile',
        profile.toDatabaseRow(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final log in sleepLogs) {
      await database.insert(
        'sleep_logs',
        log.toDatabaseRow(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final entry in habitEntries) {
      await database.insert(
        'habit_entries',
        entry.toDatabaseRow(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  static Future<void> removeLegacyKeys() async {
    final preferences = await SharedPreferences.getInstance();
    for (final key in LegacyStorageKeys.all) {
      if (preferences.containsKey(key)) await preferences.remove(key);
    }
  }

  static List<T> _decodeList<T>(String json, T Function(Object?) decode) {
    final value = jsonDecode(json);
    if (value is! List) {
      throw const FormatException('Saved records must be a JSON list.');
    }
    return value.map(decode).toList();
  }
}
