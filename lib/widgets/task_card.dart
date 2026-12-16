import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';

// Görev kartı: kutucuk, saat, başlık ve hatırlatması açıksa zil simgesi.
// Bugün ve Görevler ekranları aynı kartı kullanır.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onChanged,
    this.onTap,
  });

  final Task task;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 16, 10),
          child: Row(
            children: [
              Checkbox(
                value: task.isDone,
                onChanged: (value) => onChanged(value ?? false),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatTime(task.dateTime),
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        // Tamamlanan görevin üstü çizilir ve soluklaşır
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isDone ? colors.onSurfaceVariant : null,
                      ),
                    ),
                  ],
                ),
              ),
              // Taslaktaki gibi: hatırlatması henüz gelmemiş görevde zil simgesi
              if (task.hasReminder &&
                  !task.isDone &&
                  task.reminderTime.isAfter(DateTime.now()))
                Tooltip(
                  message: S.of(context).reminderOn,
                  child: Icon(
                    Icons.notifications_none,
                    size: 22,
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
