import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/theme/app_colors.dart';

class SnackbarHelper {
  /// Shows a unified snackbar
  static void show(
    Object? title,
    Object? message, {
    Color backgroundColor = AppColors.primaryText,
    Duration duration = const Duration(seconds: 4),
  }) {
    // Remove any currently displayed snackbars to avoid overlap
    if (Get.isSnackbarOpen ?? false) {
      Get.back();
    }

    Get.snackbar(
      title?.toString() ?? 'Info',
      message?.toString() ?? '',
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
      duration: duration,
      animationDuration: const Duration(milliseconds: 400),
    );
  }

  /// Shortcut for success
  static void success(String message) {
    show('Success', message, backgroundColor: Colors.green);
  }

  /// Shortcut for error
  static void error(String message) {
    show('Error', message, backgroundColor: Colors.redAccent);
  }

  /// Shortcut for info
  static void info(String message) {
    show('Info', message, backgroundColor: Colors.blueAccent);
  }
}
