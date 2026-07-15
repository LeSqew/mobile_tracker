import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_tile.dart';
import 'add_habit_screen.dart';
import 'habit_stats_screen.dart';
import 'habits_history_screen.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.habitsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'История',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HabitsHistoryScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<HabitProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.habits.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.habits.isEmpty) {
            return Center(
              child: Text(
                AppStrings.noHabits,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: provider.load,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.habits.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final habit = provider.habits[index];
                return HabitTile(
                  habit: habit,
                  completed: provider.isCompletedToday(habit.id),
                  value: provider.valueToday(habit.id),
                  onToggle: () => provider.toggleToday(habit.id),
                  onAdjustValue: (delta) => provider.adjustValueToday(habit, delta),
                  onSetValue: (newValue) => provider.setValueToday(habit, newValue),
                  onStats: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => HabitStatsScreen(habit: habit)),
                  ),
                  onEdit: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AddHabitScreen(habit: habit)),
                  ),
                  onDelete: () => provider.deleteHabit(habit.id),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'habits_fab',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddHabitScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
