import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/services/ai_service.dart';
import 'package:dayloop/utils/date_format.dart';
import 'package:dayloop/utils/strings.dart';

// Hem yeni görev eklemek hem de var olan görevi düzenlemek için kullanılır.
// task verilirse form o görevin bilgileriyle dolu açılır.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.task});

  final Task? task;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  // Hatırlatma listesinde "Yok" seçeneğinin değeri
  static const _noReminder = -1;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  late DateTime _dateTime;
  // Seçili hatırlatma: görevden kaç dakika önce, ya da _noReminder
  int _reminder = 0;

  // Yapay zeka ile doldurma alanı
  final _sentenceController = TextEditingController();
  bool _isAiLoading = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _dateTime = task.dateTime;
      _reminder = task.hasReminder ? task.reminderMinutes : _noReminder;
    } else {
      // Varsayılan olarak bir sonraki tam saat seçili gelir
      final now = DateTime.now();
      _dateTime = DateTime(now.year, now.month, now.day, now.hour + 1);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _sentenceController.dispose();
    super.dispose();
  }

  // Yazılan cümleyi yapay zekaya gönderir ve formu gelen cevapla doldurur.
  // Kullanıcı formu kontrol edip kendisi kaydeder.
  Future<void> _fillWithAi() async {
    final sentence = _sentenceController.text.trim();
    if (sentence.isEmpty) return;

    setState(() {
      _isAiLoading = true;
    });

    AiTaskResult? result;
    try {
      result = await AiService.parseSentence(sentence);
    } catch (e) {
      // İnternet yoksa ya da servis cevap vermezse buraya düşer
      result = null;
    }

    if (!mounted) return;
    setState(() {
      _isAiLoading = false;
      if (result != null) {
        _titleController.text = result.title;
        final date = result.date ?? _dateTime;
        _dateTime = DateTime(
          date.year,
          date.month,
          date.day,
          result.hour ?? _dateTime.hour,
          result.minute ?? _dateTime.minute,
        );
      }
    });

    if (result == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.of(context).aiFailed)));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;

    setState(() {
      _dateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _dateTime.hour,
        _dateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (picked == null) return;

    setState(() {
      _dateTime = DateTime(
        _dateTime.year,
        _dateTime.month,
        _dateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final task = Task(
      // Düzenlemede id ve tamamlanma durumu aynı kalır
      id: widget.task?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dateTime: _dateTime,
      hasReminder: _reminder != _noReminder,
      reminderMinutes: _reminder == _noReminder ? 0 : _reminder,
      isDone: widget.task?.isDone ?? false,
    );
    // Görev, bu ekranı açan ekrana geri gönderilir
    Navigator.pop(context, task);
  }

  // Yapay zeka alanı: cümle kutusu ve "Formu doldur" düğmesi
  Widget _buildAiBox() {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: colors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.aiField,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _sentenceController,
            decoration: InputDecoration(hintText: s.aiHint, hintMaxLines: 2),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _isAiLoading ? null : _fillWithAi,
            icon: _isAiLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(s.aiFill),
          ),
        ],
      ),
    );
  }

  // Tarih, saat ve hatırlatma tek kartta: solda adı, sağda seçilen değer.
  // Değerler Expanded içinde, büyük yazıda sığmazsa alt satıra geçer.
  Widget _buildTimeCard() {
    final s = S.of(context);
    const valueStyle = TextStyle(fontWeight: FontWeight.bold);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            onTap: _pickDate,
            title: Row(
              children: [
                Text(s.date),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formatDate(_dateTime),
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            onTap: _pickTime,
            title: Row(
              children: [
                Text(s.time),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formatTime(_dateTime),
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Kullanıcı hatırlatmanın ne kadar önce geleceğini seçer
          ListTile(
            title: Row(
              children: [
                Text(s.reminder),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButton<int>(
                    value: _reminder,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: [
                      DropdownMenuItem(
                        value: _noReminder,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(s.reminderNone, style: valueStyle),
                      ),
                      for (final minutes in Task.reminderOptions)
                        DropdownMenuItem(
                          value: minutes,
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            s.reminderOption(minutes),
                            style: valueStyle,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _reminder = value ?? 0;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? s.editTask : s.newTask,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Yapay zeka alanı sadece yeni görev eklerken görünür
            if (!_isEditing) ...[_buildAiBox(), const SizedBox(height: 16)],
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: s.title),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return s.titleRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: s.description),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildTimeCard(),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(s.save)),
          ],
        ),
      ),
    );
  }
}
