import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../habits/domain/habit.dart';
import '../../../habits/domain/habit_repository.dart';
import '../../../mood/domain/mood_repository.dart';
import '../../../todos/domain/todo_repository.dart';
import '../../domain/stats_period.dart';

/// One day's combined progress, expressed as 0-100 percentages so habit
/// completion, todo completion and mood can share a single chart axis.
/// A null value means "no data that day" rather than "0%".
class DailyStat {
  final int dayIndex;
  final DateTime date;
  final double? habitPercent;
  final double? todoPercent;
  final double? moodPercent;

  const DailyStat({
    required this.dayIndex,
    required this.date,
    required this.habitPercent,
    required this.todoPercent,
    required this.moodPercent,
  });
}

class AnalyticsProvider extends ChangeNotifier {
  final HabitRepository _habitRepository;
  final MoodRepository _moodRepository;
  final TodoRepository _todoRepository;

  AnalyticsProvider(this._habitRepository, this._moodRepository, this._todoRepository);

  StatsPeriod _period = StatsPeriod.week;
  bool _isLoading = false;
  List<DailyStat> _dailyStats = [];
  double _habitCompletionRate = 0;
  double _todoCompletionRate = 0;
  double? _moodAverage;

  StatsPeriod get period => _period;
  bool get isLoading => _isLoading;
  List<DailyStat> get dailyStats => List.unmodifiable(_dailyStats);
  double get habitCompletionRate => _habitCompletionRate;
  double get todoCompletionRate => _todoCompletionRate;
  double? get moodAverage => _moodAverage;

  Future<void> setPeriod(StatsPeriod period) async {
    if (_period == period) return;
    _period = period;
    await load();
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final days = AppDateUtils.lastNDays(_period.days);
    final dateKeys = days.map(AppDateUtils.formatDateKey).toList();

    final habits = await _habitRepository.getHabits();
    final logsByHabit = <String, Map<String, HabitLog>>{};
    for (final habit in habits) {
      logsByHabit[habit.id] = await _habitRepository.getLogsForHabit(habit.id);
    }
    final earliestLogDate = await _habitRepository.getEarliestLogDate();

    // A habit only counts toward a day's stats once it existed AND once we
    // have log data going that far back, so creating a new habit never
    // changes past days, and days whose logs were cleaned up read as "no
    // data" rather than "0% completed".
    var totalHabitSlots = 0;
    var completedHabitSlots = 0;
    final habitPercentByDate = <String, double?>{};
    for (final dateKey in dateKeys) {
      final activeHabits = habits.where((h) {
        final floor = _habitFloorDateKey(h, earliestLogDate);
        return floor.compareTo(dateKey) <= 0;
      }).toList();
      if (activeHabits.isEmpty) {
        habitPercentByDate[dateKey] = null;
        continue;
      }
      final completedCount =
          activeHabits.where((h) => logsByHabit[h.id]?[dateKey]?.completed == true).length;
      totalHabitSlots += activeHabits.length;
      completedHabitSlots += completedCount;
      habitPercentByDate[dateKey] = completedCount / activeHabits.length * 100;
    }
    _habitCompletionRate = totalHabitSlots == 0 ? 0 : completedHabitSlots / totalHabitSlots;

    final allTodos = await _todoRepository.getAllTodos();
    final periodTodos = allTodos.where((t) => dateKeys.contains(t.dateKey)).toList();
    _todoCompletionRate = periodTodos.isEmpty
        ? 0
        : periodTodos.where((t) => t.completed).length / periodTodos.length;

    final moodEntries = await _moodRepository.getEntries();
    final periodMoodEntries = {
      for (final e in moodEntries.where((e) => dateKeys.contains(e.dateKey))) e.dateKey: e,
    };
    _moodAverage = periodMoodEntries.isEmpty
        ? null
        : periodMoodEntries.values.map((e) => e.score).reduce((a, b) => a + b) /
            periodMoodEntries.length;

    _dailyStats = dateKeys.asMap().entries.map((entry) {
      final index = entry.key;
      final dateKey = entry.value;

      final habitPercent = habitPercentByDate[dateKey];

      final todosThatDay = periodTodos.where((t) => t.dateKey == dateKey).toList();
      final todoPercent = todosThatDay.isEmpty
          ? null
          : todosThatDay.where((t) => t.completed).length / todosThatDay.length * 100;

      final moodPercent = periodMoodEntries[dateKey] == null
          ? null
          : periodMoodEntries[dateKey]!.score * 10.0;

      return DailyStat(
        dayIndex: index,
        date: days[index],
        habitPercent: habitPercent,
        todoPercent: todoPercent,
        moodPercent: moodPercent,
      );
    }).toList();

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
