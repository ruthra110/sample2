import 'package:sqflite/sqflite.dart';

import '../../../core/data/app_database.dart';
import 'habit_entry.dart';

export 'habit_entry.dart';

class HabitEntryStorage {
  HabitEntryStorage({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<HabitEntry>> load() async {
    print('habit load begin');
    final db = await _database.database;
    print('habit load database ready');
    final rows = await db.query('habit_entries', orderBy: 'date DESC');
    print('habit load query complete');
    return rows.map(HabitEntry.fromDatabaseRow).toList();
  }

  Future<void> save(HabitEntry entry) async {
    final db = await _database.database;
    await db.insert(
      'habit_entries',
      entry.toDatabaseRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
