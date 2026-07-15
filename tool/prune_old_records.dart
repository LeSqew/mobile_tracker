// Standalone dev script: deletes habit logs, mood entries, and todos older
// than the last 7 days (habit definitions themselves are kept).
// Run with: dart run tool/prune_old_records.dart
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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
  final cutoff = dateKey(today.subtract(const Duration(days: 6))); // keep last 7 days incl. today

  print('Pruning records older than $cutoff in $dbPath');

  for (final table in ['habit_logs', 'mood_entries', 'todos']) {
    final deleted = await db.delete(table, where: 'date_key < ?', whereArgs: [cutoff]);
    print('  $table: deleted $deleted rows');
  }

  await db.close();
  print('Done.');
}
