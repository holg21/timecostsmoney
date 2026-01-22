import 'package:sqflite/sqflite.dart';
import '../models/habit.dart';
import 'database_helper.dart';

class HabitRepository {
  final DatabaseHelper _dbHelper;

  HabitRepository(this._dbHelper);

  Future<List<Habit>> getHabits() async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'habits',
      where: 'is_archived = 0',
      orderBy: 'created_at ASC',
    );
    return result.map((json) => Habit.fromMap(json)).toList();
  }

  Future<void> insertHabit(Habit habit) async {
    final db = await _dbHelper.database;
    await db.insert(
      'habits',
      habit.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateHabit(Habit habit) async {
    final db = await _dbHelper.database;
    await db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<void> deleteHabit(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
