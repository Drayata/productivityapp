import 'package:drift/drift.dart';

/// Habit entries table — tracks daily completions for habits.
class HabitEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId => integer()();
  DateTimeColumn get date => dateTime()();
  IntColumn get value => integer().withDefault(const Constant(1))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
