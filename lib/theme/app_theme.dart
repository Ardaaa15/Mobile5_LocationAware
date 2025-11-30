import 'package:flutter/material.dart';

class AppTheme {
  // Warna utama untuk tema terang
  static const lightPrimary = Color(0xFF0D47A1);
  static const lightSecondary = Color(0xFF42A5F5);
  static const lightBackground = Color(0xFFEAF4FF);
  static const lightCard = Colors.white;

  // Warna utama untuk tema gelap
  static const darkPrimary = Color(0xFF0A2E6E);
  static const darkSecondary = Color(0xFF1565C0);
  static const darkBackground = Color(0xFF121B22);
  static const darkCard = Color(0xFF1E2A38);

  // Gradient
  static LinearGradient gradient({required bool isDarkMode}) {
    return LinearGradient(
      colors: isDarkMode
          ? [darkPrimary, darkSecondary]
          : [lightPrimary, lightSecondary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // Text color
  static Color text({required bool isDarkMode}) =>
      isDarkMode ? Colors.white : Colors.black87;

  // ----------------------
  // Tambahkan ThemeData untuk GetX
  // ----------------------
  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    primaryColor: lightPrimary,
    scaffoldBackgroundColor: lightBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: lightPrimary,
      foregroundColor: Colors.white,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: lightPrimary,
    ),
  );

  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    primaryColor: darkPrimary,
    scaffoldBackgroundColor: darkBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: darkPrimary,
      foregroundColor: Colors.white,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: darkPrimary,
    ),
  );
}
