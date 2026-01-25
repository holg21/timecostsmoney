import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import '../models/daily_log.dart';

class DailyLogRepository {
  final DatabaseHelper _dbHelper;

  DailyLogRepository(this._dbHelper);

  Future<void> saveLog(DailyLog log) async {
    final db = await _dbHelper.database;
    await db.insert(
      'daily_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<DailyLog> getLog(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T').first;

    final maps = await db.query(
      'daily_logs',
      where: 'date = ?',
      whereArgs: [dateStr],
    );

    if (maps.isNotEmpty) {
      return DailyLog.fromMap(maps.first);
    } else {
      return DailyLog(date: date);
    }
  }

  Future<List<DailyLog>> getRecentLogs(int limit) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'daily_logs',
      orderBy: 'date DESC',
      limit: limit,
    );
    return maps.map((m) => DailyLog.fromMap(m)).toList();
  }
}
