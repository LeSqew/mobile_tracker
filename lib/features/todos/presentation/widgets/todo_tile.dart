import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/todo_item.dart';

enum TodoMenuAction { edit, delete }

class TodoTile extends StatelessWidget {
  final TodoItem todo;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TodoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Checkbox(
          value: todo.completed,
          activeColor: AppColors.primary,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
            color: todo.completed ? AppColors.textSecondary : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: PopupMenuButton<TodoMenuAction>(
          icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
          onSelected: (action) {
            switch (action) {
              case TodoMenuAction.edit:
                onEdit();
              case TodoMenuAction.delete:
                onDelete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: TodoMenuAction.edit,
              child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Изменить')),
            ),
            PopupMenuItem(
              value: TodoMenuAction.delete,
              child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Удалить')),
            ),
          ],
        ),
        onTap: onToggle,
      ),
    );
  }
}
