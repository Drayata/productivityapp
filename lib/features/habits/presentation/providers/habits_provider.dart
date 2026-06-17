import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../../core/database/app_database.dart';
import '../../../../main.dart';

/// Habit statistics model.
class HabitStats {
  final int currentStreak;
  final int longestStreak;
  final int totalCompletions;
  final int successRate;

  const HabitStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletions,
    required this.successRate,
  });
}

/// Provider for the list of all habits.
final habitsListProvider =
    AsyncNotifierProvider<HabitsListNotifier, List<Habit>>(
        HabitsListNotifier.new);

class HabitsListNotifier extends AsyncNotifier<List<Habit>> {
  @override
  Future<List<Habit>> build() async {
    final db = ref.watch(databaseProvider);
    return db.getAllHabits();
  }

  Future<void> toggleHabit(int habitId, DateTime date) async {
    final db = ref.read(databaseProvider);
    final entries = await db.getHabitEntriesForDate(habitId, date);

    if (entries.isNotEmpty) {
      // Undo - remove entries for today
      await db.deleteHabitEntriesForDate(habitId, date);
    } else {
      // Complete - add entry
      await db.insertHabitEntry(HabitEntriesCompanion.insert(
        habitId: habitId,
        date: date,
        value: const Value(1),
      ));
    }

    ref.invalidateSelf();
    ref.invalidate(todayEntriesProvider);
  }
}

/// Provider for today's entries across all habits.
final todayEntriesProvider = FutureProvider<List<HabitEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getAllEntriesForDate(DateTime.now());
});

/// Provider for a single habit's detail.
final habitDetailProvider =
    FutureProvider.family<Habit, int>((ref, habitId) {
  final db = ref.watch(databaseProvider);
  return db.getHabitById(habitId);
});

/// Provider for habit statistics.
final habitStatsProvider =
    FutureProvider.family<HabitStats, int>((ref, habitId) async {
  final db = ref.watch(databaseProvider);

  // Calculate streak
  final streak = await db.calculateStreak(habitId);

  // Get all entries for this habit
  final habit = await db.getHabitById(habitId);
  final allEntries = await db.getHabitEntriesInRange(
    habitId,
    habit.startDate,
    DateTime.now().add(const Duration(days: 1)),
  );

  final totalCompletions = allEntries.length;

  // Calculate success rate
  final daysSinceStart =
      DateTime.now().difference(habit.startDate).inDays + 1;
  final uniqueDays = allEntries
      .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
      .toSet()
      .length;
  final successRate =
      daysSinceStart > 0 ? ((uniqueDays / daysSinceStart) * 100).round() : 0;

  return HabitStats(
    currentStreak: streak,
    longestStreak: streak, // Simplified — would need full calculation
    totalCompletions: totalCompletions,
    successRate: successRate.clamp(0, 100),
  );
});

/// Provider for habit completion map (for calendar).
final habitCompletionMapProvider = FutureProvider.family<Map<DateTime, int>,
    ({int habitId, DateTime start, DateTime end})>((ref, params) {
  final db = ref.watch(databaseProvider);
  return db.getHabitCompletionMap(params.habitId, params.start, params.end);
});
