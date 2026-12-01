import 'package:flutter/material.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/screens/notes/add_note_screen.dart';
import 'package:dayloop/services/database_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  // Notlar SQLite'ta saklanır, bu liste ekranda gösterilen kopyasıdır
  List<Note> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await DatabaseService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _isLoading = false;
    });
  }

  Future<void> _openAddNote() async {
    final note = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const AddNoteScreen()),
    );
    // Kullanıcı kaydetmeden geri döndüyse note boş gelir
    if (note == null) return;

    await DatabaseService.insertNote(note);
    await _loadNotes();
  }

  Future<void> _deleteNote(Note note) async {
    setState(() {
      _notes.remove(note);
    });
    await DatabaseService.deleteNote(note.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('"${note.title}" silindi')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notlar')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? const Center(
              child: Text(
                'Henüz not yok.\nEklemek için + düğmesine bas.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                // Not sola kaydırılınca silinir
                return Dismissible(
                  key: ValueKey(note.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) => _deleteNote(note),
                  child: ListTile(
                    leading: const Icon(Icons.sticky_note_2_outlined),
                    title: Text(note.title),
                    // Uzun içeriğin sadece ilk iki satırı görünür
                    subtitle: note.content.isEmpty
                        ? null
                        : Text(
                            note.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddNote,
        tooltip: 'Not ekle',
        child: const Icon(Icons.add),
      ),
    );
  }
}
