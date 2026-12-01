import 'package:flutter/material.dart';

import 'package:dayloop/screens/home_shell.dart';
import 'package:dayloop/theme/app_theme.dart';

class DayloopApp extends StatelessWidget {
  const DayloopApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema değişince MaterialApp yeniden çizilir
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeMode,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'Dayloop',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          home: const HomeShell(),
        );
      },
    );
  }
}
