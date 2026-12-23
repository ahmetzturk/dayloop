import 'package:flutter/material.dart';

import 'package:dayloop/models/routine.dart';
import 'package:dayloop/screens/routines/add_routine_screen.dart';
import 'package:dayloop/services/database_service.dart';
import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/utils/strings.dart';
import 'package:dayloop/widgets/empty_state.dart';
import 'package:dayloop/widgets/routine_card.dart';
import 'package:dayloop/widgets/screen_title.dart';

class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  // Rutinler SQLite'ta saklanır, bu liste ekranda gösterilen kopyasıdır
  List<Routine> _routines = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRoutines();
  }

  Future<void> _loadRoutines() async {
    final routines = await DatabaseService.getRoutines();
    if (!mounted) return;
    setState(() {
      _routines = routines;
      _isLoading = false;
    });
  }

  Future<void> _openAddRoutine() async {
    final routine = await Navigator.push<Routine>(
      context,
      MaterialPageRoute(builder: (context) => const AddRoutineScreen()),
    );
    if (routine == null) return;

    await DatabaseService.insertRoutine(routine);
    await NotificationService.scheduleRoutineReminder(routine);
    await _loadRoutines();
  }

  Future<void> _openEditRoutine(Routine routine) async {
    final edited = await Navigator.push<Routine>(
      context,
      MaterialPageRoute(
        builder: (context) => AddRoutineScreen(routine: routine),
      ),
    );
    if (edited == null) return;

    await DatabaseService.updateRoutine(edited);
    // Saat değişmiş olabilir, bildirim yeniden kurulur
    await NotificationService.scheduleRoutineReminder(edited);
    await _loadRoutines();
  }

  Future<void> _deleteRoutine(Routine routine) async {
    final s = S.of(context);
    setState(() {
      _routines.remove(routine);
    });
    await DatabaseService.deleteRoutine(routine.id!);
    await NotificationService.cancelRoutine(routine.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.deleted(routine.name))));
  }

  // Adım işaretlenince bugünün tarihi yazılır, kaldırılınca silinir.
  // Ertesi gün tarih tutmadığı için adımlar kendiliğinden boş görünür.
  Future<void> _toggleStep(RoutineStep step, bool isDone) async {
    setState(() {
      step.doneDate = isDone ? dayKey(DateTime.now()) : null;
    });
    await DatabaseService.updateStepDone(step);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: ScreenTitle(s.routines, subtitle: s.routinesSubtitle),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _routines.isEmpty
          ? EmptyState(icon: Icons.refresh, text: s.noRoutines)
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: _routines.length,
              itemBuilder: (context, index) {
                final routine = _routines[index];
                // Rutin sola kaydırılınca silinir
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: ValueKey(routine.id),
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
                    onDismissed: (direction) => _deleteRoutine(routine),
                    child: RoutineCard(
                      routine: routine,
                      onStepChanged: _toggleStep,
                      onTap: () => _openEditRoutine(routine),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'routines_add',
        onPressed: _openAddRoutine,
        tooltip: s.addRoutine,
        child: const Icon(Icons.add),
      ),
    );
  }
}
