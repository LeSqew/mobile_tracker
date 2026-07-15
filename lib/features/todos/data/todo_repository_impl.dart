import 'package:uuid/uuid.dart';

import '../../../shared/database/database_helper.dart';
import '../domain/todo_item.dart';
import '../domain/todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  final DatabaseHelper _dbHelper;
  static const _uuid = Uuid();

  TodoRepositoryImpl(this._dbHelper);

  @override
  Future<List<TodoItem>> getTodosForDate(String dateKey) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'todos',
      where: 'date_key = ?',
      whereArgs: [dateKey],
      orderBy: 'created_at ASC',
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<List<TodoItem>> getAllTodos() async {
    final db = await _dbHelper.database;
    final rows = await db.query('todos', orderBy: 'created_at DESC');
    return rows.map(_fromRow).toList();
  }

  @override
  Future<TodoItem> addTodo(String dateKey, String title) async {
    final db = await _dbHelper.database;
    final todo = TodoItem(
      id: _uuid.v4(),
      dateKey: dateKey,
      title: title,
      completed: false,
      createdAt: DateTime.now(),
    );
    await db.insert('todos', {
      'id': todo.id,
      'date_key': todo.dateKey,
      'title': todo.title,
      'completed': 0,
      'created_at': todo.createdAt.toIso8601String(),
    });
    return todo;
  }

  @override
  Future<void> setCompleted(String todoId, bool completed) async {
    final db = await _dbHelper.database;
    await db.update(
      'todos',
      {'completed': completed ? 1 : 0},
      where: 'id = ?',
      whereArgs: [todoId],
    );
  }

  @override
  Future<void> updateTitle(String todoId, String title) async {
    final db = await _dbHelper.database;
    await db.update('todos', {'title': title}, where: 'id = ?', whereArgs: [todoId]);
  }

  @override
  Future<void> deleteTodo(String todoId) async {
    final db = await _dbHelper.database;
    await db.delete('todos', where: 'id = ?', whereArgs: [todoId]);
  }

  TodoItem _fromRow(Map<String, Object?> row) {
    return TodoItem(
      id: row['id'] as String,
      dateKey: row['date_key'] as String,
      title: row['title'] as String,
      completed: (row['completed'] as int) == 1,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
