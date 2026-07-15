// Standalone dev script: seeds the app's real SQLite database with random
// historical data so the analytics screen has something meaningful to show.
// Run with: dart run tool/seed_random_data.dart
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();
final _random = Random();

const _binaryHabitNames = ['Читать', 'Медитация', 'Зарядка'];
const _numericHabits = [
  {'name': 'Пить воду', 'target': 8, 'unit': 'стаканов'},
  {'name': 'Гулять', 'target': 30, 'unit': 'минут'},
];
const _moodNotes = [
  null,
  null,
  'Хорошо выспался',
  'Много работы',
  'Прогулка на свежем воздухе',
  'Устал',
  'Встреча с друзьями',
  'Продуктивный день',
];
const _todoTitles = [
  'Позвонить врачу',
  'Убраться дома',
  'Сходить в магазин',
  'Дописать отчёт',
  'Ответить на письма',
  'Записаться на тренировку',
  'Полить цветы',
  'Прочитать главу книги',
];

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Future<void> main() async {
  sqfliteFfiInit();
  final home = Platform.environment['HOME']!;
  final dbPath = p.join(
    home,
    'Library',
    'Containers',
    'com.selfdev.dailyTracker',
    'Data',
    'Documents',
    'self_dev_diary.db',
  );

  final db = await databaseFactoryFfi.openDatabase(dbPath);
  final today = DateTime.now();
  final todayKey = dateKey(DateTime(today.year, today.month, today.day));

  print('Seeding $dbPath');

  // Habits: keep whatever already exists, add a few more with distinct
  // completion tendencies so the analytics chart looks realistic.
  final existingHabits = await db.query('habits');
  final existingNames = existingHabits.map((h) => h['name']).toSet();
  final binaryHabitIds = <String, double>{}; // habitId -> completion probability
  final numericHabitIds = <String, int>{}; // habitId -> target value

  for (final row in existingHabits) {
    if ((row['type'] as String?) == 'numeric') {
      numericHabitIds[row['id'] as String] = (row['target_value'] as int?) ?? 1;
    } else {
      binaryHabitIds[row['id'] as String] = 0.7;
    }
  }

  for (final name in _binaryHabitNames) {
    if (existingNames.contains(name)) continue;
    final id = _uuid.v4();
    await db.insert('habits', {
      'id': id,
      'name': name,
      'type': 'binary',
      'created_at': today.subtract(const Duration(days: 45)).toIso8601String(),
      'archived': 0,
    });
    binaryHabitIds[id] = 0.4 + _random.nextDouble() * 0.5; // 40%-90% completion rate
  }

  for (final habit in _numericHabits) {
    final name = habit['name'] as String;
    if (existingNames.contains(name)) continue;
    final target = habit['target'] as int;
    final id = _uuid.v4();
    await db.insert('habits', {
      'id': id,
      'name': name,
      'type': 'numeric',
      'target_value': target,
      'unit': habit['unit'],
      'created_at': today.subtract(const Duration(days: 45)).toIso8601String(),
      'archived': 0,
    });
    numericHabitIds[id] = target;
  }

  // Backfill 45 days of habit logs (skip days that already have a log).
  for (var i = 44; i >= 0; i--) {
    final day = today.subtract(Duration(days: i));
    final key = dateKey(day);

    for (final entry in binaryHabitIds.entries) {
      final existing = await db.query(
        'habit_logs',
        where: 'habit_id = ? AND date_key = ?',
        whereArgs: [entry.key, key],
      );
      if (existing.isNotEmpty) continue;
      final completed = _random.nextDouble() < entry.value;
      await db.insert('habit_logs', {
        'id': _uuid.v4(),
        'habit_id': entry.key,
        'date_key': key,
        'completed': completed ? 1 : 0,
        'value': 0,
      });
    }

    for (final entry in numericHabitIds.entries) {
      final existing = await db.query(
        'habit_logs',
        where: 'habit_id = ? AND date_key = ?',
        whereArgs: [entry.key, key],
      );
      if (existing.isNotEmpty) continue;
      final target = entry.value;
      // Random progress: sometimes short of the goal, sometimes over it.
      final value = (target * (0.3 + _random.nextDouble() * 1.0)).round();
      await db.insert('habit_logs', {
        'id': _uuid.v4(),
        'habit_id': entry.key,
        'date_key': key,
        'completed': value >= target ? 1 : 0,
        'value': value,
      });
    }
  }

  // Backfill mood entries for most days (skip today to preserve the real entry).
  for (var i = 44; i >= 1; i--) {
    final day = today.subtract(Duration(days: i));
    final key = dateKey(day);
    if (_random.nextDouble() < 0.15) continue; // occasional gap, like real usage

    final existing = await db.query(
      'mood_entries',
      where: 'date_key = ?',
      whereArgs: [key],
    );
    if (existing.isNotEmpty) continue;

    final score = 1 + _random.nextInt(10);
    final note = _moodNotes[_random.nextInt(_moodNotes.length)];
    await db.insert('mood_entries', {
      'id': _uuid.v4(),
      'date_key': key,
      'score': score,
      'note': note,
      'created_at': day.toIso8601String(),
    });
  }

  // A handful of to-dos scattered across the last couple of weeks, mostly done.
  for (var i = 13; i >= 0; i--) {
    final day = today.subtract(Duration(days: i));
    final key = dateKey(day);
    if (key == todayKey) continue; // preserve whatever the user entered today

    final existing = await db.query('todos', where: 'date_key = ?', whereArgs: [key]);
    if (existing.isNotEmpty) continue;

    final itemCount = 1 + _random.nextInt(4);
    for (var n = 0; n < itemCount; n++) {
      final completed = _random.nextDouble() < 0.75;
      await db.insert('todos', {
        'id': _uuid.v4(),
        'date_key': key,
        'title': _todoTitles[_random.nextInt(_todoTitles.length)],
        'completed': completed ? 1 : 0,
        'created_at': day.toIso8601String(),
      });
    }
  }

  Future<int> count(String table) async {
    final rows = await db.rawQuery('SELECT COUNT(*) AS c FROM $table');
    return rows.first['c'] as int;
  }

  final habitCount = await count('habits');
  final logCount = await count('habit_logs');
  final moodCount = await count('mood_entries');
  final todoCount = await count('todos');

  print('Done. habits=$habitCount habit_logs=$logCount mood_entries=$moodCount todos=$todoCount');

  await db.close();
}
