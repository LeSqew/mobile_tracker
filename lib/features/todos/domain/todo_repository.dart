import 'todo_item.dart';

abstract class TodoRepository {
  Future<List<TodoItem>> getTodosForDate(String dateKey);

  /// Returns every todo across all days (used for period-based analytics).
  Future<List<TodoItem>> getAllTodos();

  Future<TodoItem> addTodo(String dateKey, String title);
  Future<void> setCompleted(String todoId, bool completed);
  Future<void> updateTitle(String todoId, String title);
  Future<void> deleteTodo(String todoId);
}
