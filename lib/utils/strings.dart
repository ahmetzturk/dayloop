import 'package:flutter/widgets.dart';

import 'package:dayloop/services/settings_service.dart';

// Arayüz metinleri: her metnin Türkçesi ve İngilizcesi yan yana durur.
// Ekranlar metne S.of(context).save gibi ulaşır.
class S {
  const S(this.isEn);

  final bool isEn;

  // Uygulamanın dili MaterialApp'in locale değerinden okunur. Dil değişince
  // bu satır sayesinde metni kullanan ekranlar da yeniden çizilir.
  static S of(BuildContext context) =>
      S(Localizations.localeOf(context).languageCode == 'en');

  // Ekranı olmayan yerler için (ör. bildirim metni) kayıtlı dil kullanılır
  static S get current => S(SettingsService.language.value == 'en');

  String _t(String tr, String en) => isEn ? en : tr;

  // ---------- Ortak ----------
  String get save => _t('Kaydet', 'Save');
  String get title => _t('Başlık', 'Title');
  String get titleRequired => _t('Başlık boş olamaz', 'Title cannot be empty');
  String get date => _t('Tarih', 'Date');
  String get time => _t('Saat', 'Time');
  String deleted(String name) => _t('"$name" silindi', '"$name" deleted');

  // ---------- Alt menü ----------
  String get today => _t('Bugün', 'Today');
  String get tasks => _t('Görevler', 'Tasks');
  String get notes => _t('Notlar', 'Notes');
  String get routines => _t('Rutinler', 'Routines');
  String get settings => _t('Ayarlar', 'Settings');

  // ---------- Bugün ----------
  String greeting(int hour) {
    if (hour >= 5 && hour < 12) return _t('Günaydın', 'Good morning');
    if (hour >= 12 && hour < 18) return _t('İyi günler', 'Good afternoon');
    if (hour >= 18 && hour < 23) return _t('İyi akşamlar', 'Good evening');
    return _t('İyi geceler', 'Good night');
  }

  String get daySummary => _t('Günün özeti', "Today's summary");
  String get progress => _t('İlerleme', 'Progress');
  String get todaysTasks => _t('Bugünün görevleri', "Today's tasks");
  String get noTasksToday => _t(
    'Bugün için görev yok. + ile ekleyebilirsin.',
    'No tasks for today. Tap + to add one.',
  );
  String nextTask(String time, String title) =>
      _t('Sıradaki: $time · $title', 'Next: $time · $title');

  // ---------- Görevler ----------
  String get overdue => _t('Saati geçti', 'Overdue');
  String get noTasks => _t(
    'Henüz görev yok.\nEklemek için + düğmesine bas.',
    'No tasks yet.\nTap + to add one.',
  );
  String get addTask => _t('Görev ekle', 'Add task');
  String get newTask => _t('Yeni Görev', 'New Task');
  String get editTask => _t('Görevi Düzenle', 'Edit Task');
  String get aiField =>
      _t('Cümleyle ekle (yapay zeka)', 'Add with a sentence (AI)');
  String get aiHint => _t(
    "Örn: Yarın saat 10'da dişçi randevum var",
    'E.g. Dentist appointment tomorrow at 10',
  );
  String get aiFill => _t('Formu doldur', 'Fill the form');
  String get aiFailed => _t(
    'Yapay zeka şu an yanıt veremedi. Formu elle doldurabilirsin.',
    'The AI could not answer right now. You can fill the form yourself.',
  );
  String get description =>
      _t('Açıklama (isteğe bağlı)', 'Description (optional)');
  String get reminder => _t('Hatırlatma', 'Reminder');
  String get reminderOn => _t('Hatırlatma açık', 'Reminder on');
  String get reminderNone => _t('Yok', 'None');

  // Hatırlatma seçeneğinin adı, ör. 30 → "30 dakika önce"
  String reminderOption(int minutes) {
    if (minutes == 0) return _t('Tam saatinde', 'At the time');
    if (minutes < 60) {
      return _t('$minutes dakika önce', '$minutes minutes before');
    }
    if (minutes < 1440) {
      final hours = minutes ~/ 60;
      return _t(
        '$hours saat önce',
        hours == 1 ? '1 hour before' : '$hours hours before',
      );
    }
    return _t('1 gün önce', '1 day before');
  }

  // Bildirim metni, ör. "30 dakika sonra · 10:00"
  String reminderBody(int minutes, String time) {
    if (minutes < 60) {
      return _t('$minutes dakika sonra · $time', 'In $minutes minutes · $time');
    }
    if (minutes < 1440) {
      final hours = minutes ~/ 60;
      return _t(
        '$hours saat sonra · $time',
        hours == 1 ? 'In 1 hour · $time' : 'In $hours hours · $time',
      );
    }
    return _t('Yarın · $time', 'Tomorrow · $time');
  }

  String get taskDue => _t('Görevin zamanı geldi', 'Your task is due');

  // ---------- Notlar ----------
  String get searchNotes => _t('Notlarda ara', 'Search notes');
  String get noNotes => _t(
    'Henüz not yok.\nEklemek için + düğmesine bas.',
    'No notes yet.\nTap + to add one.',
  );
  String get noMatchingNotes =>
      _t('Aramayla eşleşen not yok.', 'No notes match your search.');
  String get addNote => _t('Not ekle', 'Add note');
  String get newNote => _t('Yeni Not', 'New Note');
  String get editNote => _t('Notu Düzenle', 'Edit Note');
  String get content => _t('İçerik', 'Content');
  String get color => _t('Renk', 'Color');

  // ---------- Rutinler ----------
  String get routinesSubtitle => _t(
    'Tekrar eden işlerini adım adım tamamla',
    'Complete your recurring tasks step by step',
  );
  String get noRoutines => _t(
    'Henüz rutin yok.\nEklemek için + düğmesine bas.',
    'No routines yet.\nTap + to add one.',
  );
  String get addRoutine => _t('Rutin ekle', 'Add routine');
  String get newRoutine => _t('Yeni Rutin', 'New Routine');
  String get editRoutine => _t('Rutini Düzenle', 'Edit Routine');
  String get routineName => _t('Rutin adı', 'Routine name');
  String get nameRequired => _t('Ad boş olamaz', 'Name cannot be empty');
  String get icon => _t('Simge', 'Icon');
  String get everyDay => _t('Her gün', 'Every day');
  String get remindDaily => _t('Her gün hatırlat', 'Remind me every day');
  String get steps => _t('Adımlar', 'Steps');
  String get newStep => _t('Yeni adım', 'New step');
  String get addStep => _t('Adım ekle', 'Add step');
  String get stepRequired => _t('En az bir adım ekle', 'Add at least one step');
  String get nextStep => _t('Sıradaki', 'Next');
  String get routineDone => _t('Bugün tamamlandı', 'Done for today');
  String get routineDue =>
      _t('Rutininin zamanı geldi', 'Time for your routine');

  // ---------- Ayarlar ----------
  String get appearance => _t('GÖRÜNÜM', 'APPEARANCE');
  String get darkTheme => _t('Koyu tema', 'Dark theme');
  String get textSize => _t('Yazı boyutu', 'Text size');
  String textSizeName(double scale) {
    if (scale < 1.0) return _t('Küçük', 'Small');
    if (scale == 1.0) return _t('Normal', 'Normal');
    if (scale < 1.2) return _t('Büyük', 'Large');
    return _t('Çok büyük', 'Extra large');
  }

  String get languageAndRegion => _t('DİL VE BÖLGE', 'LANGUAGE AND REGION');
  String get language => _t('Dil', 'Language');
  String get timeZone => _t('Saat dilimi', 'Time zone');
  String get timeZoneHelp => _t(
    'Hatırlatmalar bu saat dilimine göre kurulur',
    'Reminders are scheduled in this time zone',
  );
  String timeZoneName(String name) {
    switch (name) {
      case 'Europe/Istanbul':
        return _t('İstanbul (UTC+3)', 'Istanbul (UTC+3)');
      case 'Europe/London':
        return _t('Londra (UTC+0)', 'London (UTC+0)');
      case 'Europe/Berlin':
        return 'Berlin (UTC+1)';
      case 'America/New_York':
        return 'New York (UTC-5)';
      case 'Asia/Tokyo':
        return _t('Tokyo (UTC+9)', 'Tokyo (UTC+9)');
      default:
        return _t('Otomatik (telefon)', 'Automatic (phone)');
    }
  }

  String get about => _t('HAKKINDA', 'ABOUT');
  String get version => _t('Sürüm 1.0.0', 'Version 1.0.0');
  String get aboutText => _t(
    'Yapay zeka destekli kişisel sekreter',
    'AI-powered personal assistant',
  );
}
