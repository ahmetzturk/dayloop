import 'package:flutter/material.dart';

import 'package:dayloop/models/task.dart';
import 'package:dayloop/services/ai_service.dart';
import 'package:dayloop/utils/date_format.dart';

// Hem yeni görev eklemek hem de var olan görevi düzenlemek için kullanılır.
// task verilirse form o görevin bilgileriyle dolu açılır.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.task});

  final Task? task;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  late DateTime _dateTime;
  bool _hasReminder = true;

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
      _hasReminder = task.hasReminder;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Yapay zeka şu an yanıt veremedi. Formu elle doldurabilirsin.',
          ),
        ),
      );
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
      hasReminder: _hasReminder,
      isDone: widget.task?.isDone ?? false,
    );
    // Görev, bu ekranı açan Görevler ekranına geri gönderilir
    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Görevi Düzenle' : 'Yeni Görev')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Yapay zeka alanı sadece yeni görev eklerken görünür
            if (!_isEditing) ...[
              TextField(
                controller: _sentenceController,
                decoration: const InputDecoration(
                  labelText: 'Cümleyle ekle (yapay zeka)',
                  hintText: "Örn: Yarın saat 10'da dişçi randevum var",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _isAiLoading ? null : _fillWithAi,
                icon: _isAiLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: const Text('Formu doldur'),
              ),
              const Divider(height: 32),
            ],
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Başlık',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Başlık boş olamaz';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Açıklama (isteğe bağlı)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Tarih'),
              subtitle: Text(formatDate(_dateTime)),
              onTap: _pickDate,
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Saat'),
              subtitle: Text(formatTime(_dateTime)),
              onTap: _pickTime,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Hatırlatma'),
              value: _hasReminder,
              onChanged: (value) {
                setState(() {
                  _hasReminder = value;
                });
              },
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Kaydet')),
          ],
        ),
      ),
    );
  }
}
