import '../models/entry.dart';
import 'database_helper.dart';

class EntryRepository {
  final DatabaseHelper _dbHelper;

  EntryRepository(this._dbHelper);

  Future<List<Entry>> getEntriesForDateRange(
      DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final startStr = start.toIso8601String().split('T').first;
    final endStr = end.toIso8601String().split('T').first;

    final result = await db.query(
      'entries',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startStr, endStr],
    );
    return result.map((json) => Entry.fromMap(json)).toList();
  }

  Future<List<Entry>> getEntriesForHabit(String habitId) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'entries',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'date DESC',
    );
    return result.map((json) => Entry.fromMap(json)).toList();
  }

  Future<void> saveEntry(Entry entry) async {
    final db = await _dbHelper.database;

    // Check if entry exists for this habit and date
    final dateStr = entry.date.toIso8601String().split('T').first;
    final existing = await db.query(
      'entries',
      where: 'habit_id = ? AND date = ?',
      whereArgs: [entry.habitId, dateStr],
    );

    if (existing.isNotEmpty) {
      // Update
      // We reuse the ID from the existing entry if we want to be strict, but here we replace.
      // The constraints in DB are not unique on (habit_id, date), but usually valid.
      // Actually, let's use the ID passed in entry or update based on habit_id+date.
      // To avoid issues, let's update by ID if it exists, OR update by habit_id+date.
      // Ideally the UI passes the correct ID.
      await db.update(
        'entries',
        entry.toMap(),
        where: 'habit_id = ? AND date = ?',
        whereArgs: [entry.habitId, dateStr],
      );
    } else {
      await db.insert('entries', entry.toMap());
    }
  }

  Future<void> deleteEntry(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
