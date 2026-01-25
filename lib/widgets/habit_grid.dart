import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../models/entry.dart';
import '../providers/data_providers.dart';
import '../utils/app_date_utils.dart';
import 'grid_cell.dart';

class HabitGrid extends ConsumerWidget {
  const HabitGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

    // Determine date window: Past 6 days + Today = 7 days
    final now = DateTime.now();
    final dates = AppDateUtils.getDaysInWindow(now, 7);

    // Fetch entries for this range
    final entriesAsync =
        ref.watch(entryRangeProvider((start: dates.first, end: dates.last)));

    return habitsAsync.when(
      data: (habits) {
        if (habits.isEmpty) {
          return const Center(child: Text('No habits yet. Add one!'));
        }

        return entriesAsync.when(
          data: (entries) {
            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row (Dates)
                    _buildDateHeader(dates),
                    // Habit Rows
                    ...habits.map((habit) =>
                        _buildHabitRow(context, ref, habit, dates, entries)),
                  ],
                ),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) =>
              Center(child: Text('Error loading entries: $err')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error loading habits: $err')),
    );
  }

  Widget _buildDateHeader(List<DateTime> dates) {
    return Row(
      children: [
        const SizedBox(width: 150), // Spacing for Habit Name column
        ...dates.map((date) => Container(
              width: 40,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                children: [
                  Text(
                    AppDateUtils.formatDayOfWeek(date),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                  Text(
                    AppDateUtils.formatDayNumber(date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildHabitRow(BuildContext context, WidgetRef ref, Habit habit,
      List<DateTime> dates, List<Entry> entries) {
    return Row(
      children: [
        // Habit Name Column
        Container(
          width: 150,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            habit.emoji != null ? '${habit.emoji} ${habit.name}' : habit.name,
            style: const TextStyle(fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // Grid Cells
        ...dates.map((date) {
          // Find entry for this habit and date
          final entry = entries.firstWhere(
            (e) =>
                e.habitId == habit.id && AppDateUtils.isSameDay(e.date, date),
            orElse: () => Entry(
                // Placeholder entry
                id: '',
                habitId: habit.id,
                date: date,
                updatedAt: DateTime.now(),
                status: HabitStatus.pending),
          );

          // Check if it's a "real" entry (has ID or persists)
          // Actually, our logic in provider handles "toggle" on a dummy entry efficiently if we pass it correctly?
          // The provider expects an Entry. If ID is empty strings, we might need to handle creation.
          // Let's ensure we act on the repository correctly.

          return GridCell(
            date: date,
            entry: entry.id.isEmpty && entry.status == HabitStatus.pending
                ? null
                : entry,
            onTap: () async {
              await ref.read(toggleEntryStatusProvider)(entry);
            },
          );
        }),
      ],
    );
  }
}
