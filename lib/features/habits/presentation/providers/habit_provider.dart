import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../domain/habit.dart';
import '../../domain/habit_repository.dart';

class HabitProvider extends ChangeNotifier {
  final HabitRepository _repository;

  HabitProvider(this._repository);

  List<Habit> _habits = [];
  Map<String, HabitLog> _todayLogs = {};
  bool _isLoading = false;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;

  bool isCompletedToday(String habitId) => _todayLogs[habitId]?.completed ?? false;

  int valueToday(String habitId) => _todayLogs[habitId]?.value ?? 0;

  int get completedTodayCount =>
      _habits.where((h) => isCompletedToday(h.id)).length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    _habits = await _repository.getHabits();
    _todayLogs = await _repository.getLogsForDate(todayKey);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addBinaryHabit(String name) async {
    if (name.trim().isEmpty) return;
    await _repository.createHabit(name.trim());
    await load();
  }

  Future<void> addNumericHabit(String name, int targetValue, String? unit) async {
    if (name.trim().isEmpty || targetValue <= 0) return;
    await _repository.createHabit(
      name.trim(),
      type: HabitType.numeric,
      targetValue: targetValue,
      unit: unit?.trim().isEmpty ?? true ? null : unit!.trim(),
    );
    await load();
  }

  Future<void> deleteHabit(String habitId) async {
    await _repository.deleteHabit(habitId);
    await load();
  }

  Future<void> updateHabit(Habit habit, {required String name, int? targetValue, String? unit}) async {
    if (name.trim().isEmpty) return;
    final updated = Habit(
      id: habit.id,
      name: name.trim(),
      type: habit.type,
      targetValue: habit.type == HabitType.numeric ? targetValue : null,
      unit: habit.type == HabitType.numeric
          ? (unit?.trim().isEmpty ?? true ? null : unit!.trim())
          : null,
      createdAt: habit.createdAt,
      archived: habit.archived,
    );
    await _repository.updateHabit(updated);
    await load();
  }

  Future<void> toggleToday(String habitId) async {
    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    final newValue = !isCompletedToday(habitId);
    await _repository.setHabitCompleted(habitId, todayKey, newValue);
    await load();
  }

  Future<void> adjustValueToday(Habit habit, int delta) async {
    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    final newValue = (valueToday(habit.id) + delta).clamp(0, 1 << 30);
    await _repository.setHabitValue(habit.id, todayKey, newValue, habit.targetValue ?? 1);
    await load();
  }

  Future<void> setValueToday(Habit habit, int value) async {
    if (value < 0) return;
    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    await _repository.setHabitValue(habit.id, todayKey, value, habit.targetValue ?? 1);
    await load();
  }
}
