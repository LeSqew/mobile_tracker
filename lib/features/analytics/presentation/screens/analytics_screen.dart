import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/stats_period.dart';
import '../providers/analytics_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Статистика')),
      body: Consumer<AnalyticsProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<StatsPeriod>(
                segments: StatsPeriod.values
                    .map((p) => ButtonSegment(value: p, label: Text(p.label)))
                    .toList(),
                selected: {provider.period},
                onSelectionChanged: (selection) => provider.setPeriod(selection.first),
              ),
              const SizedBox(height: 16),
              if (provider.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                _CombinedChartCard(
                  stats: provider.dailyStats,
                  periodDays: provider.period.days,
                  habitRate: provider.habitCompletionRate,
                  todoRate: provider.todoCompletionRate,
                  moodAverage: provider.moodAverage,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CombinedChartCard extends StatelessWidget {
  final List<DailyStat> stats;
  final int periodDays;
  final double habitRate;
  final double todoRate;
  final double? moodAverage;

  static const _habitColor = AppColors.primary;
  static const _todoColor = AppColors.secondary;
  static const _moodColor = Color(0xFFFFA726);

  const _CombinedChartCard({
    required this.stats,
    required this.periodDays,
    required this.habitRate,
    required this.todoRate,
    required this.moodAverage,
  });

  @override
  Widget build(BuildContext context) {
    final habitSpots = stats
        .where((s) => s.habitPercent != null)
        .map((s) => FlSpot(s.dayIndex.toDouble(), s.habitPercent!))
        .toList();
    final todoSpots = stats
        .where((s) => s.todoPercent != null)
        .map((s) => FlSpot(s.dayIndex.toDouble(), s.todoPercent!))
        .toList();
    final moodSpots = stats
        .where((s) => s.moodPercent != null)
        .map((s) => FlSpot(s.dayIndex.toDouble(), s.moodPercent!))
        .toList();

    final hasAnyData = habitSpots.isNotEmpty || todoSpots.isNotEmpty || moodSpots.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Общая динамика', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            if (!hasAnyData)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Недостаточно данных за этот период',
                  style: TextStyle(color: Theme.of(context).colorScheme.outline),
                ),
              )
            else
              SizedBox(
                height: 220,
                child: LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: (periodDays - 1).toDouble(),
                    minY: 0,
                    maxY: 100,
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    titlesData: const FlTitlesData(
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 36, interval: 25),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipItems: (touchedSpots) => touchedSpots.asMap().entries.map((entry) {
                          final spot = entry.value;
                          final dayIndex = spot.x.toInt();
                          final date = dayIndex >= 0 && dayIndex < stats.length
                              ? stats[dayIndex].date
                              : null;
                          final dateText =
                              entry.key == 0 && date != null ? '${AppDateUtils.formatShortDate(date)}\n' : '';
                          final valueText = spot.barIndex == 2
                              ? '${(spot.y / 10).toStringAsFixed(2)}/10'
                              : '${spot.y.toStringAsFixed(2)}%';
                          final label = switch (spot.barIndex) {
                            0 => 'Привычки',
                            1 => 'Дела',
                            _ => 'Настроение',
                          };
                          return LineTooltipItem(
                            '$dateText$label: $valueText',
                            TextStyle(
                              color: spot.bar.color ?? Colors.white,
                              fontWeight: entry.key == 0 ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    lineBarsData: [
                      _buildLine(habitSpots, _habitColor),
                      _buildLine(todoSpots, _todoColor),
                      _buildLine(moodSpots, _moodColor),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _Legend(
                  color: _habitColor,
                  label: 'Привычки',
                  value: '${(habitRate * 100).round()}%',
                ),
                _Legend(
                  color: _todoColor,
                  label: 'Дела',
                  value: '${(todoRate * 100).round()}%',
                ),
                _Legend(
                  color: _moodColor,
                  label: 'Настроение',
                  value: moodAverage == null ? '—' : '${moodAverage!.toStringAsFixed(1)}/10',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  LineChartBarData _buildLine(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: false,
      color: color,
      barWidth: 3,
      dotData: const FlDotData(show: true),
      belowBarData: BarAreaData(show: false),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _Legend({required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text('$label: ', style: const TextStyle(color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
