import 'package:sqflite/sqflite.dart';

import '../../../core/data/app_database.dart';
import 'sleep_log.dart';

export 'sleep_log.dart';

class SleepLogStorage {
  SleepLogStorage({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<SleepLog>> load() async {
    print('sleep load begin');
    final db = await _database.database;
    print('sleep load database ready');
    final rows = await db.query('sleep_logs', orderBy: 'wake_up DESC');
    return rows.map(SleepLog.fromDatabaseRow).toList();
  }

  Future<void> save(SleepLog log) async {
    final db = await _database.database;
    await db.insert(
      'sleep_logs',
      log.toDatabaseRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print('sleep load query complete');
  }

  Future<void> update(SleepLog original, SleepLog updated) async {
    final db = await _database.database;
    await db.transaction((transaction) async {
      await transaction.delete(
        'sleep_logs',
        where: 'wake_up_date IN (?, ?)',
        whereArgs: [
          SleepLog.dateKey(original.wakeUp),
          SleepLog.dateKey(updated.wakeUp),
        ],
      );
      await transaction.insert('sleep_logs', updated.toDatabaseRow());
    });
  }

  Future<void> delete(SleepLog log) async {
    final db = await _database.database;
    await db.delete(
      'sleep_logs',
      where: 'wake_up_date = ?',
      whereArgs: [SleepLog.dateKey(log.wakeUp)],
    );
  }
}
