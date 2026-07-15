// Standalone dev script: backfills the last 7 days (excluding today) with
// distinct mood entries so editing/deleting old records can be tested.
// Run with: dart run tool/seed_mood_week.dart
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();
final _random = Random();

const _notes = [
  'Отличное настроение с утра',
  'Немного устал, но день прошёл хорошо',
  'Стресс на работе',
  'Спокойный вечер дома',
  'Съездил в гости к друзьям',
  'Дождливый и хмурый день',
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

  print('Seeding last 7 days of mood entries in $dbPath');

  for (var i = 1; i <= 6; i++) {
    final day = today.subtract(Duration(days: i));
    final key = dateKey(day);
    if (key == todayKey) continue; // never touch today's real entry

    final score = 2 + _random.nextInt(9); // 2-10
    final note = _notes[i % _notes.length];

    final existing = await db.query('mood_entries', where: 'date_key = ?', whereArgs: [key]);
    if (existing.isEmpty) {
      await db.insert('mood_entries', {
        'id': _uuid.v4(),
        'date_key': key,
        'score': score,
        'note': note,
        'created_at': day.toIso8601String(),
      });
    } else {
      await db.update(
        'mood_entries',
        {'score': score, 'note': note},
        where: 'date_key = ?',
        whereArgs: [key],
      );
    }
    print('  $key -> score $score ($note)');
  }

  await db.close();
  print('Done.');
}
