import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../injection_container.dart';
import '../../domain/habit.dart';
import '../../domain/habit_repository.dart';
import '../providers/habit_day_detail_provider.dart';
import '../widgets/exact_value_dialog.dart';

class HabitDayDetailScreen extends StatefulWidget {
  final DateTime date;

  const HabitDayDetailScreen({super.key, required this.date});

  @override
  State<HabitDayDetailScreen> createState() => _HabitDayDetailScreenState();
}

class _HabitDayDetailScreenState extends State<HabitDayDetailScreen> {
  late final HabitDayDetailProvider _provider;
  late final String _dateKey;

  @override
  void initState() {
    super.initState();
    _dateKey = AppDateUtils.formatDateKey(widget.date);
    _provider = HabitDayDetailProvider(sl<HabitRepository>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.load(_dateKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: Text(AppDateUtils.formatHumanDate(widget.date))),
        body: Consumer<HabitDayDetailProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.habits.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.habits.isEmpty) {
              return Center(
                child: Text(
                  'В этот день ещё не было привычек',
                  style: TextStyle(color: Theme.of(context).colorScheme.outline),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.habits.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final habit = provider.habits[index];
                return _HabitDayRow(
                  habit: habit,
                  completed: provider.isCompleted(habit.id),
                  value: provider.valueFor(habit.id),
                  onToggle: () => provider.toggle(habit.id, _dateKey),
                  onAdjustValue: (delta) => provider.adjustValue(habit, _dateKey, delta),
                  onSetValue: (newValue) => provider.setValue(habit, _dateKey, newValue),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _HabitDayRow extends StatelessWidget {
  final Habit habit;
  final bool completed;
  final int value;
  final VoidCallback onToggle;
  final ValueChanged<int> onAdjustValue;
  final ValueChanged<int> onSetValue;

  const _HabitDayRow({
    required this.habit,
    required this.completed,
    required this.value,
    required this.onToggle,
    required this.onAdjustValue,
    required this.onSetValue,
  });

  @override
  Widget build(BuildContext context) {
    if (habit.type == HabitType.numeric) {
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
                    Text(habit.name, style: const TextStyle(fontWeight: FontWeight.w600)),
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
                  ExactValueChip(value: value, unit: unit, onSetValue: onSetValue),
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
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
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
        onTap: onToggle,
      ),
    );
  }
}
