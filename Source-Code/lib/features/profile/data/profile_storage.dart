import 'package:sqflite/sqflite.dart';

import '../../../core/data/app_database.dart';
import 'user_profile.dart';

export 'user_profile.dart';

class ProfileStorage {
  ProfileStorage({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<UserProfile> load() async {
    final db = await _database.database;
    final rows = await db.query(
      'user_profile',
      where: 'profile_id = ?',
      whereArgs: [1],
    );
    if (rows.isEmpty) return const UserProfile.empty();

    return UserProfile.fromDatabaseRow(rows.single);
  }

  Future<void> save(UserProfile profile) async {
    final db = await _database.database;
    await db.insert(
      'user_profile',
      profile.toDatabaseRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
