import 'package:drift/drift.dart';

/// Focus sessions table — stores Pomodoro session history.
class FocusSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get focusDuration => integer().withDefault(const Constant(25))();
  IntColumn get shortBreak => integer().withDefault(const Constant(5))();
  IntColumn get longBreak => integer().withDefault(const Constant(15))();
  IntColumn get totalCycles => integer().withDefault(const Constant(4))();
  IntColumn get completedCycles => integer().withDefault(const Constant(0))();
  IntColumn get totalFocusSeconds =>
      integer().withDefault(const Constant(0))();
  TextColumn get status =>
      text().withDefault(const Constant('completed'))(); // completed|cancelled|in_progress
  TextColumn get label => text().withDefault(const Constant(''))();
  DateTimeColumn get startedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();
}
