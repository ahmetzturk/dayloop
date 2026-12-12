import 'package:dayloop/services/settings_service.dart';
import 'package:dayloop/utils/daily_summary.dart';

const List<String> _monthsTr = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const List<String> _monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _weekdaysTr = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

const List<String> _weekdaysEn = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

bool get _isEn => SettingsService.language.value == 'en';

// Örnek: 20 Ekim 2026, Salı · İngilizce: Tuesday, October 20, 2026
String formatDate(DateTime date) {
  if (_isEn) {
    return '${_weekdaysEn[date.weekday - 1]}, '
        '${_monthsEn[date.month - 1]} ${date.day}, ${date.year}';
  }
  return '${date.day} ${_monthsTr[date.month - 1]} ${date.year}, '
      '${_weekdaysTr[date.weekday - 1]}';
}

// Örnek: 20 Ekim · İngilizce: Oct 20
String formatShortDate(DateTime date) {
  if (_isEn) return '${_monthsEn[date.month - 1].substring(0, 3)} ${date.day}';
  return '${date.day} ${_monthsTr[date.month - 1]}';
}

// Bugüne göre gün adı: Bugün, Yarın, Dün ya da kısa tarih ve gün
String formatRelativeDay(DateTime date, DateTime now) {
  if (isSameDay(date, now)) return _isEn ? 'Today' : 'Bugün';
  if (isSameDay(date, now.add(const Duration(days: 1)))) {
    return _isEn ? 'Tomorrow' : 'Yarın';
  }
  if (isSameDay(date, now.subtract(const Duration(days: 1)))) {
    return _isEn ? 'Yesterday' : 'Dün';
  }
  final weekday = (_isEn ? _weekdaysEn : _weekdaysTr)[date.weekday - 1];
  return '${formatShortDate(date)}, $weekday';
}

// Örnek: 09:05
String formatTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
