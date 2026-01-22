import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_providers.dart';
import '../utils/app_date_utils.dart';
import '../models/entry.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Show last 7 days
    final now = DateTime.now();
    final dates = AppDateUtils.getDaysInWindow(now, 7);

    final entriesAsync =
        ref.watch(entryRangeProvider((start: dates.first, end: dates.last)));

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: entriesAsync.when(
        data: (entries) {
          // Prepare chart data: count of 'done' entries per day
          final spots = <FlSpot>[];
          for (int i = 0; i < dates.length; i++) {
            final date = dates[i];
            final count = entries
                .where((e) =>
                    AppDateUtils.isSameDay(e.date, date) &&
                    e.status == HabitStatus.done)
                .length;
            spots.add(FlSpot(i.toDouble(), count.toDouble()));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Completed Habits (Last 7 Days)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 300,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.only(
                          top: 24, bottom: 12, left: 12, right: 24),
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(
                              show: true, drawVerticalLine: false),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index >= 0 && index < dates.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        AppDateUtils.formatDayNumber(
                                            dates[index]),
                                        style: const TextStyle(
                                            fontSize: 10, color: Colors.grey),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: 1,
                            )),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(
                              show: true,
                              border: Border.all(
                                  color: Colors.grey.withOpacity(0.2))),
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: Theme.of(context).primaryColor,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.1),
                              ),
                            ),
                          ],
                          minY: 0,
                          // Max Y could be the max count found or at least 5
                          maxY: (spots.isNotEmpty
                                      ? spots
                                          .map((s) => s.y)
                                          .reduce((a, b) => a > b ? a : b)
                                      : 5)
                                  .clamp(5, 100)
                                  .toDouble() +
                              1,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildSummaryStats(entries),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSummaryStats(List<Entry> entries) {
    final totalCompleted =
        entries.where((e) => e.status == HabitStatus.done).length;
    final totalMissed =
        entries.where((e) => e.status == HabitStatus.missed).length;

    return Row(
      children: [
        _buildStatCard('Total Done', totalCompleted.toString(), Colors.green),
        const SizedBox(width: 16),
        _buildStatCard('Total Missed', totalMissed.toString(), Colors.red),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(value,
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
