import 'dart:convert';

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

  factory SleepLog.fromDatabaseRow(Map<String, Object?> row) {
    return SleepLog.fromJson({
      'bedtime': row['bedtime'],
      'wakeUp': row['wake_up'],
      'disturbanceCount': row['disturbance_count'],
      'disturbanceTypes': jsonDecode(row['disturbance_types']! as String),
      'disturbanceNotes': row['disturbance_notes'],
    });
  }

  Map<String, Object?> toDatabaseRow() => {
    'wake_up_date': dateKey(wakeUp),
    'bedtime': bedtime.toIso8601String(),
    'wake_up': wakeUp.toIso8601String(),
    'disturbance_count': disturbanceCount,
    'disturbance_types': jsonEncode(disturbanceTypes),
    'disturbance_notes': disturbanceNotes,
  };

  static String dateKey(DateTime date) {
    final localDate = DateTime(date.year, date.month, date.day);
    return localDate.toIso8601String().substring(0, 10);
  }
}
