import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:dayloop/screens/home_shell.dart';
import 'package:dayloop/services/settings_service.dart';
import 'package:dayloop/theme/app_theme.dart';

class DayloopApp extends StatelessWidget {
  const DayloopApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema, dil ya da yazı boyutu değişince MaterialApp yeniden çizilir
    return ListenableBuilder(
      listenable: Listenable.merge([
        SettingsService.themeMode,
        SettingsService.language,
        SettingsService.textScale,
      ]),
      builder: (context, child) {
        return MaterialApp(
          title: 'Dayloop',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: SettingsService.themeMode.value,
          // Seçili dil; tarih ve saat seçicileri de bu dilde açılır
          locale: Locale(SettingsService.language.value),
          supportedLocales: const [Locale('tr'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Ayarlardaki yazı boyutu bütün ekranlara uygulanır
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(SettingsService.textScale.value),
            ),
            child: child!,
          ),
          home: const HomeShell(),
        );
      },
    );
  }
}
