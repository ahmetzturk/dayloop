import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/screens/tasks/add_task_screen.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/theme/app_theme.dart';
import 'package:dayloop/utils/daily_summary.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';
import 'package:dayloop/widgets/screen_title.dart';
import 'package:dayloop/widgets/task_card.dart';

// Uygulama açılınca görünen ana ekran: günün özeti, ilerleme ve bugünün görevleri
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<Task> _todayTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    // Görevler ekranında bir değişiklik olunca bu ekran da yenilenir
    DatabaseService.tasksChanged.addListener(_loadTasks);
  }

  @override
  void dispose() {
    DatabaseService.tasksChanged.removeListener(_loadTasks);
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final tasks = await DatabaseService.getTasks();
    if (!mounted) return;
    final now = DateTime.now();
    setState(() {
      _todayTasks = tasks
          .where((task) => isSameDay(task.dateTime, now))
          .toList();
      _isLoading = false;
    });
  }

  Future<void> _toggleDone(Task task, bool isDone) async {
    setState(() {
      task.isDone = isDone;
    });
    await DatabaseService.updateTask(task);
    await NotificationService.scheduleTaskReminder(task);
  }

  // Bugün ekranından da görev eklenebilir (taslaktaki + düğmesi)
  Future<void> _openAddTask() async {
    final task = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );
    if (task == null) return;
    await DatabaseService.insertTask(task);
    await NotificationService.scheduleTaskReminder(task);
  }

  Future<void> _openEditTask(Task task) async {
    final edited = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => AddTaskScreen(task: task)),
    );
    if (edited == null) return;
    await DatabaseService.updateTask(edited);
    await NotificationService.scheduleTaskReminder(edited);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final doneCount = _todayTasks.where((task) => task.isDone).length;
    // Saati henüz gelmemiş ilk görev özet kartında "sıradaki" olarak gösterilir
    final upcoming = _todayTasks.where(
      (task) => !task.isDone && task.dateTime.isAfter(now),
    );

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 84,
        title: ScreenTitle(
          s.today,
          overline: s.greeting(now.hour),
          subtitle: formatDate(now),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                // Günün özeti: taslaktaki mor kart
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: AppTheme.accent,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          // Flexible: büyük yazıda satıra sığmazsa alta geçer
                          Flexible(
                            child: Text(
                              s.daySummary,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        buildDailySummary(_todayTasks, now),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                      if (upcoming.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            s.nextTask(
                              formatTime(upcoming.first.dateTime),
                              upcoming.first.title,
                            ),
                            style: const TextStyle(
                              color: Color(0xFFE0E7FF),
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_todayTasks.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        s.progress,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      const Spacer(),
                      Text(
                        '$doneCount / ${_todayTasks.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: doneCount / _todayTasks.length,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
                const SizedBox(height: 22),
                Text(
                  s.todaysTasks,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                if (_todayTasks.isEmpty)
                  Text(
                    s.noTasksToday,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                for (final task in _todayTasks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskCard(
                      task: task,
                      onChanged: (value) => _toggleDone(task, value),
                      onTap: () => _openEditTask(task),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'today_add',
        onPressed: _openAddTask,
        tooltip: s.addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
