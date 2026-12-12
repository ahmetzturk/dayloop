import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/screens/tasks/add_task_screen.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/utils/daily_summary.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';
import 'package:dayloop/widgets/screen_title.dart';
import 'package:dayloop/widgets/task_card.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  // Görevler SQLite'ta saklanır, bu liste ekranda gösterilen kopyasıdır
  List<Task> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    // Görevler başka bir ekranda (ör. Bugün) değişirse liste yenilenir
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
    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  Future<void> _openAddTask() async {
    final task = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );
    // Kullanıcı kaydetmeden geri döndüyse task boş gelir
    if (task == null) return;

    await DatabaseService.insertTask(task);
    await NotificationService.scheduleTaskReminder(task);
    await _loadTasks();
  }

  Future<void> _openEditTask(Task task) async {
    final edited = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => AddTaskScreen(task: task)),
    );
    if (edited == null) return;

    await DatabaseService.updateTask(edited);
    // Saat değişmiş olabilir, bildirim yeniden kurulur
    await NotificationService.scheduleTaskReminder(edited);
    await _loadTasks();
  }

  Future<void> _deleteTask(Task task) async {
    final s = S.of(context);
    setState(() {
      _tasks.remove(task);
    });
    await DatabaseService.deleteTask(task.id!);
    await NotificationService.cancel(task.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.deleted(task.title))));
  }

  Future<void> _toggleDone(Task task, bool isDone) async {
    setState(() {
      task.isDone = isDone;
    });
    await DatabaseService.updateTask(task);
    // Tamamlanan görevin bildirimi iptal olur, geri alınırsa tekrar kurulur
    await NotificationService.scheduleTaskReminder(task);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(s.tasks)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
          ? Center(child: Text(s.noTasks, textAlign: TextAlign.center))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                // Gün değişince araya gün başlığı konur (Bugün, Yarın, 5 Aralık…)
                final isNewDay =
                    index == 0 ||
                    !isSameDay(_tasks[index - 1].dateTime, task.dateTime);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isNewDay)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                        child: Text(
                          formatRelativeDay(task.dateTime, now),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    // Görev sola kaydırılınca silinir
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) => _deleteTask(task),
                        child: TaskCard(
                          task: task,
                          onChanged: (value) => _toggleDone(task, value),
                          // Göreve dokununca düzenleme ekranı açılır
                          onTap: () => _openEditTask(task),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tasks_add',
        onPressed: _openAddTask,
        tooltip: s.addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
