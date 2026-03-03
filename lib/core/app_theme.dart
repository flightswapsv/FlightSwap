import 'package:flutter/material.dart';

class AppColors {
  static const primaryLight = Color(0xFF3D5E86);
  static const deepLight = Color(0xFF1B2A41);
  static const bgLight = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFE6E6E6);
  static const lineLight = Color(0xFF2B4EA1);
  static const textLight = Color(0xFF1B2A41);
  static const textMutedLight = Colors.grey;

  static const bgDark = Color(0xFF0B0B0C);
  static const surfaceDark = Color(0xFF1B1E23);
  static const surfaceDark2 = Color(0xFF14161A);
  static const lineDark = Color(0xFF2B2F36);
  static const primaryDark = Color(0xFF3D5E86);
  static const textDark = Color(0xFFEDEDED);
  static const textMutedDark = Color(0xFF9AA3AF);

  static const navBgDark = Color(0xFF3A3A3A);
  static const navPillDark = Color(0xFFEDEDED);
  static const navIconDark = Color(0xFFEDEDED);
  static const navIconActiveDark = Color(0xFF3D5E86);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgLight,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryLight,
        surface: AppColors.bgLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryLight,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.lineLight),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.textLight),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryDark,
        surface: AppColors.bgDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgDark,
        foregroundColor: AppColors.textDark,
        centerTitle: true,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.lineDark),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.textDark),
      ),
    );
  }
}