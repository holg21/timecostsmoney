import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_providers.dart';
import '../utils/app_date_utils.dart';
import '../models/entry.dart';
import '../models/daily_log.dart';

import '../l10n/app_localizations.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Show last 7 days for logs too
    final logsAsync = ref.watch(recentLogsProvider(7));

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.analyticsTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHabitChart(context, ref),
            const SizedBox(height: 24),
            _buildMoodChart(context, logsAsync),
            const SizedBox(height: 24),
            _buildMotivationChart(context, logsAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitChart(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final dates = AppDateUtils.getDaysInWindow(now, 7);
    final entriesAsync =
        ref.watch(entryRangeProvider((start: dates.first, end: dates.last)));
    final habitsAsync = ref.watch(habitsProvider);

    return entriesAsync.when(
      data: (entries) {
        return habitsAsync.when(
          data: (habits) {
            final barGroups = <BarChartGroupData>[];

            for (int i = 0; i < dates.length; i++) {
              final date = dates[i];

              // Filter active habits for this date (created before or on this date)
              // We assume created_at is accurate. If null (unlikely), include it.
              final activeHabitsCount = habits.where((h) {
                return h.createdAt.isBefore(date.add(const Duration(days: 1)));
              }).length;

              // Habits Done
              final doneCount = entries
                  .where((e) =>
                      AppDateUtils.isSameDay(e.date, date) &&
                      e.status == HabitStatus.done)
                  .length;

              // Habits Not Done (Active - Done)
              // Ensure we don't show negative if something is weird with data
              final notDoneCount =
                  (activeHabitsCount - doneCount).clamp(0, 999);

              barGroups.add(
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: activeHabitsCount.toDouble(),
                      rodStackItems: [
                        BarChartRodStackItem(
                            0, doneCount.toDouble(), Colors.blue),
                        BarChartRodStackItem(doneCount.toDouble(),
                            activeHabitsCount.toDouble(), Colors.grey.shade300),
                      ],
                      width: 16,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              );
            }

            return _ChartCard(
              title: AppLocalizations.of(context)!.habitsCompletion,
              dates: dates,
              legend: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLegendItem(
                      AppLocalizations.of(context)!.realized, Colors.blue),
                  const SizedBox(width: 16),
                  _buildLegendItem(AppLocalizations.of(context)!.notRealized,
                      Colors.grey.shade300),
                ],
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (habits.length + 1).toDouble(),
                  titlesData: _buildTitlesData(dates),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: barGroups,
                ),
              ),
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (e, s) => Text('Error loading habits: $e'),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (e, s) => Text('Error loading entries: $e'),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildMoodChart(
      BuildContext context, AsyncValue<List<DailyLog>> logsAsync) {
    final now = DateTime.now();
    final dates = AppDateUtils.getDaysInWindow(now, 7);

    return logsAsync.when(
      data: (logs) {
        final spots = _mapLogsToSpots(logs, dates, (l) => l.mood.toDouble());
        return _ChartCard(
          title: AppLocalizations.of(context)!.moodFlow,
          dates: dates,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              titlesData: _buildTitlesData(dates),
              borderData: FlBorderData(show: true),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: Colors.amber,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                      show: true, color: Colors.amber.withOpacity(0.1)),
                ),
              ],
              minY: 0,
              maxY: 6,
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (e, s) => Text('Error: $e'),
    );
  }

  Widget _buildMotivationChart(
      BuildContext context, AsyncValue<List<DailyLog>> logsAsync) {
    final now = DateTime.now();
    final dates = AppDateUtils.getDaysInWindow(now, 7);

    return logsAsync.when(
      data: (logs) {
        final spots =
            _mapLogsToSpots(logs, dates, (l) => l.motivation.toDouble());
        return _ChartCard(
          title: AppLocalizations.of(context)!.motivationLevels,
          dates: dates,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              titlesData: _buildTitlesData(dates),
              borderData: FlBorderData(show: true),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: Colors.purple,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                      show: true, color: Colors.purple.withOpacity(0.1)),
                ),
              ],
              minY: 0,
              maxY: 6,
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (e, s) => Text('Error: $e'),
    );
  }

  List<FlSpot> _mapLogsToSpots(List<DailyLog> logs, List<DateTime> dates,
      double Function(DailyLog) getValue) {
    final spots = <FlSpot>[];
    for (int i = 0; i < dates.length; i++) {
      final date = dates[i];
      final log = logs.firstWhere(
        (l) => AppDateUtils.isSameDay(l.date, date),
        orElse: () => DailyLog(date: date, mood: 0, motivation: 0),
      );
      spots.add(FlSpot(i.toDouble(), getValue(log)));
    }
    return spots;
  }

  FlTitlesData _buildTitlesData(List<DateTime> dates) {
    return FlTitlesData(
      leftTitles: const AxisTitles(
          sideTitles:
              SideTitles(showTitles: true, reservedSize: 30, interval: 1)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index >= 0 && index < dates.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  AppDateUtils.formatDayOfWeek(dates[index]),
                  style: const TextStyle(fontSize: 10),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? legend;
  final List<DateTime> dates;

  const _ChartCard({
    required this.title,
    required this.child,
    required this.dates,
    this.legend,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (legend != null) legend!,
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 24, bottom: 12, left: 12, right: 24),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}
