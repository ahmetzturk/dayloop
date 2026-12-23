import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/theme/app_theme.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';

// Görev kartı: solda renkli şerit, kutucuk, saat, başlık ve hatırlatması
// açıksa zil simgesi. Saati geçen görev turuncu görünür.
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
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final isLate = !task.isDone && task.dateTime.isBefore(now);

    // Şeridin rengi görevin durumunu gösterir
    Color stripeColor = colors.primary;
    if (task.isDone) stripeColor = colors.outlineVariant;
    if (isLate) stripeColor = AppTheme.overdueColor(context);

    return Card(
      // Şerit, kartın yuvarlak köşelerinden taşmasın
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: stripeColor, width: 5)),
          ),
          padding: const EdgeInsets.fromLTRB(4, 10, 16, 10),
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
                      isLate
                          ? '${formatTime(task.dateTime)} · ${s.overdue}'
                          : formatTime(task.dateTime),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isLate ? FontWeight.bold : null,
                        color: isLate
                            ? AppTheme.overdueColor(context)
                            : colors.onSurfaceVariant,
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
                  task.reminderTime.isAfter(now))
                Tooltip(
                  message: s.reminderOn,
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
