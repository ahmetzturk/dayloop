import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/screens/tasks/add_task_screen.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/utils/date_format.dart';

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
    setState(() {
      _tasks.remove(task);
    });
    await DatabaseService.deleteTask(task.id!);
    await NotificationService.cancel(task.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('"${task.title}" silindi')));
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
    return Scaffold(
      appBar: AppBar(title: const Text('Görevler')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
          ? const Center(
              child: Text(
                'Henüz görev yok.\nEklemek için + düğmesine bas.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                // Görev sola kaydırılınca silinir
                return Dismissible(
                  key: ValueKey(task.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) => _deleteTask(task),
                  child: ListTile(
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
                    subtitle: Text(
                      '${formatDate(task.dateTime)} · ${formatTime(task.dateTime)}',
                    ),
                    // Göreve dokununca düzenleme ekranı açılır
                    onTap: () => _openEditTask(task),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTask,
        tooltip: 'Görev ekle',
        child: const Icon(Icons.add),
      ),
    );
  }
}
