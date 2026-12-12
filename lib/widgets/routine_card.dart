import 'package:flutter/material.dart';

import 'package:dayloop/models/routine.dart';
import 'package:dayloop/utils/strings.dart';

// Rutin kartı: simge, ad, saat, ilerleme ve bugün işaretlenen adımlar
class RoutineCard extends StatelessWidget {
  const RoutineCard({
    super.key,
    required this.routine,
    required this.onStepChanged,
    this.onTap,
  });

  // Rutinlerde seçilebilen simgeler ve renkleri (Routine.iconIndex)
  static const icons = [
    Icons.wb_sunny_outlined,
    Icons.menu_book_outlined,
    Icons.fitness_center,
    Icons.nightlight_outlined,
  ];
  static const iconColors = [
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFF16A34A),
    Color(0xFF6366F1),
  ];

  final Routine routine;
  final void Function(RoutineStep step, bool isDone) onStepChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final done = routine.doneCount(today);
    final total = routine.steps.length;
    final iconColor = iconColors[routine.iconIndex % iconColors.length];
    // Sıradaki adım: işaretlenmemiş ilk adım
    final next = routine.steps.where((step) => !step.isDoneOn(today));
    final nextStep = next.isEmpty ? null : next.first;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst kısım: dokununca rutin düzenlenir
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: iconColor.withValues(alpha: 0.15),
                    child: Icon(
                      icons[routine.iconIndex % icons.length],
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          routine.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          routine.time == null
                              ? s.everyDay
                              : '${s.everyDay} · ${routine.time}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$done / $total',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 4),
            for (final step in routine.steps)
              Row(
                children: [
                  Checkbox(
                    value: step.isDoneOn(today),
                    onChanged: (value) => onStepChanged(step, value ?? false),
                  ),
                  Expanded(
                    child: Text(
                      step.text,
                      style: TextStyle(
                        decoration: step.isDoneOn(today)
                            ? TextDecoration.lineThrough
                            : null,
                        color: step.isDoneOn(today)
                            ? colors.onSurfaceVariant
                            : null,
                      ),
                    ),
                  ),
                  if (step == nextStep)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        s.nextStep,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                ],
              ),
            if (total > 0 && done == total)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 12),
                child: Text(
                  '✓ ${s.routineDone}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
