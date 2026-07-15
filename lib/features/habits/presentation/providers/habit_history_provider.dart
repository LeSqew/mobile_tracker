import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../domain/habit.dart';
import '../../domain/habit_repository.dart';

class HabitDaySummary {
  final DateTime date;
  final int completedCount;
  final int totalCount;

  const HabitDaySummary({
    required this.date,
    required this.completedCount,
    required this.totalCount,
  });

  double get percent => totalCount == 0 ? 0 : completedCount / totalCount * 100;
}

class HabitHistoryProvider extends ChangeNotifier {
  final HabitRepository _repository;

  HabitHistoryProvider(this._repository);

  bool _isLoading = false;
  List<HabitDaySummary> _days = [];

  bool get isLoading => _isLoading;
  List<HabitDaySummary> get days => List.unmodifiable(_days);

  Future<void> load({int daysBack = 30}) async {
    _isLoading = true;
    notifyListeners();

    final habits = await _repository.getHabits();
    final logsByHabit = <String, Map<String, HabitLog>>{};
    for (final habit in habits) {
      logsByHabit[habit.id] = await _repository.getLogsForHabit(habit.id);
    }
    final earliestLogDate = await _repository.getEarliestLogDate();

    final today = AppDateUtils.todayKey();
    final result = <HabitDaySummary>[];
    for (var i = 1; i <= daysBack; i++) {
      final date = today.subtract(Duration(days: i));
      final dateKey = AppDateUtils.formatDateKey(date);

      final activeHabits = habits.where((h) {
        final floor = _habitFloorDateKey(h, earliestLogDate);
        return floor.compareTo(dateKey) <= 0;
      }).toList();
      if (activeHabits.isEmpty) continue;

      final completed =
          activeHabits.where((h) => logsByHabit[h.id]?[dateKey]?.completed == true).length;
      result.add(HabitDaySummary(
        date: date,
        completedCount: completed,
        totalCount: activeHabits.length,
      ));
    }

    _days = result;
    _isLoading = false;
    notifyListeners();
  }
}

/// The date (yyyy-MM-dd) from which [habit] can be counted: the later of its
/// creation date and the earliest date any habit log still exists, so days
/// whose logs were deleted read as "no data" instead of "0% completed".
String _habitFloorDateKey(Habit habit, String? earliestLogDate) {
  final createdKey = AppDateUtils.formatDateKey(habit.createdAt);
  if (earliestLogDate == null) return createdKey;
  return createdKey.compareTo(earliestLogDate) >= 0 ? createdKey : earliestLogDate;
}
