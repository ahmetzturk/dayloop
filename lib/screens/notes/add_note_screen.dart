import 'package:flutter/material.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/theme/app_theme.dart';
import 'package:dayloop/utils/strings.dart';

// Hem yeni not eklemek hem de var olan notu düzenlemek için kullanılır.
// note verilirse form o notun bilgileriyle dolu açılır.
class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key, this.note});

  final Note? note;

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  int _colorIndex = 0;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    if (note != null) {
      _titleController.text = note.title;
      _contentController.text = note.content;
      _colorIndex = note.colorIndex;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final note = Note(
      // Düzenlemede id ve eklenme tarihi aynı kalır
      id: widget.note?.id,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      colorIndex: _colorIndex,
      createdAt: widget.note?.createdAt ?? DateTime.now(),
    );
    // Not, bu ekranı açan Notlar ekranına geri gönderilir
    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? s.editNote : s.newNote,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: s.title),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return s.titleRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contentController,
              decoration: InputDecoration(labelText: s.content),
              maxLines: 6,
            ),
            const SizedBox(height: 16),
            Text(s.color, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            // Renk seçimi: dokunulan daire seçilir
            Row(
              children: [
                for (var i = 0; i < AppTheme.noteColors.length; i++)
                  GestureDetector(
                    key: ValueKey('color_$i'),
                    onTap: () {
                      setState(() {
                        _colorIndex = i;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.noteColor(context, i),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == _colorIndex
                              ? colors.primary
                              : colors.outlineVariant,
                          width: i == _colorIndex ? 3 : 1,
                        ),
                      ),
                      child: i == _colorIndex
                          ? Icon(Icons.check, color: colors.primary)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(s.save)),
          ],
        ),
      ),
    );
  }
}
