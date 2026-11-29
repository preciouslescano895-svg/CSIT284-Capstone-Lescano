import 'package:flutter/material.dart';

class AppColors {
  static const darkWalnut = Color(0xFF392B23);
  static const oliveLeather = Color(0xFF565B38);
  static const antiqueBrass = Color(0xFFB49A60);
  static const texturedPlaster = Color(0xFFEAE5DB);

  static const cardBackground = Color(0xFFF8F5EF);
  static const secondaryText = Color(0xFF75695D);
  static const borderColor = Color(0xFFD1C7B7);
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    scaffoldBackgroundColor: AppColors.texturedPlaster,

    colorScheme: const ColorScheme.light(
      primary: AppColors.oliveLeather,
      onPrimary: Colors.white,
      secondary: AppColors.antiqueBrass,
      onSecondary: AppColors.darkWalnut,
      surface: AppColors.cardBackground,
      onSurface: AppColors.darkWalnut,
      outline: AppColors.borderColor,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkWalnut,
      foregroundColor: AppColors.texturedPlaster,
      elevation: 0,
      centerTitle: false,
    ),

    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.darkWalnut,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
        color: AppColors.darkWalnut,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.darkWalnut,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: AppColors.secondaryText,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardBackground,
      prefixIconColor: AppColors.oliveLeather,
      labelStyle: const TextStyle(
        color: AppColors.secondaryText,
      ),
      hintStyle: const TextStyle(
        color: AppColors.secondaryText,
      ),
      contentPadding: const EdgeInsets.all(18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.oliveLeather,
          width: 2,
        ),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.oliveLeather,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.oliveLeather,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    floatingActionButtonTheme:
        const FloatingActionButtonThemeData(
      backgroundColor: AppColors.antiqueBrass,
      foregroundColor: AppColors.darkWalnut,
      elevation: 2,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.cardBackground,
      selectedColor: AppColors.darkWalnut,
      labelStyle: const TextStyle(
        color: AppColors.darkWalnut,
      ),
      secondaryLabelStyle: const TextStyle(
        color: Colors.white,
      ),
      side: const BorderSide(
        color: AppColors.borderColor,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
    ),

    dividerColor: AppColors.borderColor,
  );
}
