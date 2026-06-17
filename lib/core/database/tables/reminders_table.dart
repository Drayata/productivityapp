import 'package:drift/drift.dart';

/// Reminders table — stores user reminders with notification scheduling.
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get reminderTime => dateTime()();
  TextColumn get repeatFrequency =>
      text().withDefault(const Constant('none'))(); // none|daily|weekly|monthly
  TextColumn get notificationSound =>
      text().withDefault(const Constant('default'))();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isSnoozed =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get snoozedUntil => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
