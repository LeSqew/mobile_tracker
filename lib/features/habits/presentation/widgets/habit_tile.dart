import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/habit.dart';
import 'exact_value_dialog.dart';

enum HabitMenuAction { stats, edit, delete }

class HabitTile extends StatelessWidget {
  final Habit habit;
  final bool completed;
  final int value;
  final VoidCallback onToggle;
  final ValueChanged<int> onAdjustValue;
  final ValueChanged<int> onSetValue;
  final VoidCallback onStats;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.value,
    required this.onToggle,
    required this.onAdjustValue,
    required this.onSetValue,
    required this.onStats,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _buildMenu() {
    return PopupMenuButton<HabitMenuAction>(
      icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
      onSelected: (action) {
        switch (action) {
          case HabitMenuAction.stats:
            onStats();
          case HabitMenuAction.edit:
            onEdit();
          case HabitMenuAction.delete:
            onDelete();
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: HabitMenuAction.stats,
          child: ListTile(leading: Icon(Icons.bar_chart_outlined), title: Text('Статистика')),
        ),
        PopupMenuItem(
          value: HabitMenuAction.edit,
          child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Изменить')),
        ),
        PopupMenuItem(
          value: HabitMenuAction.delete,
          child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Удалить')),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (habit.type == HabitType.numeric) {
      return _buildNumeric(context);
    }
    return _buildBinary(context);
  }

  Widget _buildBinary(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: completed ? TextDecoration.lineThrough : null,
            color: completed ? AppColors.textSecondary : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: Checkbox(
          value: completed,
          activeColor: AppColors.primary,
          onChanged: (_) => onToggle(),
        ),
        trailing: _buildMenu(),
        onTap: onToggle,
      ),
    );
  }

  Widget _buildNumeric(BuildContext context) {
    final target = habit.targetValue ?? 1;
    final progress = (value / target).clamp(0, 1).toDouble();
    final unit = habit.unit;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          habit.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: completed ? AppColors.textSecondary : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (completed)
                        const Icon(Icons.check_circle, color: AppColors.secondary, size: 20),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: AppColors.background,
                      color: completed ? AppColors.secondary : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unit == null ? '$value из $target' : '$value из $target $unit',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ExactValueChip(
                  value: value,
                  unit: unit,
                  onSetValue: onSetValue,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: value > 0 ? () => onAdjustValue(-1) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppColors.primary,
                      onPressed: () => onAdjustValue(1),
                    ),
                    _buildMenu(),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
