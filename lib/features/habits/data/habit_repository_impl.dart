import 'package:uuid/uuid.dart';

import '../../../shared/database/database_helper.dart';
import '../domain/habit.dart';
import '../domain/habit_repository.dart';

class HabitRepositoryImpl implements HabitRepository {
  final DatabaseHelper _dbHelper;
  static const _uuid = Uuid();

  HabitRepositoryImpl(this._dbHelper);

  @override
  Future<List<Habit>> getHabits() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'habits',
      where: 'archived = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );
    return rows.map(_habitFromRow).toList();
  }

  @override
  Future<Habit> createHabit(
    String name, {
    HabitType type = HabitType.binary,
    int? targetValue,
    String? unit,
  }) async {
    final db = await _dbHelper.database;
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      type: type,
      targetValue: type == HabitType.numeric ? targetValue : null,
      unit: type == HabitType.numeric ? unit : null,
      createdAt: DateTime.now(),
    );
    await db.insert('habits', {
      'id': habit.id,
      'name': habit.name,
      'type': habit.type.name,
      'target_value': habit.targetValue,
      'unit': habit.unit,
      'created_at': habit.createdAt.toIso8601String(),
      'archived': 0,
    });
    return habit;
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    final db = await _dbHelper.database;
    await db.delete('habit_logs', where: 'habit_id = ?', whereArgs: [habitId]);
    await db.delete('habits', where: 'id = ?', whereArgs: [habitId]);
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final db = await _dbHelper.database;
    await db.update(
      'habits',
      {
        'name': habit.name,
        'target_value': habit.targetValue,
        'unit': habit.unit,
      },
      where: 'id = ?',
      whereArgs: [habit.id],
    );

    if (habit.type == HabitType.numeric) {
      // The completion norm may have changed, so re-derive `completed` for
      // every existing log instead of leaving stale values from the old target.
      await db.rawUpdate(
        'UPDATE habit_logs SET completed = CASE WHEN value >= ? THEN 1 ELSE 0 END WHERE habit_id = ?',
        [habit.targetValue ?? 1, habit.id],
      );
    }
  }

  @override
  Future<Map<String, HabitLog>> getLogsForDate(String dateKey) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'habit_logs',
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
    return {
      for (final row in rows) row['habit_id'] as String: _logFromRow(row),
    };
  }

  @override
  Future<Map<String, HabitLog>> getLogsForHabit(String habitId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'habit_logs',
      where: 'habit_id = ?',
      whereArgs: [habitId],
    );
    return {
      for (final row in rows) row['date_key'] as String: _logFromRow(row),
    };
  }

  @override
  Future<void> setHabitCompleted(String habitId, String dateKey, bool completed) async {
    final db = await _dbHelper.database;
    final existing = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND date_key = ?',
      whereArgs: [habitId, dateKey],
    );

    if (existing.isEmpty) {
      await db.insert('habit_logs', {
        'id': _uuid.v4(),
        'habit_id': habitId,
        'date_key': dateKey,
        'completed': completed ? 1 : 0,
        'value': 0,
      });
    } else {
      await db.update(
        'habit_logs',
        {'completed': completed ? 1 : 0},
        where: 'habit_id = ? AND date_key = ?',
        whereArgs: [habitId, dateKey],
      );
    }
  }

  @override
  Future<void> setHabitValue(String habitId, String dateKey, int value, int targetValue) async {
    final db = await _dbHelper.database;
    final completed = value >= targetValue;
    final existing = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND date_key = ?',
      whereArgs: [habitId, dateKey],
    );

    if (existing.isEmpty) {
      await db.insert('habit_logs', {
        'id': _uuid.v4(),
        'habit_id': habitId,
        'date_key': dateKey,
        'completed': completed ? 1 : 0,
        'value': value,
      });
    } else {
      await db.update(
        'habit_logs',
        {'completed': completed ? 1 : 0, 'value': value},
        where: 'habit_id = ? AND date_key = ?',
        whereArgs: [habitId, dateKey],
      );
    }
  }

  @override
  Future<String?> getEarliestLogDate() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('SELECT MIN(date_key) AS m FROM habit_logs');
    return rows.first['m'] as String?;
  }

  Habit _habitFromRow(Map<String, Object?> row) {
    return Habit(
      id: row['id'] as String,
      name: row['name'] as String,
      type: (row['type'] as String?) == 'numeric' ? HabitType.numeric : HabitType.binary,
      targetValue: row['target_value'] as int?,
      unit: row['unit'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      archived: (row['archived'] as int) == 1,
    );
  }

  HabitLog _logFromRow(Map<String, Object?> row) {
    return HabitLog(
      id: row['id'] as String,
      habitId: row['habit_id'] as String,
      dateKey: row['date_key'] as String,
      completed: (row['completed'] as int) == 1,
      value: (row['value'] as int?) ?? 0,
    );
  }
}
