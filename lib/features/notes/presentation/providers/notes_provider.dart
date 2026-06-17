import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../main.dart';

final notesListProvider = StreamProvider<List<Note>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllNotes();
});

final noteDetailProvider = FutureProvider.family<Note, int>((ref, id) {
  final db = ref.watch(databaseProvider);
  return db.getNoteById(id);
});

class NotesNotifier extends StateNotifier<void> {
  final Ref _ref;

  NotesNotifier(this._ref) : super(null);

  Future<int> saveNote({
    int? id,
    required String title,
    required String content, // JSON Delta
    required String plainText,
  }) async {
    final db = _ref.read(databaseProvider);
    
    if (id != null) {
      final existing = await db.getNoteById(id);
      await db.updateNote(existing.copyWith(
        title: title.isEmpty ? 'Untitled' : title,
        content: content,
        plainText: plainText,
        updatedAt: DateTime.now(),
      ));
      return id;
    } else {
      return await db.insertNote(NotesCompanion.insert(
        title: title.isEmpty ? 'Untitled' : title,
        content: drift.Value(content),
        plainText: drift.Value(plainText),
      ));
    }
  }

  Future<void> togglePin(Note note) async {
    final db = _ref.read(databaseProvider);
    await db.updateNote(note.copyWith(
      isPinned: !note.isPinned,
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> archiveNote(Note note) async {
    final db = _ref.read(databaseProvider);
    await db.updateNote(note.copyWith(
      isArchived: true,
      updatedAt: DateTime.now(),
    ));
  }
}

final notesProvider = StateNotifierProvider<NotesNotifier, void>((ref) {
  return NotesNotifier(ref);
});
