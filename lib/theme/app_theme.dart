import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryEmerald = Color(0xFF1B4D3E);
  static const Color antiqueGold = Color(0xFFA67C37);
  static const Color parchmentBg = Color(0xFFFBF7EF);
  static const Color parchmentCard = Color(0xFFFFFFFF);
  static const Color inkText = Color(0xFF1E1B18);
  static const Color mutedInk = Color(0xFF6B6257);

  static const Color nightBg = Color(0xFF121413);
  static const Color nightCard = Color(0xFF1C201E);
  static const Color nightText = Color(0xFFF1ECE1);
  static const Color nightGold = Color(0xFFD4AC63);

  static ThemeData lightTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryEmerald,
      primary: primaryEmerald,
      secondary: antiqueGold,
      surface: parchmentBg,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: parchmentBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: parchmentBg,
        foregroundColor: inkText,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: inkText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: parchmentCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: antiqueGold.withValues(alpha: 0.22)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: parchmentCard,
        indicatorColor: primaryEmerald.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primaryEmerald : mutedInk,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: parchmentCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: antiqueGold.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: antiqueGold.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryEmerald, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryEmerald,
      primary: nightGold,
      secondary: const Color(0xFF4CA688),
      surface: nightBg,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: nightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: nightBg,
        foregroundColor: nightText,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: nightText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: nightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: nightGold.withValues(alpha: 0.2)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: nightCard,
        indicatorColor: nightGold.withValues(alpha: 0.18),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: nightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: nightGold.withValues(alpha: 0.28)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: nightGold.withValues(alpha: 0.28)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: nightGold, width: 1.5),
        ),
      ),
    );
  }
}
