import 'package:flutter/material.dart';

import 'package:dayloop/models/note.dart';
import 'package:dayloop/theme/app_theme.dart';
import 'package:dayloop/utils/date_format.dart';

// Renkli not kartı: başlık, içeriğin ilk satırları ve eklendiği gün
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, this.onTap});

  final Note note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Kartlar açık renkli olduğu için yazılar koyu temada da koyu kalır
    const dark = Color(0xFF1F2333);
    const muted = Color(0xFF4A5068);
    return Material(
      color: AppTheme.noteColors[note.colorIndex % AppTheme.noteColors.length],
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  note.content,
                  overflow: TextOverflow.fade,
                  style: const TextStyle(fontSize: 13, color: muted),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                formatRelativeDay(note.createdAt, DateTime.now()),
                style: const TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
