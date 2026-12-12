import 'package:flutter/material.dart';

import 'package:dayloop/models/routine.dart';
import 'package:dayloop/utils/strings.dart';
import 'package:dayloop/widgets/routine_card.dart';

// Hem yeni rutin eklemek hem de var olan rutini düzenlemek için kullanılır
class AddRoutineScreen extends StatefulWidget {
  const AddRoutineScreen({super.key, this.routine});

  final Routine? routine;

  @override
  State<AddRoutineScreen> createState() => _AddRoutineScreenState();
}

class _AddRoutineScreenState extends State<AddRoutineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _stepController = TextEditingController();

  int _iconIndex = 0;
  bool _hasReminder = false;
  TimeOfDay _time = const TimeOfDay(hour: 7, minute: 30);
  // Formdaki adımlar; düzenlemede eski adımlar (işaretleriyle) korunur
  final List<RoutineStep> _steps = [];

  bool get _isEditing => widget.routine != null;

  @override
  void initState() {
    super.initState();
    final routine = widget.routine;
    if (routine != null) {
      _nameController.text = routine.name;
      _iconIndex = routine.iconIndex;
      _steps.addAll(routine.steps);
      if (routine.time != null) {
        _hasReminder = true;
        _time = TimeOfDay(hour: routine.hour!, minute: routine.minute!);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stepController.dispose();
    super.dispose();
  }

  void _addStep() {
    final text = _stepController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _steps.add(RoutineStep(text: text));
      _stepController.clear();
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked == null) return;
    setState(() {
      _time = picked;
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    // Kutuda yazılıp eklenmemiş adım kaldıysa o da eklenir
    _addStep();
    if (_steps.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.of(context).stepRequired)));
      return;
    }

    final hour = _time.hour.toString().padLeft(2, '0');
    final minute = _time.minute.toString().padLeft(2, '0');
    final routine = Routine(
      id: widget.routine?.id,
      name: _nameController.text.trim(),
      time: _hasReminder ? '$hour:$minute' : null,
      iconIndex: _iconIndex,
      steps: _steps,
    );
    Navigator.pop(context, routine);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? s.editRoutine : s.newRoutine,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: s.routineName),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return s.nameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(s.icon, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            // Simge seçimi: dokunulan simge seçilir
            Row(
              children: [
                for (var i = 0; i < RoutineCard.icons.length; i++)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _iconIndex = i;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: RoutineCard.iconColors[i].withValues(
                          alpha: 0.15,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == _iconIndex
                              ? RoutineCard.iconColors[i]
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        RoutineCard.icons[i],
                        color: RoutineCard.iconColors[i],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(s.remindDaily),
              value: _hasReminder,
              onChanged: (value) {
                setState(() {
                  _hasReminder = value;
                });
              },
            ),
            if (_hasReminder)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time),
                title: Text(s.time),
                subtitle: Text(_time.format(context)),
                onTap: _pickTime,
              ),
            const SizedBox(height: 8),
            Text(s.steps, style: const TextStyle(fontWeight: FontWeight.bold)),
            // Eklenen adımlar sırayla; çöp kutusuyla silinir
            for (var i = 0; i < _steps.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                title: Text(_steps[i].text),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() {
                      _steps.removeAt(i);
                    });
                  },
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _stepController,
                    decoration: InputDecoration(labelText: s.newStep),
                    onSubmitted: (_) => _addStep(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: s.addStep,
                  onPressed: _addStep,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(s.save)),
          ],
        ),
      ),
    );
  }
}
