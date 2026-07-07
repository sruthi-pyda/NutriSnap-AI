import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'font_manager.dart';

final appMaterialTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: AppColors.primaryText,
  scaffoldBackgroundColor: AppColors.background,
  // Default AppBar color
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.background,
    titleTextStyle: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.primaryText,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    iconTheme: IconThemeData(color: AppColors.primaryText),
    elevation: 0,
  ),
  textTheme: TextTheme(
    bodyMedium: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.primaryText,
      fontSize: 16,
    ),
    bodyLarge: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.primaryText,
      fontSize: 18,
    ),
    labelLarge: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.accent, // For buttons
      fontSize: 16,
    ),
    titleMedium: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.primaryText,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    titleLarge: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.primaryText,
      fontSize: 28,
      fontWeight: FontWeight.bold,
    ),
    labelSmall: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.secondaryText,
      fontSize: 12,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.primaryText,
      textStyle: TextStyle(
        fontFamily: FontManager.primaryFont,
        fontSize: 16,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      side: BorderSide(color: AppColors.secondaryText),
      foregroundColor: AppColors.primaryText,
      textStyle: TextStyle(
        fontFamily: FontManager.primaryFont,
        fontSize: 16,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF1B1B1B),
    labelStyle: TextStyle(
      fontFamily: FontManager.primaryFont,
      color: AppColors.secondaryText,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF2B2B2B)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF2B2B2B)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.primaryText),
    ),
    errorStyle: TextStyle(
      color: Colors.red,
      fontFamily: FontManager.primaryFont,
      fontSize: 12,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  ),
);
