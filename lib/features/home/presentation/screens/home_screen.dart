import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../analytics/presentation/providers/analytics_provider.dart';
import '../../../analytics/presentation/screens/analytics_screen.dart';
import '../../../habits/presentation/providers/habit_provider.dart';
import '../../../habits/presentation/screens/habits_screen.dart';
import '../../../mood/presentation/providers/mood_provider.dart';
import '../../../mood/presentation/screens/mood_screen.dart';
import '../../../todos/presentation/providers/todo_provider.dart';
import '../../../todos/presentation/screens/todos_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _habitsTabIndex = 0;
  static const _todosTabIndex = 1;
  static const _todayTabIndex = 2;
  static const _moodTabIndex = 3;
  static const _statsTabIndex = 4;

  int _tabIndex = _todayTabIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().load();
      context.read<MoodProvider>().load();
      context.read<TodoProvider>().load();
    });
  }

  void _goToTab(int index) {
    setState(() => _tabIndex = index);
    if (index == _statsTabIndex) {
      context.read<AnalyticsProvider>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HabitsScreen(),
      const TodosScreen(),
      _TodayOverview(onNavigate: _goToTab),
      const MoodScreen(),
      const AnalyticsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.check_circle_outline), label: AppStrings.navHabits),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), label: AppStrings.navTodos),
          NavigationDestination(icon: Icon(Icons.today_outlined), label: AppStrings.navHome),
          NavigationDestination(icon: Icon(Icons.mood_outlined), label: AppStrings.navMood),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: AppStrings.navStats),
        ],
      ),
    );
  }
}

class _TodayOverview extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const _TodayOverview({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final today = AppDateUtils.todayKey();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            AppDateUtils.formatHumanDate(today),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          Consumer<HabitProvider>(
            builder: (context, habits, _) {
              final total = habits.habits.length;
              final done = habits.completedTodayCount;
              final allDone = total > 0 && done == total;
              return _ProgressCard(
                icon: Icons.check_circle_outline,
                title: AppStrings.navHabits,
                value: total == 0 ? 'Нет привычек' : '$done из $total выполнено',
                progress: total == 0 ? 0 : done / total,
                color: allDone ? AppColors.secondary : AppColors.primary,
                onTap: () => onNavigate(_HomeScreenState._habitsTabIndex),
              );
            },
          ),
          const SizedBox(height: 12),
          Consumer<MoodProvider>(
            builder: (context, mood, _) {
              final entry = mood.todayEntry;
              return _ProgressCard(
                icon: Icons.mood_outlined,
                title: AppStrings.navMood,
                value: entry == null ? 'Ещё не отмечено' : 'Оценка: ${entry.score}/10',
                progress: entry == null ? 0 : entry.score / 10,
                color: entry == null ? AppColors.primary : AppColors.moodScale[entry.score - 1],
                onTap: () => onNavigate(_HomeScreenState._moodTabIndex),
              );
            },
          ),
          const SizedBox(height: 12),
          Consumer<TodoProvider>(
            builder: (context, todos, _) {
              final total = todos.todayTodos.length;
              final done = todos.completedTodayCount;
              final allDone = total > 0 && done == total;
              return _ProgressCard(
                icon: Icons.checklist_outlined,
                title: AppStrings.navTodos,
                value: total == 0 ? 'Нет дел на сегодня' : '$done из $total выполнено',
                progress: total == 0 ? 0 : done / total,
                color: allDone ? AppColors.secondary : AppColors.primary,
                onTap: () => onNavigate(_HomeScreenState._todosTabIndex),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final double progress;
  final Color color;
  final VoidCallback onTap;

  const _ProgressCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.progress,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(value, style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0, 1).toDouble(),
                        minHeight: 6,
                        backgroundColor: AppColors.background,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
