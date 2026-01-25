import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('habit_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      return await openDatabase(
        filePath, // Just use the filename for web
        version: 3,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE habits ADD COLUMN frequency TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE habits ADD COLUMN emoji TEXT');
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const textNullable = 'TEXT';
    const boolType = 'INTEGER NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    const realType = 'REAL';

    // Habits Table
    await db.execute('''
CREATE TABLE habits (
  id $idType,
  name $textType,
  description $textNullable,
  targetValue $realType,
  unit $textNullable,
  created_at $integerType,
  is_archived $boolType,
  frequency $textNullable,
  emoji $textNullable
)
''');

    // Entries Table
    await db.execute('''
CREATE TABLE entries (
  id $idType,
  habit_id $textType,
  date $textType,
  status $integerType,
  score $realType,
  note $textNullable,
  updated_at $integerType,
  FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
)
''');

    // Daily Logs Table
    await db.execute('''
CREATE TABLE daily_logs (
  date $idType,
  mood $integerType,
  motivation $integerType,
  note $textNullable
)
''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
