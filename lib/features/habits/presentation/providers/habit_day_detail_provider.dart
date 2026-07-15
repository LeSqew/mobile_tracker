import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../domain/habit.dart';
import '../../domain/habit_repository.dart';

class HabitDayDetailProvider extends ChangeNotifier {
  final HabitRepository _repository;

  HabitDayDetailProvider(this._repository);

  List<Habit> _habits = [];
  Map<String, HabitLog> _logs = {};
  bool _isLoading = false;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;

  bool isCompleted(String habitId) => _logs[habitId]?.completed ?? false;
  int valueFor(String habitId) => _logs[habitId]?.value ?? 0;

  Future<void> load(String dateKey) async {
    _isLoading = true;
    notifyListeners();

    final all = await _repository.getHabits();
    final earliestLogDate = await _repository.getEarliestLogDate();
    _habits = all.where((h) {
      final floor = _habitFloorDateKey(h, earliestLogDate);
      return floor.compareTo(dateKey) <= 0;
    }).toList();
    _logs = await _repository.getLogsForDate(dateKey);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggle(String habitId, String dateKey) async {
    final newValue = !isCompleted(habitId);
    await _repository.setHabitCompleted(habitId, dateKey, newValue);
    await load(dateKey);
  }

  Future<void> adjustValue(Habit habit, String dateKey, int delta) async {
    final newValue = (valueFor(habit.id) + delta).clamp(0, 1 << 30);
    await _repository.setHabitValue(habit.id, dateKey, newValue, habit.targetValue ?? 1);
    await load(dateKey);
  }

  Future<void> setValue(Habit habit, String dateKey, int value) async {
    if (value < 0) return;
    await _repository.setHabitValue(habit.id, dateKey, value, habit.targetValue ?? 1);
    await load(dateKey);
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
