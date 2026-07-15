import 'package:flutter/foundation.dart';

import '../../domain/todo_item.dart';
import '../../domain/todo_repository.dart';

class TodoDayDetailProvider extends ChangeNotifier {
  final TodoRepository _repository;

  TodoDayDetailProvider(this._repository);

  List<TodoItem> _todos = [];
  bool _isLoading = false;

  List<TodoItem> get todos => List.unmodifiable(_todos);
  bool get isLoading => _isLoading;
  int get completedCount => _todos.where((t) => t.completed).length;

  Future<void> load(String dateKey) async {
    _isLoading = true;
    notifyListeners();

    _todos = await _repository.getTodosForDate(dateKey);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTodo(String dateKey, String title) async {
    if (title.trim().isEmpty) return;
    await _repository.addTodo(dateKey, title.trim());
    await load(dateKey);
  }

  Future<void> toggleCompleted(TodoItem todo) async {
    await _repository.setCompleted(todo.id, !todo.completed);
    await load(todo.dateKey);
  }

  Future<void> updateTitle(TodoItem todo, String title) async {
    if (title.trim().isEmpty) return;
    await _repository.updateTitle(todo.id, title.trim());
    await load(todo.dateKey);
  }

  Future<void> deleteTodo(TodoItem todo) async {
    await _repository.deleteTodo(todo.id);
    await load(todo.dateKey);
  }
}
