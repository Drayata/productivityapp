import 'package:drift/drift.dart';

/// Notes table — stores rich-text notes with search support.
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get content =>
      text().withDefault(const Constant(''))(); // JSON - Quill Delta
  TextColumn get plainText =>
      text().withDefault(const Constant(''))(); // For search
  TextColumn get category => text().withDefault(const Constant(''))();
  BoolColumn get isPinned =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isChecklist =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
