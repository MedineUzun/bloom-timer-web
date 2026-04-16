import 'package:flutter/material.dart';

class AppTheme {
  static const Color mist = Color(0xFFEFE5F5);
  static const Color textDeep = Color(0xFF2D1B3D);
  static const Color textMid = Color(0xFF6B4D82);
  static const Color textSoft = Color(0xFFA88DC0);
  static const Color rose = Color(0xFFE8A0BF);
  static const Color lavender = Color(0xFFB8A9E0);

  static ThemeData get lightTheme {
    return ThemeData(
      scaffoldBackgroundColor: mist,
      colorScheme: ColorScheme.light(
        primary: rose,
        secondary: lavender,
      ),
      useMaterial3: true,
    );
  }
}