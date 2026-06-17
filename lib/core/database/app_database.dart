import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/habits_table.dart';
import 'tables/habit_entries_table.dart';
import 'tables/focus_sessions_table.dart';
import 'tables/reminders_table.dart';
import 'tables/notes_table.dart';
import 'tables/note_categories_table.dart';
import 'tables/habit_categories_table.dart';
import 'tables/app_settings_table.dart';

part 'app_database.g.dart';

/// The main Drift database for Momentum.
/// Includes all tables and provides typed query access.
@DriftDatabase(tables: [
  Habits,
  HabitEntries,
  FocusSessions,
  Reminders,
  Notes,
  NoteCategories,
  HabitCategories,
  AppSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return DriftDatabase.of('momentum.db');
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        // Seed default habit categories
        await _seedHabitCategories();
        // Seed default note categories
        await _seedNoteCategories();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future migrations here
      },
    );
  }

  Future<void> _seedHabitCategories() async {
    final categories = [
      HabitCategoriesCompanion.insert(
        name: 'Health',
        color: const Value(0xFF10B981),
        icon: const Value('favorite'),
        sortOrder: const Value(0),
      ),
      HabitCategoriesCompanion.insert(
        name: 'Fitness',
        color: const Value(0xFFEF4444),
        icon: const Value('fitness_center'),
        sortOrder: const Value(1),
      ),
      HabitCategoriesCompanion.insert(
        name: 'Learning',
        color: const Value(0xFF3B82F6),
        icon: const Value('school'),
        sortOrder: const Value(2),
      ),
      HabitCategoriesCompanion.insert(
        name: 'Mindfulness',
        color: const Value(0xFF8B5CF6),
        icon: const Value('self_improvement'),
        sortOrder: const Value(3),
      ),
      HabitCategoriesCompanion.insert(
        name: 'Productivity',
        color: const Value(0xFFF59E0B),
        icon: const Value('trending_up'),
        sortOrder: const Value(4),
      ),
      HabitCategoriesCompanion.insert(
        name: 'Social',
        color: const Value(0xFFEC4899),
        icon: const Value('people'),
        sortOrder: const Value(5),
      ),
    ];

    for (final cat in categories) {
      await into(habitCategories).insert(cat);
    }
  }

  Future<void> _seedNoteCategories() async {
    final categories = [
      NoteCategoriesCompanion.insert(
        name: 'Personal',
        color: const Value(0xFF4F46E5),
        sortOrder: const Value(0),
      ),
      NoteCategoriesCompanion.insert(
        name: 'Work',
        color: const Value(0xFFF59E0B),
        sortOrder: const Value(1),
      ),
      NoteCategoriesCompanion.insert(
        name: 'Ideas',
        color: const Value(0xFF10B981),
        sortOrder: const Value(2),
      ),
      NoteCategoriesCompanion.insert(
        name: 'Tasks',
        color: const Value(0xFFEF4444),
        sortOrder: const Value(3),
      ),
    ];

    for (final cat in categories) {
      await into(noteCategories).insert(cat);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // HABITS QUERIES
  // ═══════════════════════════════════════════════════════════════════════

  /// Get all non-archived habits ordered by sort order.
  Future<List<Habit>> getAllHabits() {
    return (select(habits)
          ..where((h) => h.isArchived.equals(false))
          ..orderBy([(h) => OrderingTerm.asc(h.sortOrder)]))
        .get();
  }

  /// Get a single habit by ID.
  Future<Habit> getHabitById(int id) {
    return (select(habits)..where((h) => h.id.equals(id))).getSingle();
  }

  /// Watch all non-archived habits.
  Stream<List<Habit>> watchAllHabits() {
    return (select(habits)
          ..where((h) => h.isArchived.equals(false))
          ..orderBy([(h) => OrderingTerm.asc(h.sortOrder)]))
        .watch();
  }

  /// Insert a new habit.
  Future<int> insertHabit(HabitsCompanion habit) {
    return into(habits).insert(habit);
  }

  /// Update an existing habit.
  Future<bool> updateHabit(Habit habit) {
    return update(habits).replace(habit);
  }

  /// Delete a habit and its entries.
  Future<void> deleteHabit(int habitId) async {
    await (delete(habitEntries)..where((e) => e.habitId.equals(habitId))).go();
    await (delete(habits)..where((h) => h.id.equals(habitId))).go();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // HABIT ENTRIES QUERIES
  // ═══════════════════════════════════════════════════════════════════════

  /// Get entries for a habit on a specific date.
  Future<List<HabitEntry>> getHabitEntriesForDate(
      int habitId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (select(habitEntries)
          ..where((e) =>
              e.habitId.equals(habitId) &
              e.date.isBiggerOrEqualValue(startOfDay) &
              e.date.isSmallerThanValue(endOfDay)))
        .get();
  }

  /// Get all entries for a habit in a date range.
  Future<List<HabitEntry>> getHabitEntriesInRange(
      int habitId, DateTime start, DateTime end) {
    return (select(habitEntries)
          ..where((e) =>
              e.habitId.equals(habitId) &
              e.date.isBiggerOrEqualValue(start) &
              e.date.isSmallerThanValue(end))
          ..orderBy([(e) => OrderingTerm.desc(e.date)]))
        .get();
  }

  /// Watch entries for a habit on a specific date.
  Stream<List<HabitEntry>> watchHabitEntriesForDate(
      int habitId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (select(habitEntries)
          ..where((e) =>
              e.habitId.equals(habitId) &
              e.date.isBiggerOrEqualValue(startOfDay) &
              e.date.isSmallerThanValue(endOfDay)))
        .watch();
  }

  /// Get all entries for all habits on a date.
  Future<List<HabitEntry>> getAllEntriesForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (select(habitEntries)
          ..where((e) =>
              e.date.isBiggerOrEqualValue(startOfDay) &
              e.date.isSmallerThanValue(endOfDay)))
        .get();
  }

  /// Watch all entries for all habits on a date.
  Stream<List<HabitEntry>> watchAllEntriesForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (select(habitEntries)
          ..where((e) =>
              e.date.isBiggerOrEqualValue(startOfDay) &
              e.date.isSmallerThanValue(endOfDay)))
        .watch();
  }

  /// Insert a habit entry.
  Future<int> insertHabitEntry(HabitEntriesCompanion entry) {
    return into(habitEntries).insert(entry);
  }

  /// Delete habit entries for a habit on a specific date.
  Future<int> deleteHabitEntriesForDate(int habitId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (delete(habitEntries)
          ..where((e) =>
              e.habitId.equals(habitId) &
              e.date.isBiggerOrEqualValue(startOfDay) &
              e.date.isSmallerThanValue(endOfDay)))
        .go();
  }

  /// Get count of entries grouped by date for a habit (for calendar view).
  Future<Map<DateTime, int>> getHabitCompletionMap(
      int habitId, DateTime start, DateTime end) async {
    final entries = await getHabitEntriesInRange(habitId, start, end);
    final map = <DateTime, int>{};
    for (final entry in entries) {
      final dateKey =
          DateTime(entry.date.year, entry.date.month, entry.date.day);
      map[dateKey] = (map[dateKey] ?? 0) + entry.value;
    }
    return map;
  }

  /// Calculate current streak for a habit.
  Future<int> calculateStreak(int habitId) async {
    final today = DateTime.now();
    int streak = 0;
    DateTime checkDate = DateTime(today.year, today.month, today.day);

    while (true) {
      final entries = await getHabitEntriesForDate(habitId, checkDate);
      if (entries.isEmpty) {
        // If today has no entry, start checking from yesterday
        if (streak == 0 && checkDate == DateTime(today.year, today.month, today.day)) {
          checkDate = checkDate.subtract(const Duration(days: 1));
          continue;
        }
        break;
      }
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  // ═══════════════════════════════════════════════════════════════════════
  // FOCUS SESSIONS QUERIES
  // ═══════════════════════════════════════════════════════════════════════

  /// Insert a focus session.
  Future<int> insertFocusSession(FocusSessionsCompanion session) {
    return into(focusSessions).insert(session);
  }

  /// Update a focus session.
  Future<bool> updateFocusSession(FocusSession session) {
    return update(focusSessions).replace(session);
  }

  /// Get all focus sessions ordered by start time.
  Future<List<FocusSession>> getAllFocusSessions() {
    return (select(focusSessions)
          ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
        .get();
  }

  /// Watch today's focus sessions.
  Stream<List<FocusSession>> watchTodaysFocusSessions() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (select(focusSessions)
          ..where((s) =>
              s.startedAt.isBiggerOrEqualValue(startOfDay) &
              s.startedAt.isSmallerThanValue(endOfDay))
          ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
        .watch();
  }

  /// Get total focus seconds for today.
  Future<int> getTodayFocusSeconds() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final sessions = await (select(focusSessions)
          ..where((s) =>
              s.startedAt.isBiggerOrEqualValue(startOfDay) &
              s.startedAt.isSmallerThanValue(endOfDay) &
              s.status.equals('completed')))
        .get();
    return sessions.fold(0, (sum, s) => sum + s.totalFocusSeconds);
  }

  /// Get focus sessions in a date range.
  Future<List<FocusSession>> getFocusSessionsInRange(
      DateTime start, DateTime end) {
    return (select(focusSessions)
          ..where((s) =>
              s.startedAt.isBiggerOrEqualValue(start) &
              s.startedAt.isSmallerThanValue(end))
          ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
        .get();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // REMINDERS QUERIES
  // ═══════════════════════════════════════════════════════════════════════

  /// Get all non-completed reminders.
  Future<List<Reminder>> getActiveReminders() {
    return (select(reminders)
          ..where((r) => r.isCompleted.equals(false))
          ..orderBy([(r) => OrderingTerm.asc(r.reminderTime)]))
        .get();
  }

  /// Watch active reminders.
  Stream<List<Reminder>> watchActiveReminders() {
    return (select(reminders)
          ..where((r) => r.isCompleted.equals(false))
          ..orderBy([(r) => OrderingTerm.asc(r.reminderTime)]))
        .watch();
  }

  /// Get upcoming reminders (within next 24 hours).
  Future<List<Reminder>> getUpcomingReminders() {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(hours: 24));
    return (select(reminders)
          ..where((r) =>
              r.isCompleted.equals(false) &
              r.reminderTime.isBiggerOrEqualValue(now) &
              r.reminderTime.isSmallerThanValue(tomorrow))
          ..orderBy([(r) => OrderingTerm.asc(r.reminderTime)]))
        .get();
  }

  /// Insert a reminder.
  Future<int> insertReminder(RemindersCompanion reminder) {
    return into(reminders).insert(reminder);
  }

  /// Update a reminder.
  Future<bool> updateReminder(Reminder reminder) {
    return update(reminders).replace(reminder);
  }

  /// Delete a reminder.
  Future<int> deleteReminder(int id) {
    return (delete(reminders)..where((r) => r.id.equals(id))).go();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // NOTES QUERIES
  // ═══════════════════════════════════════════════════════════════════════

  /// Get all non-archived notes, pinned first, then by updated_at.
  Future<List<Note>> getAllNotes() {
    return (select(notes)
          ..where((n) => n.isArchived.equals(false))
          ..orderBy([
            (n) => OrderingTerm.desc(n.isPinned),
            (n) => OrderingTerm.desc(n.updatedAt),
          ]))
        .get();
  }

  /// Watch all non-archived notes.
  Stream<List<Note>> watchAllNotes() {
    return (select(notes)
          ..where((n) => n.isArchived.equals(false))
          ..orderBy([
            (n) => OrderingTerm.desc(n.isPinned),
            (n) => OrderingTerm.desc(n.updatedAt),
          ]))
        .watch();
  }

  /// Search notes by plain text.
  Future<List<Note>> searchNotes(String query) {
    return (select(notes)
          ..where((n) =>
              n.isArchived.equals(false) &
              (n.title.like('%$query%') | n.plainText.like('%$query%')))
          ..orderBy([
            (n) => OrderingTerm.desc(n.isPinned),
            (n) => OrderingTerm.desc(n.updatedAt),
          ]))
        .get();
  }

  /// Get a single note by ID.
  Future<Note> getNoteById(int id) {
    return (select(notes)..where((n) => n.id.equals(id))).getSingle();
  }

  /// Insert a note.
  Future<int> insertNote(NotesCompanion note) {
    return into(notes).insert(note);
  }

  /// Update a note.
  Future<bool> updateNote(Note note) {
    return update(notes).replace(note);
  }

  /// Delete a note.
  Future<int> deleteNote(int id) {
    return (delete(notes)..where((n) => n.id.equals(id))).go();
  }

  /// Get recent notes (last 5).
  Future<List<Note>> getRecentNotes({int limit = 5}) {
    return (select(notes)
          ..where((n) => n.isArchived.equals(false))
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)])
          ..limit(limit))
        .get();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // CATEGORIES QUERIES
  // ═══════════════════════════════════════════════════════════════════════

  /// Get all habit categories.
  Future<List<HabitCategory>> getAllHabitCategories() {
    return (select(habitCategories)
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
        .get();
  }

  /// Get all note categories.
  Future<List<NoteCategory>> getAllNoteCategories() {
    return (select(noteCategories)
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
        .get();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // SETTINGS QUERIES
  // ═══════════════════════════════════════════════════════════════════════

  /// Get a setting value by key.
  Future<String?> getSetting(String key) async {
    final result = await (select(appSettings)
          ..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return result?.value;
  }

  /// Set a setting value.
  Future<void> setSetting(String key, String value) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }
}
