import 'package:flutter/material.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/screens/notes/add_note_screen.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/utils/strings.dart';
import 'package:dayloop/widgets/empty_state.dart';
import 'package:dayloop/widgets/note_card.dart';
import 'package:dayloop/widgets/screen_title.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  // Notlar SQLite'ta saklanır, bu liste ekranda gösterilen kopyasıdır
  List<Note> _notes = [];
  bool _isLoading = true;
  // Arama kutusuna yazılan metin
  String _query = '';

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

  // Başlığında ya da içeriğinde aranan metin geçen notlar
  List<Note> get _filteredNotes {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _notes;
    return _notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(query) ||
              note.content.toLowerCase().contains(query),
        )
        .toList();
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

  // Nota dokununca aynı form dolu olarak açılır
  Future<void> _openEditNote(Note note) async {
    final edited = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => AddNoteScreen(note: note)),
    );
    if (edited == null) return;

    await DatabaseService.updateNote(edited);
    await _loadNotes();
  }

  Future<void> _deleteNote(Note note) async {
    final s = S.of(context);
    setState(() {
      _notes.remove(note);
    });
    await DatabaseService.deleteNote(note.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.deleted(note.title))));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final notes = _filteredNotes;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(s.notes)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? EmptyState(icon: Icons.description_outlined, text: s.noNotes)
          : Column(
              children: [
                // Taslaktaki arama kutusu
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: s.searchNotes,
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _query = value;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: notes.isEmpty
                      ? EmptyState(
                          icon: Icons.search_off,
                          text: s.noMatchingNotes,
                        )
                      // Notlar iki sütunlu renkli kartlar halinde
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 1.05,
                              ),
                          itemCount: notes.length,
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            // Not sola kaydırılınca silinir
                            return Dismissible(
                              key: ValueKey(note.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (direction) => _deleteNote(note),
                              child: NoteCard(
                                note: note,
                                onTap: () => _openEditNote(note),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'notes_add',
        onPressed: _openAddNote,
        tooltip: s.addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}
