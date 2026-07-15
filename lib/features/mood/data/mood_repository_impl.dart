import 'package:uuid/uuid.dart';

import '../../../shared/database/database_helper.dart';
import '../domain/mood_entry.dart';
import '../domain/mood_repository.dart';

class MoodRepositoryImpl implements MoodRepository {
  final DatabaseHelper _dbHelper;
  static const _uuid = Uuid();

  MoodRepositoryImpl(this._dbHelper);

  @override
  Future<List<MoodEntry>> getEntries() async {
    final db = await _dbHelper.database;
    final rows = await db.query('mood_entries', orderBy: 'date_key DESC');
    return rows.map(_fromRow).toList();
  }

  @override
  Future<MoodEntry?> getEntryForDate(String dateKey) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'mood_entries',
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  @override
  Future<MoodEntry> upsertEntry({
    required String dateKey,
    required int score,
    String? note,
  }) async {
    final db = await _dbHelper.database;
    final existing = await getEntryForDate(dateKey);

    if (existing == null) {
      final entry = MoodEntry(
        id: _uuid.v4(),
        dateKey: dateKey,
        score: score,
        note: note,
        createdAt: DateTime.now(),
      );
      await db.insert('mood_entries', {
        'id': entry.id,
        'date_key': entry.dateKey,
        'score': entry.score,
        'note': entry.note,
        'created_at': entry.createdAt.toIso8601String(),
      });
      return entry;
    }

    final updated = MoodEntry(
      id: existing.id,
      dateKey: existing.dateKey,
      score: score,
      note: note,
      createdAt: existing.createdAt,
    );
    await db.update(
      'mood_entries',
      {'score': updated.score, 'note': updated.note},
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    return updated;
  }

  @override
  Future<void> deleteEntry(String entryId) async {
    final db = await _dbHelper.database;
    await db.delete('mood_entries', where: 'id = ?', whereArgs: [entryId]);
  }

  MoodEntry _fromRow(Map<String, Object?> row) {
    return MoodEntry(
      id: row['id'] as String,
      dateKey: row['date_key'] as String,
      score: row['score'] as int,
      note: row['note'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
