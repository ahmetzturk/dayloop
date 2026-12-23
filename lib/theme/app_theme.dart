import 'package:flutter/material.dart';

// Uygulamanın renkleri ve görünüşü. Renkler ilk sunumdaki taslaklardan alındı.
class AppTheme {
  AppTheme._();

  // Ana renk (indigo) ve vurgu rengi (sarı)
  static const Color primary = Color(0xFF4F46E5);
  static const Color accent = Color(0xFFFCD34D);

  // Bugün ekranındaki özet kartının renk geçişi
  static const LinearGradient summaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF625AF0), Color(0xFF3F37C9)],
  );

  // Not kartlarının renkleri: sarı, mavi, mor, yeşil, pembe, gri
  static const List<Color> noteColors = [
    Color(0xFFFEF3C7),
    Color(0xFFDBEAFE),
    Color(0xFFEDE9FE),
    Color(0xFFDCFCE7),
    Color(0xFFFEE2E2),
    Color(0xFFE7ECF3),
  ];

  // Aynı renklerin koyu temadaki karşılıkları (sıra aynı olmalı)
  static const List<Color> darkNoteColors = [
    Color(0xFF4A3F1A),
    Color(0xFF1E3A5F),
    Color(0xFF3B2F63),
    Color(0xFF1C4532),
    Color(0xFF5B2430),
    Color(0xFF334155),
  ];

  // Seçili temaya göre notun rengi
  static Color noteColor(BuildContext context, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final list = isDark ? darkNoteColors : noteColors;
    return list[index % list.length];
  }

  // Saati geçen görevlerin turuncusu; koyu temada okunsun diye daha açık
  static Color overdueColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C);
  }

  static final ThemeData light = _build(
    brightness: Brightness.light,
    primaryColor: primary,
    background: const Color(0xFFF6F6FB),
    surface: Colors.white,
    border: const Color(0xFFE4E5EF),
    indicator: const Color(0xFFE0E7FF),
  );

  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFFA5B4FC),
    background: const Color(0xFF13141C),
    surface: const Color(0xFF1E2030),
    border: const Color(0xFF2E3145),
    indicator: const Color(0xFF3730A3),
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color primaryColor,
    required Color background,
    required Color surface,
    required Color border,
    required Color indicator,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(primary: primaryColor, surface: surface);

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: scheme.onSurface,
        ),
      ),
      // Kartlar: beyaz, köşeleri yuvarlak, ince kenarlıklı
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: indicator,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.bold
                : FontWeight.normal,
            color: states.contains(WidgetState.selected)
                ? primaryColor
                : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? primaryColor
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: brightness == Brightness.light
            ? Colors.white
            : const Color(0xFF1E1B4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
      ),
      checkboxTheme: const CheckboxThemeData(shape: CircleBorder()),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
