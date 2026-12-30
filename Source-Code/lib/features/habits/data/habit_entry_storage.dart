import 'package:sqflite/sqflite.dart';

import '../../../core/data/app_database.dart';
import 'habit_entry.dart';

export 'habit_entry.dart';

class HabitEntryStorage {
  HabitEntryStorage({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<HabitEntry>> load() async {
    final db = await _database.database;
    print('habit query start');
    final rows = await db.query('habit_entries', orderBy: 'date DESC');
    print('habit query complete');
    return rows.map(HabitEntry.fromDatabaseRow).toList();
  }

  Future<void> save(HabitEntry entry) async {
    final db = await _database.database;
    print('habit insert start');
    await db.insert(
      'habit_entries',
      entry.toDatabaseRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print('habit insert complete');
  }
}
