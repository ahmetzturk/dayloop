import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/screens/tasks/add_task_screen.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/theme/app_theme.dart';
import 'package:dayloop/utils/daily_summary.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';
import 'package:dayloop/widgets/empty_state.dart';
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

  // Günün özeti: mor kart, solda özet cümlesi, sağda ilerleme halkası
  Widget _buildSummaryCard(DateTime now) {
    final s = S.of(context);
    // Saati henüz gelmemiş ilk görev kartta "sıradaki" olarak gösterilir
    final upcoming = _todayTasks.where(
      (task) => !task.isDone && task.dateTime.isAfter(now),
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.summaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.daySummary,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  buildDailySummary(_todayTasks, now),
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                if (upcoming.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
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
            const SizedBox(width: 14),
            _buildProgressRing(),
          ],
        ],
      ),
    );
  }

  // Tamamlanan görevlerin oranını gösteren halka, ortasında ör. "2/5" yazar
  Widget _buildProgressRing() {
    final doneCount = _todayTasks.where((task) => task.isDone).length;
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: doneCount / _todayTasks.length,
            strokeWidth: 8,
            strokeCap: StrokeCap.round,
            color: AppTheme.accent,
            backgroundColor: Colors.white24,
            semanticsLabel: S.of(context).progress,
          ),
          // FittedBox: yazı büyükse halkanın içine sığacak kadar küçülür
          Padding(
            padding: const EdgeInsets.all(16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$doneCount/${_todayTasks.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final now = DateTime.now();
    // Yapılacaklar üstte, tamamlananlar altta gösterilir
    final sortedTasks = [
      ..._todayTasks.where((task) => !task.isDone),
      ..._todayTasks.where((task) => task.isDone),
    ];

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
                _buildSummaryCard(now),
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
                  EmptyState(
                    icon: Icons.wb_sunny_outlined,
                    text: s.noTasksToday,
                  ),
                for (final task in sortedTasks)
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
