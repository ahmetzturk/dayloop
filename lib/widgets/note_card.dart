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
    // Yazı renkleri temadan gelir: açık kartta koyu, koyu kartta açık yazı
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: AppTheme.noteColor(context, note.colorIndex),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            // stretch: yazısı kısa olan kart da sütunun tamamını kaplar
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                note.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  note.content,
                  overflow: TextOverflow.fade,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                formatRelativeDay(note.createdAt, DateTime.now()),
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
