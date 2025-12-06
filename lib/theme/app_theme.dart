import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF020617);
  static const card = Color(0xFF020617);

  static const gradientStart = Color(0xFF020617);
  static const gradientMiddle = Color(0xFF0F172A);
  static const gradientEnd = Color(0xFF020617);

  static const progressShadow = Color.fromARGB(255, 23, 89, 99);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF22D3EE),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.background,
      useMaterial3: true,
    );
  }
}
