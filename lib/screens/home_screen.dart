import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../widgets/daily_habit_list.dart';
import '../widgets/mood_tracker.dart';
import '../widgets/add_habit_dialog.dart';
import '../providers/data_providers.dart';
import '../models/daily_log.dart';
import 'analytics_screen.dart';
import 'settings_screen.dart';
import 'calendar_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Today
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.appTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: AppLocalizations.of(context)!.tabToday),
              Tab(text: AppLocalizations.of(context)!.tabHabits),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_month),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CalendarScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.bar_chart),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AnalyticsScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Today (Habits + Mood)
            _TodayTab(today: today),

            // Tab 2: Habit Management
            const _HabitManagementTab(),
          ],
        ),
      ),
    );
  }
}

class _TodayTab extends ConsumerWidget {
  final DateTime today;
  const _TodayTab({required this.today});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logAsync = ref.watch(dailyLogProvider(today));

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(AppLocalizations.of(context)!.todaysHabits,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          SizedBox(
            height:
                300, // Fixed height or use shrinkWrap in DailyHabitList if mostly empty
            // Better to let DailyHabitList be flexible but we start with SizedBox for simplicity in ScrollView
            child: DailyHabitList(date: today),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(AppLocalizations.of(context)!.todaysVibe,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          logAsync.when(
            data: (log) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: MoodTracker(
                  mood: log.mood,
                  motivation: log.motivation,
                  onMoodChanged: (val) async {
                    await _updateLog(ref, log, today, mood: val);
                  },
                  onMotivationChanged: (val) async {
                    await _updateLog(ref, log, today, motivation: val);
                  },
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _updateLog(WidgetRef ref, DailyLog log, DateTime date,
      {int? mood, int? motivation}) async {
    final updated = log.copyWith(mood: mood, motivation: motivation);
    await ref.read(dailyLogRepositoryProvider).saveLog(updated);
    ref.read(dataUpdateTriggerProvider.notifier).state++;
    ref.invalidate(dailyLogProvider(date));
  }
}

class _HabitManagementTab extends ConsumerWidget {
  const _HabitManagementTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

    return Stack(
      children: [
        habitsAsync.when(
          data: (habits) {
            if (habits.isEmpty) {
              return Center(
                  child: Text(AppLocalizations.of(context)!.noHabitsMessage));
            }
            return ListView.builder(
              itemCount: habits.length,
              itemBuilder: (context, index) {
                final habit = habits[index];
                return ListTile(
                  title: Text(habit.emoji != null
                      ? '${habit.emoji} ${habit.name}'
                      : habit.name),
                  subtitle: habit.description != null
                      ? Text(habit.description!)
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => AddHabitDialog(habit: habit),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.grey),
                        onPressed: () {
                          // Optional: Confirm delete
                          ref
                              .read(habitsProvider.notifier)
                              .deleteHabit(habit.id);
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: () {
              showDialog(
                  context: context, builder: (_) => const AddHabitDialog());
            },
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
