import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../database/entry_repository.dart';
import '../database/habit_repository.dart';
import '../database/daily_log_repository.dart';
import '../models/entry.dart';
import '../models/habit.dart';
import '../models/daily_log.dart';

// Database & Repositories
final databaseHelperProvider = Provider((ref) => DatabaseHelper.instance);

final habitRepositoryProvider = Provider((ref) {
  return HabitRepository(ref.watch(databaseHelperProvider));
});

final entryRepositoryProvider = Provider((ref) {
  return EntryRepository(ref.watch(databaseHelperProvider));
});

final dailyLogRepositoryProvider = Provider((ref) {
  return DailyLogRepository(ref.watch(databaseHelperProvider));
});

final dailyLogProvider =
    FutureProvider.family<DailyLog, DateTime>((ref, date) async {
  ref.watch(dataUpdateTriggerProvider);
  final repository = ref.read(dailyLogRepositoryProvider);
  return repository.getLog(date);
});

final recentLogsProvider =
    FutureProvider.family<List<DailyLog>, int>((ref, limit) async {
  ref.watch(dataUpdateTriggerProvider);
  final repository = ref.read(dailyLogRepositoryProvider);
  return repository.getRecentLogs(limit);
});

// Habits State
final habitsProvider = AsyncNotifierProvider<HabitsNotifier, List<Habit>>(() {
  return HabitsNotifier();
});

class HabitsNotifier extends AsyncNotifier<List<Habit>> {
  @override
  Future<List<Habit>> build() async {
    return _fetchHabits();
  }

  Future<List<Habit>> _fetchHabits() {
    final repository = ref.read(habitRepositoryProvider);
    return repository.getHabits();
  }

  Future<void> addHabit(String name,
      {String? description, List<int>? frequency, String? emoji}) async {
    final repository = ref.read(habitRepositoryProvider);
    final habit = Habit(
      id: const Uuid().v4(),
      name: name,
      description: description,
      createdAt: DateTime.now(),
      frequency: frequency ?? [1, 2, 3, 4, 5, 6, 7],
      emoji: emoji,
    );
    await repository.insertHabit(habit);
    ref.invalidateSelf();
  }

  Future<void> updateHabit(Habit habit) async {
    final repository = ref.read(habitRepositoryProvider);
    await repository.updateHabit(habit);
    ref.invalidateSelf();
  }

  Future<void> deleteHabit(String id) async {
    final repository = ref.read(habitRepositoryProvider);
    await repository.deleteHabit(id);
    ref.invalidateSelf();
  }
}

// Entries State
// We often need entries for a specific date range (e.g., current week/month)
final entryRangeProvider =
    FutureProvider.family<List<Entry>, ({DateTime start, DateTime end})>(
        (ref, range) async {
  ref.watch(dataUpdateTriggerProvider); // Watch for manual updates
  final repository = ref.read(entryRepositoryProvider);
  return repository.getEntriesForDateRange(range.start, range.end);
});

// Helper to toggle status
final toggleEntryStatusProvider = Provider((ref) {
  return (Entry entry) async {
    final repository = ref.read(entryRepositoryProvider);

    // Cycle: Pending (default/null) -> Done -> Missed -> Pending
    HabitStatus nextStatus;
    switch (entry.status) {
      case HabitStatus.pending:
        nextStatus = HabitStatus.done;
        break;
      case HabitStatus.done:
        nextStatus = HabitStatus.missed;
        break;
      case HabitStatus.missed:
        nextStatus = HabitStatus.pending;
        break;
    }

    var updatedEntry = entry.copyWith(
      status: nextStatus,
      updatedAt: DateTime.now(),
    );

    if (updatedEntry.id.isEmpty) {
      updatedEntry = updatedEntry.copyWith(id: const Uuid().v4());
    }

    await repository.saveEntry(updatedEntry);
    // Invalidate the range provider to refresh UI
    // Note: Invalidating family providers is tricky without the params.
    // We might need a better architecture, but for now we can rely on manual refresh or use a Stream.
    // A simple hack is to expose a 'refreshEntries' method.
    // For now, we invalidate the specific family if possible, or just let the UI rebuild if we returned a Stream.
    // Riverpod's AsyncValue should ideally be updated.
    // A quick fix used in simple apps: ref.invalidate(entryRangeProvider);
    // But this invalidates ALL ranges. acceptable for this MVP.
    ref.invalidate(entryRepositoryProvider); // simpler? No, repo is static.
    // We simply invalidate all checks.
    // Actually, we can't easily invalidate all families.
    // But the Grid watches entryRangeProvider(range).
    // If we can't find the range, we can just hope the user scrolls or we force refresh.
    // Better: make entryRangeProvider a StreamProvider based on a database stream (complex).
    // Or, just return the updated entry to the caller? The caller (UI) can't manually update the provider state easily without a Notifier.

    // Simplest working solution: `ref.invalidate(entryRangeProvider)` (invalidates all instances? No, only defaults if no arg. With arg it's specific)
    // We don't know the range here.

    // workaround: We will convert entryRangeProvider to a Notifier or just accept manual refresh.
    // But wait, the previous code didn't invalidate.
    // I'll add `ref.invalidate(entryRangeProvider)` but I can't pass args.
    // So the UI might not update immediately.
    // To resolve this properly:
    // I will change `entryRangeProvider` to watch a version/tick provider and I bump it here.
    ref.read(dataUpdateTriggerProvider.notifier).state++;

    return updatedEntry;
  };
});

final dataUpdateTriggerProvider = StateProvider<int>((ref) => 0);
