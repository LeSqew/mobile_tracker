import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../injection_container.dart';
import '../../../analytics/presentation/providers/analytics_provider.dart';
import '../../domain/habit_repository.dart';
import '../providers/habit_history_provider.dart';
import 'habit_day_detail_screen.dart';

class HabitsHistoryScreen extends StatefulWidget {
  const HabitsHistoryScreen({super.key});

  @override
  State<HabitsHistoryScreen> createState() => _HabitsHistoryScreenState();
}

class _HabitsHistoryScreenState extends State<HabitsHistoryScreen> {
  late final HabitHistoryProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = HabitHistoryProvider(sl<HabitRepository>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: const Text('История привычек')),
        body: Consumer<HabitHistoryProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.days.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.days.isEmpty) {
              return Center(
                child: Text(
                  'Пока нет истории за прошлые дни',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.outline),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.days.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final day = provider.days[index];
                final percent = day.percent.round();
                final color = percent >= 100 ? AppColors.secondary : AppColors.primary;
                return Card(
                  child: ListTile(
                    title: Text(AppDateUtils.formatHumanDate(day.date)),
                    subtitle: Text('${day.completedCount} из ${day.totalCount} выполнено'),
                    trailing: Text(
                      '$percent%',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: color, fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => HabitDayDetailScreen(date: day.date)),
                      );
                      _provider.load();
                      if (context.mounted) context.read<AnalyticsProvider>().load();
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
