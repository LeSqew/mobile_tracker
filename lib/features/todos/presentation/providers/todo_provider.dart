import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../domain/todo_item.dart';
import '../../domain/todo_repository.dart';

class TodoProvider extends ChangeNotifier {
  final TodoRepository _repository;

  TodoProvider(this._repository);

  List<TodoItem> _todayTodos = [];
  bool _isLoading = false;

  List<TodoItem> get todayTodos => List.unmodifiable(_todayTodos);
  bool get isLoading => _isLoading;

  int get completedTodayCount => _todayTodos.where((t) => t.completed).length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    _todayTodos = await _repository.getTodosForDate(todayKey);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTodo(String title) async {
    if (title.trim().isEmpty) return;
    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    await _repository.addTodo(todayKey, title.trim());
    await load();
  }

  Future<void> toggleCompleted(TodoItem todo) async {
    await _repository.setCompleted(todo.id, !todo.completed);
    await load();
  }

  Future<void> updateTitle(TodoItem todo, String title) async {
    if (title.trim().isEmpty) return;
    await _repository.updateTitle(todo.id, title.trim());
    await load();
  }

  Future<void> deleteTodo(String todoId) async {
    await _repository.deleteTodo(todoId);
    await load();
  }
}
