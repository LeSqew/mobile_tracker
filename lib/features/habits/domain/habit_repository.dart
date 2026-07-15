import 'habit.dart';

abstract class HabitRepository {
  Future<List<Habit>> getHabits();

  Future<Habit> createHabit(
    String name, {
    HabitType type = HabitType.binary,
    int? targetValue,
    String? unit,
  });

  Future<void> deleteHabit(String habitId);

  /// Updates the name (and, for numeric habits, target/unit) of an existing habit.
  Future<void> updateHabit(Habit habit);

  /// Returns the log entries for all habits on the given date key (yyyy-MM-dd).
  Future<Map<String, HabitLog>> getLogsForDate(String dateKey);

  /// Returns all log entries for a single habit, keyed by date.
  Future<Map<String, HabitLog>> getLogsForHabit(String habitId);

  Future<void> setHabitCompleted(String habitId, String dateKey, bool completed);

  /// Records today's progress value for a numeric habit; marks it completed
  /// once [value] reaches [targetValue].
  Future<void> setHabitValue(String habitId, String dateKey, int value, int targetValue);

  /// The earliest date (yyyy-MM-dd) with any recorded habit log, or null if
  /// there are none. Used as a floor so days whose logs were deleted (e.g. by
  /// a cleanup) read as "no data" instead of "0% completed".
  Future<String?> getEarliestLogDate();
}
