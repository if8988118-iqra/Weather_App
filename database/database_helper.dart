
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('weather_history.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE weather_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        city TEXT NOT NULL,
        temperature REAL NOT NULL,
        description TEXT NOT NULL,
        humidity INTEGER NOT NULL,
        wind REAL NOT NULL,
        searched_at TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertWeather(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert(
      'weather_history',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final db = await database;

    return await db.query(
      'weather_history',
      orderBy: 'id DESC',
    );
  }

  Future<int> deleteHistory(int id) async {
    final db = await database;

    return await db.delete(
      'weather_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearHistory() async {
    final db = await database;

    await db.delete('weather_history');
  }
}
