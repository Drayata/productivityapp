import 'package:drift/drift.dart';

/// Habits table definition for Drift.
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('check_circle'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF4F46E5))();
  TextColumn get frequency =>
      text().withDefault(const Constant('daily'))(); // daily|weekly|monthly|custom
  TextColumn get frequencyData =>
      text().withDefault(const Constant(''))(); // JSON for custom days
  TextColumn get targetType =>
      text().withDefault(const Constant('once'))(); // once|multiple|numeric
  IntColumn get targetValue => integer().withDefault(const Constant(1))();
  TextColumn get reminderTime => text().nullable()();
  DateTimeColumn get startDate =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get tags => text().withDefault(const Constant(''))(); // comma-separated
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
