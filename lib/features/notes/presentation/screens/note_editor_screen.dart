import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:go_router/go_router.dart';
import '../providers/notes_provider.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final int? noteId;

  const NoteEditorScreen({super.key, this.noteId});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _focusNode = FocusNode();
  late QuillController _quillController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    if (widget.noteId != null) {
      final note = await ref.read(noteDetailProvider(widget.noteId!).future);
      _titleController.text = note.title;
      
      Document document;
      if (note.content.isNotEmpty) {
        try {
          final json = jsonDecode(note.content);
          document = Document.fromJson(json);
        } catch (e) {
          document = Document()..insert(0, note.plainText);
        }
      } else {
        document = Document();
      }
      
      _quillController = QuillController(
        document: document,
        selection: const TextSelection.collapsed(offset: 0),
      );
    } else {
      _quillController = QuillController.basic();
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _saveAndExit() async {
    final title = _titleController.text.trim();
    final content = jsonEncode(_quillController.document.toDelta().toJson());
    final plainText = _quillController.document.toPlainText();
    
    // Only save if there's actually content or a title
    if (title.isNotEmpty || plainText.trim().isNotEmpty) {
      await ref.read(notesProvider.notifier).saveNote(
        id: widget.noteId,
        title: title,
        content: content,
        plainText: plainText,
      );
    }
    
    if (mounted) context.pop();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quillController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _saveAndExit,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _saveAndExit,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: TextField(
              controller: _titleController,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintStyle: textTheme.headlineMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.3),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          
          QuillSimpleToolbar(
            controller: _quillController,
            configurations: const QuillSimpleToolbarConfigurations(
              multiRowsDisplay: false,
              showDividers: false,
              showFontFamily: false,
              showFontSize: false,
              showSearchButton: false,
              showIndent: false,
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: QuillEditor.basic(
                controller: _quillController,
                configurations: QuillEditorConfigurations(
                  placeholder: 'Start typing here...',
                  padding: EdgeInsets.zero,
                  expands: true,
                  scrollable: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
