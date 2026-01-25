import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/app_date_utils.dart';
import '../widgets/daily_habit_list.dart';
import '../widgets/mood_tracker.dart';
import '../models/daily_log.dart';
import '../providers/data_providers.dart';

import '../l10n/app_localizations.dart';

class DayDetailScreen extends ConsumerStatefulWidget {
  final DateTime date;

  const DayDetailScreen({super.key, required this.date});

  @override
  ConsumerState<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends ConsumerState<DayDetailScreen> {
  @override
  Widget build(BuildContext context) {
    // Determine if it's read-only (past days, excluding today)
    // Actually user said: "quand je clique sur le jour en calendrier que je ne peux rien changer".
    // Does this mean even today if accessed via calendar? "clique sur le jour en calendrier" implies navigation.
    // Usually Calendar can access today. "si avant j'avais pas de habitude...".
    // Interpretation: Past days are read-only. Today is editable. Future?
    // Let's assume strict Past = ReadOnly. Today = Editable.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // If date is strictly before today
    final isReadOnly = widget.date.isBefore(today);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
              '${AppDateUtils.formatDayNumber(widget.date)} ${AppDateUtils.formatDayOfWeek(widget.date)}'),
          bottom: TabBar(
            tabs: [
              Tab(text: AppLocalizations.of(context)!.todaysHabits),
              Tab(text: AppLocalizations.of(context)!.tabMood),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Habits
            DailyHabitList(date: widget.date, isReadOnly: isReadOnly),

            // Tab 2: Mood
            _MoodTab(date: widget.date, isReadOnly: isReadOnly),
          ],
        ),
      ),
    );
  }
}

class _MoodTab extends ConsumerWidget {
  final DateTime date;
  final bool isReadOnly;

  const _MoodTab({required this.date, required this.isReadOnly});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logAsync = ref.watch(dailyLogProvider(date));

    return logAsync.when(
      data: (log) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              MoodTracker(
                mood: log.mood,
                motivation: log.motivation,
                isReadOnly: isReadOnly,
                onMoodChanged: (val) async {
                  if (!isReadOnly) {
                    await _updateLog(ref, log.copyWith(mood: val));
                  }
                },
                onMotivationChanged: (val) async {
                  if (!isReadOnly) {
                    await _updateLog(ref, log.copyWith(motivation: val));
                  }
                },
              ),
              const SizedBox(height: 20),
              TextField(
                controller: TextEditingController(text: log.note),
                enabled: !isReadOnly,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.dailyNote,
                  border: const OutlineInputBorder(),
                ),
                maxLines: 3,
                onSubmitted: (val) async {
                  if (!isReadOnly) {
                    await _updateLog(ref, log.copyWith(note: val));
                  }
                },
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Future<void> _updateLog(WidgetRef ref, DailyLog updatedLog) async {
    await ref.read(dailyLogRepositoryProvider).saveLog(updatedLog);
    ref.read(dataUpdateTriggerProvider.notifier).state++;
    ref.invalidate(dailyLogProvider(date));
  }
}
