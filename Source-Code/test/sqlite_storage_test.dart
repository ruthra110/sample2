import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sleep_pilot/core/data/app_database.dart';
import 'package:sleep_pilot/features/habits/data/habit_entry_storage.dart';
import 'package:sleep_pilot/features/profile/data/profile_storage.dart';
import 'package:sleep_pilot/features/sleep/data/sleep_log_storage.dart';

void main() {
  sqfliteFfiInit();

  test(
    'Legacy user, sleep, and habit data migrates and persists in SQLite',
    () async {
      SharedPreferences.setMockInitialValues({});
      final databasePath = path.join(
        Directory.systemTemp.path,
        'sleep_pilot_migration_${DateTime.now().microsecondsSinceEpoch}.db',
      );
      final wakeUp = DateTime(2026, 12, 30, 6);
      final sleepLog = SleepLog(
        bedtime: wakeUp.subtract(const Duration(hours: 7)),
        wakeUp: wakeUp,
        disturbanceCount: 1,
        disturbanceTypes: const ['noise'],
        disturbanceNotes: 'Street noise',
      );
      final habitEntry = HabitEntry(
        date: DateTime(2026, 12, 30),
        coffeeCups: 1,
        exerciseMinutes: 20,
        napMinutes: 0,
        mobileMinutes: 90,
      );
      final profile = UserProfile(
        name: 'Ruth Example',
        age: '72',
        email: 'ruth@example.com',
        phoneNumber: '+15552345678',
      );
      SharedPreferences.setMockInitialValues({
        'sleep_pilot.profile.v1': jsonEncode(profile.toJson()),
        'sleep_pilot.sleep_logs.v1': jsonEncode([sleepLog.toJson()]),
        'sleep_pilot.habit_entries.v1': jsonEncode([habitEntry.toJson()]),
      });

      try {
        await AppDatabase.useFactoryForTesting(
          factory: databaseFactoryFfi,
          path: databasePath,
        );
        expect((await ProfileStorage().load()).name, profile.name);
        expect(
          (await SleepLogStorage().load()).single.toJson(),
          sleepLog.toJson(),
        );
        expect(
          (await HabitEntryStorage().load()).single.toJson(),
          habitEntry.toJson(),
        );

        final preferences = await SharedPreferences.getInstance();
        expect(preferences.containsKey('sleep_pilot.profile.v1'), isFalse);
        expect(preferences.containsKey('sleep_pilot.sleep_logs.v1'), isFalse);
        expect(
          preferences.containsKey('sleep_pilot.habit_entries.v1'),
          isFalse,
        );

        await AppDatabase.instance.close();
        await AppDatabase.useFactoryForTesting(
          factory: databaseFactoryFfi,
          path: databasePath,
        );
        expect((await ProfileStorage().load()).name, profile.name);
        expect(
          (await SleepLogStorage().load()).single.toJson(),
          sleepLog.toJson(),
        );
        expect(
          (await HabitEntryStorage().load()).single.toJson(),
          habitEntry.toJson(),
        );
      } finally {
        await AppDatabase.instance.close();
        await databaseFactoryFfi.deleteDatabase(databasePath);
      }
    },
  );
}
