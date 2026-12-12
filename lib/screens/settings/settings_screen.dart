import 'package:flutter/material.dart';

import 'package:dayloop/services/notification_service.dart';
import 'package:dayloop/services/settings_service.dart';
import 'package:dayloop/utils/strings.dart';
import 'package:dayloop/widgets/screen_title.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _setDarkTheme(bool isDark) async {
    await SettingsService.setThemeMode(
      isDark ? ThemeMode.dark : ThemeMode.light,
    );
    setState(() {});
  }

  Future<void> _setTextScale(double scale) async {
    await SettingsService.setTextScale(scale);
    setState(() {});
  }

  // Dil değişince bildirim metinleri de yeni dilde kurulur
  Future<void> _setLanguage(String code) async {
    await SettingsService.setLanguage(code);
    await NotificationService.rescheduleAll();
    setState(() {});
  }

  // Saat dilimi değişince bütün hatırlatmalar yeni saate göre kurulur
  Future<void> _setTimeZone(String name) async {
    await SettingsService.setTimeZone(name);
    await NotificationService.rescheduleAll();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(s.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _SectionTitle(s.appearance),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(s.darkTheme),
                  value: SettingsService.themeMode.value == ThemeMode.dark,
                  onChanged: _setDarkTheme,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.format_size),
                  title: Text(s.textSize),
                  trailing: DropdownButton<double>(
                    value: SettingsService.textScale.value,
                    underline: const SizedBox(),
                    items: [
                      for (final scale in SettingsService.textScales)
                        DropdownMenuItem(
                          value: scale,
                          child: Text(s.textSizeName(scale)),
                        ),
                    ],
                    onChanged: (value) => _setTextScale(value ?? 1.0),
                  ),
                ),
              ],
            ),
          ),
          _SectionTitle(s.languageAndRegion),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(s.language),
                  trailing: DropdownButton<String>(
                    value: SettingsService.language.value,
                    underline: const SizedBox(),
                    // Dil adları her dilde kendi adıyla yazılır
                    items: const [
                      DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (value) => _setLanguage(value ?? 'tr'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.public),
                  title: Text(s.timeZone),
                  subtitle: Text(s.timeZoneHelp),
                ),
                // Saat dilimi listesi uzun olduğu için satırın altında
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: DropdownButtonFormField<String>(
                    initialValue: SettingsService.timeZone.value,
                    isExpanded: true,
                    items: [
                      for (final name in SettingsService.timeZones)
                        DropdownMenuItem(
                          value: name,
                          child: Text(s.timeZoneName(name)),
                        ),
                    ],
                    onChanged: (value) =>
                        _setTimeZone(value ?? SettingsService.autoTimeZone),
                  ),
                ),
              ],
            ),
          ),
          _SectionTitle(s.about),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Dayloop'),
              subtitle: Text(
                '${s.aboutText}\n${s.version} · Ahmet Öztürk, Aykut Demir',
              ),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }
}

// Ayar gruplarının üstündeki küçük başlık (ör. GÖRÜNÜM)
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
