import 'package:flutter/material.dart';

class AppTheme {
  static const seed = Color(0xFF001058);
  static const secondarySeed = Color(0xFF3949AB);

  static final ColorScheme _cs = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.light,
  );

  static TextTheme _textTheme() {
    return const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 48,
        fontFamily: 'serif',
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: seed,
      ),
      headlineSmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: seed,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontFamily: 'serif',
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: seed,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: seed,
      ),
      labelLarge: TextStyle(
        fontWeight: FontWeight.w400,
        color: seed,
      ),
      labelSmall: TextStyle(
        fontWeight: FontWeight.w300,
        fontSize: 12,
        color: seed,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: seed,
      ),
    );
  }

  static final ThemeData defaultTheme = ThemeData(
    fontFamily: 'Inter',
    shadowColor: Colors.black,
    colorScheme: _cs,
    textTheme: _textTheme(),
    scaffoldBackgroundColor: const Color(0xFFFFFCF6),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Color(0xFFFFFCF6),
      shape: Border(
        bottom: BorderSide(
          color: Colors.black26,
          width: 1,
        ),
      ),
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w400,
        fontFamily: 'serif',
        color: seed,
        letterSpacing: -0.3,
        height: 1.2,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.grey[100],
      selectedIconTheme: const IconThemeData(size: 26),
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 11,
      ),
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w300,
        fontSize: 11,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _cs.outline.withAlpha(128))),
      hintStyle: TextStyle(
        color: seed.withAlpha(168),
        fontWeight: FontWeight.w300,
        fontSize: 12,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
      backgroundColor: secondarySeed,
      foregroundColor: Colors.white,
      fixedSize: const Size(double.infinity, 55),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
      backgroundColor: const Color(0xFFECEEFA),
      foregroundColor: secondarySeed,
      fixedSize: const Size(double.infinity, 55),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      side: const BorderSide(color: secondarySeed),
      textStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    )),
    dialogTheme: const DialogThemeData(
      titleTextStyle: TextStyle(
        color: seed,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      contentTextStyle: TextStyle(
        color: seed,
        fontSize: 16,
      ),
    ),
  );
}
