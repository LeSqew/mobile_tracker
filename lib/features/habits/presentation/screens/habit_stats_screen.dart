import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../injection_container.dart';
import '../../../analytics/domain/stats_period.dart';
import '../../domain/habit.dart';
import '../../domain/habit_repository.dart';
import '../providers/habit_stats_provider.dart';

class HabitStatsScreen extends StatefulWidget {
  final Habit habit;

  const HabitStatsScreen({super.key, required this.habit});

  @override
  State<HabitStatsScreen> createState() => _HabitStatsScreenState();
}

class _HabitStatsScreenState extends State<HabitStatsScreen> {
  late final HabitStatsProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = HabitStatsProvider(sl<HabitRepository>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.load(widget.habit);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.habit.name)),
        body: Consumer<HabitStatsProvider>(
          builder: (context, provider, _) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<StatsPeriod>(
                  segments: StatsPeriod.values
                      .map((p) => ButtonSegment(value: p, label: Text(p.label)))
                      .toList(),
                  selected: {provider.period},
                  onSelectionChanged: (s) => provider.setPeriod(widget.habit, s.first),
                ),
                const SizedBox(height: 16),
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  _SummaryCard(rate: provider.completionRate, habit: widget.habit),
                  const SizedBox(height: 12),
                  _HabitChartCard(
                    habit: widget.habit,
                    points: provider.points,
                    periodDays: provider.period.days,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final double rate;
  final Habit habit;

  const _SummaryCard({required this.rate, required this.habit});

  @override
  Widget build(BuildContext context) {
    final percent = (rate * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: rate,
                  minHeight: 10,
                  backgroundColor: AppColors.background,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text('$percent%', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _HabitChartCard extends StatelessWidget {
  final Habit habit;
  final List<HabitDayPoint> points;
  final int periodDays;

  const _HabitChartCard({required this.habit, required this.points, required this.periodDays});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 200,
          child: habit.type == HabitType.numeric ? _buildLineChart() : _buildBarChart(),
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    final existingPoints = points.where((p) => p.exists).toList();
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 1,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final point = existingPoints.firstWhere((p) => p.dayIndex == group.x);
              final status = point.completed ? 'Выполнено' : 'Не выполнено';
              return BarTooltipItem(
                '${AppDateUtils.formatShortDate(point.date)}\n$status',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              );
            },
          ),
        ),
        barGroups: existingPoints
            .map((p) => BarChartGroupData(
                  x: p.dayIndex,
                  barRods: [
                    BarChartRodData(
                      toY: p.completed ? 1 : 0.05,
                      color: p.completed ? AppColors.secondary : AppColors.background,
                      width: (200 / periodDays).clamp(4, 18).toDouble(),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                ))
            .toList(),
      ),
    );
  }

  Widget _buildLineChart() {
    final existingPoints = points.where((p) => p.exists).toList();
    final target = (habit.targetValue ?? 1).toDouble();
    final maxValue =
        existingPoints.fold<double>(target, (m, p) => p.value > m ? p.value.toDouble() : m);
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (periodDays - 1).toDouble(),
        minY: 0,
        maxY: maxValue * 1.2,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(horizontalLines: [
          HorizontalLine(
            y: target,
            color: AppColors.error,
            strokeWidth: 1.5,
            dashArray: [6, 4],
            label: HorizontalLineLabel(show: true, labelResolver: (_) => 'Норма'),
          ),
        ]),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (touchedSpots) => touchedSpots.map((spot) {
              final dayIndex = spot.x.toInt();
              final point = existingPoints.firstWhere((p) => p.dayIndex == dayIndex);
              final unit = habit.unit;
              final valueText = unit == null
                  ? spot.y.toStringAsFixed(2)
                  : '${spot.y.toStringAsFixed(2)} $unit';
              return LineTooltipItem(
                '${AppDateUtils.formatShortDate(point.date)}\n$valueText',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots:
                existingPoints.map((p) => FlSpot(p.dayIndex.toDouble(), p.value.toDouble())).toList(),
            isCurved: false,
            color: AppColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: AppColors.primary.withValues(alpha: 0.15)),
          ),
        ],
      ),
    );
  }
}
