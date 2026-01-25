import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/entry.dart';
import '../providers/data_providers.dart';
import '../utils/app_date_utils.dart';

class DailyHabitList extends ConsumerWidget {
  final DateTime date;
  final bool isReadOnly;

  const DailyHabitList({
    super.key,
    required this.date,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final entriesAsync =
        ref.watch(entryRangeProvider((start: date, end: date)));

    return habitsAsync.when(
      data: (habits) {
        // Filter habits that existed on this date
        // We compare habit.createdAt with the end of the 'date' day.
        // date is usually 00:00:00. So we want habits created before date + 1 day.
        final endOfDay = DateTime(date.year, date.month, date.day)
            .add(const Duration(days: 1));

        final visibleHabits = habits.where((h) {
          final createdWait = h.createdAt.isBefore(endOfDay);
          final matchesDay = h.frequency.contains(date.weekday);
          return createdWait && matchesDay;
        }).toList();

        if (visibleHabits.isEmpty) {
          return const Center(child: Text('No habits found for this date.'));
        }

        return entriesAsync.when(
          data: (entries) {
            return ListView.builder(
              itemCount: visibleHabits.length,
              itemBuilder: (context, index) {
                final habit = visibleHabits[index];
                // Find entry for this habit and date
                final entry = entries.firstWhere(
                  (e) =>
                      e.habitId == habit.id &&
                      AppDateUtils.isSameDay(e.date, date),
                  orElse: () => Entry(
                    id: '',
                    habitId: habit.id,
                    date: date,
                    updatedAt: DateTime.now(),
                    status: HabitStatus.pending,
                  ),
                );

                return ListTile(
                  title: Text(habit.emoji != null
                      ? '${habit.emoji} ${habit.name}'
                      : habit.name),
                  subtitle: habit.description != null
                      ? Text(habit.description!)
                      : null,
                  trailing: Checkbox(
                    value: entry.status == HabitStatus.done,
                    onChanged: isReadOnly
                        ? null
                        : (val) {
                            ref.read(toggleEntryStatusProvider)(entry);
                          },
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}
