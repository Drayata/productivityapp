import 'package:drift/drift.dart';

/// Note categories table.
class NoteCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  IntColumn get color => integer().withDefault(const Constant(0xFF4F46E5))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}
