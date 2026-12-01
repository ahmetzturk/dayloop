import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/utils/daily_summary.dart';
import 'package:dayloop/utils/date_format.dart';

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

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final doneCount = _todayTasks.where((task) => task.isDone).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Bugün')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  formatDate(now),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                // Günün özeti ve ilerleme çubuğu
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          buildDailySummary(_todayTasks, now),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (_todayTasks.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: doneCount / _todayTasks.length,
                          ),
                          const SizedBox(height: 4),
                          Text('$doneCount / ${_todayTasks.length}'),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Bugünün görevleri',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final task in _todayTasks)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Checkbox(
                      value: task.isDone,
                      onChanged: (value) => _toggleDone(task, value ?? false),
                    ),
                    title: Text(
                      task.title,
                      style: task.isDone
                          ? const TextStyle(
                              decoration: TextDecoration.lineThrough,
                            )
                          : null,
                    ),
                    subtitle: Text(formatTime(task.dateTime)),
                  ),
              ],
            ),
    );
  }
}
