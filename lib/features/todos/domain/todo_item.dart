import 'package:equatable/equatable.dart';

class TodoItem extends Equatable {
  final String id;
  final String dateKey;
  final String title;
  final bool completed;
  final DateTime createdAt;

  const TodoItem({
    required this.id,
    required this.dateKey,
    required this.title,
    required this.completed,
    required this.createdAt,
  });

  TodoItem copyWith({bool? completed}) {
    return TodoItem(
      id: id,
      dateKey: dateKey,
      title: title,
      completed: completed ?? this.completed,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, dateKey, title, completed, createdAt];
}
