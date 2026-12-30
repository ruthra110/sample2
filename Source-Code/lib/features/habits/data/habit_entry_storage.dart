import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HabitEntry {
  const HabitEntry({
    required this.date,
    required this.coffeeCups,
    required this.exerciseMinutes,
    required this.napMinutes,
    required this.mobileMinutes,
  });

  final DateTime date;
  final int coffeeCups;
  final int exerciseMinutes;
  final int napMinutes;
  final int mobileMinutes;

  factory HabitEntry.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved habit entry must be a JSON object.');
    }

    final dateValue = value['date'];
    if (dateValue is! String) {
      throw const FormatException('Saved habit date is invalid.');
    }
    final date = DateTime.tryParse(dateValue);
    if (date == null) {
      throw const FormatException('Saved habit date is invalid.');
    }

    int readMinutes(String key, {int max = 1440}) {
      final minutes = value[key];
      if (minutes is! int || minutes < 0 || minutes > max) {
        throw FormatException('Saved habit value "$key" is invalid.');
      }
      return minutes;
    }

    return HabitEntry(
      date: DateTime(date.year, date.month, date.day),
      coffeeCups: readMinutes('coffeeCups', max: 30),
      exerciseMinutes: readMinutes('exerciseMinutes'),
      napMinutes: readMinutes('napMinutes'),
      mobileMinutes: readMinutes('mobileMinutes'),
    );
  }

  Map<String, Object> toJson() => {
    'date': DateTime(date.year, date.month, date.day).toIso8601String(),
    'coffeeCups': coffeeCups,
    'exerciseMinutes': exerciseMinutes,
    'napMinutes': napMinutes,
    'mobileMinutes': mobileMinutes,
  };
}

class HabitEntryStorage {
  static const _entriesKey = 'sleep_pilot.habit_entries.v1';

  Future<List<HabitEntry>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString(_entriesKey);
    if (json == null) return [];

    final decoded = jsonDecode(json);
    if (decoded is! List) {
      throw const FormatException('Saved habit entries must be a JSON list.');
    }

    final entries = decoded.map(HabitEntry.fromJson).toList();
    entries.sort((left, right) => right.date.compareTo(left.date));
    return entries;
  }

  Future<void> save(HabitEntry entry) async {
    final entries = await load();
    entries.removeWhere(
      (existing) =>
          existing.date.year == entry.date.year &&
          existing.date.month == entry.date.month &&
          existing.date.day == entry.date.day,
    );
    entries.add(entry);
    entries.sort((left, right) => right.date.compareTo(left.date));

    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _entriesKey,
      jsonEncode(entries.map((item) => item.toJson()).toList()),
    );
    if (!saved) {
      throw StateError('Habit details could not be saved on this device.');
    }
  }
}
