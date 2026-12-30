import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/habits/data/habit_entry.dart';
import '../../features/profile/data/user_profile.dart';
import '../../features/sleep/data/sleep_log.dart';
import 'legacy_storage_keys.dart';

class LegacyPreferencesMigrator {
  static const _migrationKey = 'legacy_shared_preferences_v1';

  static Future<void> migrate(Database database) async {
    print('legacy migration begin');
    final completed = await database.query(
      'app_metadata',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_migrationKey],
      limit: 1,
    );
    if (completed.isNotEmpty) return;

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

    await database.transaction((transaction) async {
      print('legacy transaction begin');
      if (profile != null) {
        await transaction.insert('user_profile', profile.toDatabaseRow());
      }
      for (final log in sleepLogs) {
        await transaction.insert('sleep_logs', log.toDatabaseRow());
      }
      for (final entry in habitEntries) {
        await transaction.insert('habit_entries', entry.toDatabaseRow());
      }
      await transaction.insert('app_metadata', {
        'key': _migrationKey,
        'value': 'complete',
      });
      print('legacy transaction complete');
    });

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
