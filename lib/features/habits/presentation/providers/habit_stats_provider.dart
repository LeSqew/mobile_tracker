import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../analytics/domain/stats_period.dart';
import '../../domain/habit.dart';
import '../../domain/habit_repository.dart';

class HabitDayPoint {
  final int dayIndex;
  final DateTime date;

  /// Whether the habit had already been created on this day. Days before
  /// creation carry no data and must not count against the completion rate.
  final bool exists;
  final bool completed;
  final int value;

  const HabitDayPoint(this.dayIndex, this.date, this.exists, this.completed, this.value);
}

class HabitStatsProvider extends ChangeNotifier {
  final HabitRepository _repository;

  HabitStatsProvider(this._repository);

  StatsPeriod _period = StatsPeriod.week;
  bool _isLoading = false;
  List<HabitDayPoint> _points = [];
  double _completionRate = 0;

  StatsPeriod get period => _period;
  bool get isLoading => _isLoading;
  List<HabitDayPoint> get points => List.unmodifiable(_points);
  double get completionRate => _completionRate;

  Future<void> setPeriod(Habit habit, StatsPeriod period) async {
    if (_period == period) return;
    _period = period;
    await load(habit);
  }

  Future<void> load(Habit habit) async {
    _isLoading = true;
    notifyListeners();

    final days = AppDateUtils.lastNDays(_period.days);
    final logs = await _repository.getLogsForHabit(habit.id);
    final earliestLogDate = await _repository.getEarliestLogDate();
    final floorKey = _habitFloorDateKey(habit, earliestLogDate);

    _points = days.asMap().entries.map((entry) {
      final dateKey = AppDateUtils.formatDateKey(entry.value);
      final exists = floorKey.compareTo(dateKey) <= 0;
      final log = logs[dateKey];
      return HabitDayPoint(entry.key, entry.value, exists, log?.completed ?? false, log?.value ?? 0);
    }).toList();

    final relevantPoints = _points.where((p) => p.exists).toList();
    final completedCount = relevantPoints.where((p) => p.completed).length;
    _completionRate = relevantPoints.isEmpty ? 0 : completedCount / relevantPoints.length;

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
