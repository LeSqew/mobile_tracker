import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../domain/todo_repository.dart';

class TodoDaySummary {
  final DateTime date;
  final int completedCount;
  final int totalCount;

  const TodoDaySummary({
    required this.date,
    required this.completedCount,
    required this.totalCount,
  });

  double get percent => totalCount == 0 ? 0 : completedCount / totalCount * 100;
}

class TodoHistoryProvider extends ChangeNotifier {
  final TodoRepository _repository;

  TodoHistoryProvider(this._repository);

  bool _isLoading = false;
  List<TodoDaySummary> _days = [];

  bool get isLoading => _isLoading;
  List<TodoDaySummary> get days => List.unmodifiable(_days);

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final all = await _repository.getAllTodos();
    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());

    final grouped = <String, List<int>>{}; // dateKey -> [completedCount, totalCount]
    for (final todo in all) {
      if (todo.dateKey == todayKey) continue; // today is shown live in the main tab
      final counts = grouped.putIfAbsent(todo.dateKey, () => [0, 0]);
      counts[1]++;
      if (todo.completed) counts[0]++;
    }

    _days = grouped.entries
        .map((e) => TodoDaySummary(
              date: DateTime.parse(e.key),
              completedCount: e.value[0],
              totalCount: e.value[1],
            ))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    _isLoading = false;
    notifyListeners();
  }
}
