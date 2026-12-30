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
    'date': dateKey,
    'coffeeCups': coffeeCups,
    'exerciseMinutes': exerciseMinutes,
    'napMinutes': napMinutes,
    'mobileMinutes': mobileMinutes,
  };

  factory HabitEntry.fromDatabaseRow(Map<String, Object?> row) {
    return HabitEntry.fromJson({
      'date': row['date'],
      'coffeeCups': row['coffee_cups'],
      'exerciseMinutes': row['exercise_minutes'],
      'napMinutes': row['nap_minutes'],
      'mobileMinutes': row['mobile_minutes'],
    });
  }

  Map<String, Object?> toDatabaseRow() => {
    'date': dateKey,
    'coffee_cups': coffeeCups,
    'exercise_minutes': exerciseMinutes,
    'nap_minutes': napMinutes,
    'mobile_minutes': mobileMinutes,
  };

  String get dateKey =>
      DateTime(date.year, date.month, date.day).toIso8601String().substring(
        0,
        10,
      );
}
