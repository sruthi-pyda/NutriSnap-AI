import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/font_manager.dart';

class AppText {
  static Widget heading(String text) => Text(
    text,
    style: TextStyle(
      fontFamily: FontManager.primaryFont,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: AppColors.primaryText,
    ),
    textAlign: TextAlign.center,
  );

  static Widget subtitle(String text) => Text(
    text,
    style: TextStyle(
      fontFamily: FontManager.primaryFont,
      fontSize: 16,
      color: AppColors.secondaryText,
    ),
    textAlign: TextAlign.center,
  );
}
