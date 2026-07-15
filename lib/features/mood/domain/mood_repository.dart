import 'mood_entry.dart';

abstract class MoodRepository {
  Future<List<MoodEntry>> getEntries();
  Future<MoodEntry?> getEntryForDate(String dateKey);
  Future<MoodEntry> upsertEntry({
    required String dateKey,
    required int score,
    String? note,
  });

  Future<void> deleteEntry(String entryId);
}
