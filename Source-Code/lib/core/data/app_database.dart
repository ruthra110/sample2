import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'legacy_preferences_migrator.dart';

class AppDatabase {
  AppDatabase._({this.factory, this.databasePath});

  static AppDatabase _instance = AppDatabase._();

  static AppDatabase get instance => _instance;

  final DatabaseFactory? factory;
  final String? databasePath;
  Future<Database>? _database;

  Future<Database> get database {
    final existing = _database;
    if (existing != null) return existing;

    final opening = _open();
    _database = opening.catchError((Object error, StackTrace stackTrace) {
      _database = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
    return _database!;
  }

  Future<Database> _open() async {
    final resolvedPath =
        databasePath ?? path.join(await getDatabasesPath(), 'sleep_pilot.db');
    final database = await (factory ?? databaseFactory).openDatabase(
      resolvedPath,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (database, version) async {
          await _createSchema(database);
        },
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await database.execute('''
              CREATE TABLE storage_metadata (
                key TEXT PRIMARY KEY NOT NULL,
                value TEXT NOT NULL
              )
            ''');
          }
        },
      ),
    );

    try {
      await database.transaction((transaction) async {
        final migration = await transaction.query(
          'storage_metadata',
          columns: ['key'],
          where: 'key = ?',
          whereArgs: ['legacy_preferences_migrated'],
          limit: 1,
        );
        if (migration.isNotEmpty) return;

        await LegacyPreferencesMigrator.migrate(transaction);
        await transaction.insert('storage_metadata', {
          'key': 'legacy_preferences_migrated',
          'value': 'true',
        });
      });
      await LegacyPreferencesMigrator.removeLegacyKeys();
      return database;
    } catch (_) {
      await database.close();
      rethrow;
    }
  }

  Future<void> _createSchema(Database database) async {
    await database.execute('''
      CREATE TABLE user_profile (
        profile_id INTEGER PRIMARY KEY CHECK (profile_id = 1),
        name TEXT NOT NULL,
        age TEXT NOT NULL,
        email TEXT NOT NULL,
        phone_number TEXT NOT NULL,
        photo_base64 TEXT
      )
    ''');
    await database.execute('''
      CREATE TABLE sleep_logs (
        wake_up_date TEXT PRIMARY KEY NOT NULL,
        bedtime TEXT NOT NULL,
        wake_up TEXT NOT NULL,
        disturbance_count INTEGER NOT NULL CHECK (disturbance_count >= 0),
        disturbance_types TEXT NOT NULL,
        disturbance_notes TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE habit_entries (
        date TEXT PRIMARY KEY NOT NULL,
        coffee_cups INTEGER NOT NULL CHECK (coffee_cups >= 0),
        exercise_minutes INTEGER NOT NULL CHECK (exercise_minutes >= 0),
        nap_minutes INTEGER NOT NULL CHECK (nap_minutes >= 0),
        mobile_minutes INTEGER NOT NULL CHECK (mobile_minutes >= 0)
      )
    ''');
    await database.execute('''
      CREATE TABLE storage_metadata (
        key TEXT PRIMARY KEY NOT NULL,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final database = _database;
    _database = null;
    if (database != null) await (await database).close();
  }

  static Future<void> useFactoryForTesting({
    required DatabaseFactory factory,
    required String path,
  }) async {
    await _instance.close();
    _instance = AppDatabase._(factory: factory, databasePath: path);
  }
}
