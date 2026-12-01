import 'package:flutter/material.dart';

import 'package:dayloop/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          // Anahtar, seçili temayı dinler ve ona göre açık/kapalı görünür
          ValueListenableBuilder<ThemeMode>(
            valueListenable: AppTheme.themeMode,
            builder: (context, themeMode, child) {
              return SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Koyu tema'),
                value: themeMode == ThemeMode.dark,
                onChanged: (value) {
                  AppTheme.themeMode.value = value
                      ? ThemeMode.dark
                      : ThemeMode.light;
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
