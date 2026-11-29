import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Helper notifikasi toast/snackbar terpusat (SSOT).
class AppSnackbar {
  AppSnackbar._();

  static void success(String message, {String title = 'Berhasil'}) {
    _show(
      title: title,
      message: message,
      color: AppColors.success,
      icon: Icons.check_circle_rounded,
    );
  }

  static void error(String message, {String title = 'Kendala'}) {
    _show(
      title: title,
      message: message,
      color: AppColors.danger,
      icon: Icons.error_outline_rounded,
    );
  }

  static void warning(String message, {String title = 'Perhatian'}) {
    _show(
      title: title,
      message: message,
      color: AppColors.warning,
      icon: Icons.warning_amber_rounded,
    );
  }

  static void info(String message, {String title = 'Informasi'}) {
    _show(
      title: title,
      message: message,
      color: AppColors.primary,
      icon: Icons.info_outline_rounded,
    );
  }

  static void _show({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      maxWidth: AppSizes.toastMaxWidth,
      backgroundColor: AppColors.primary,
      colorText: AppColors.surface,
      borderColor: color,
      borderWidth: 1.5,
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      borderRadius: AppRadius.md,
      icon: Container(
        margin: const EdgeInsets.only(left: AppSpacing.sm),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.surface, size: 20),
      ),
      titleText: Text(
        title,
        style: AppTextStyles.h3.copyWith(
          color: AppColors.surface,
          fontSize: 13.5,
        ),
      ),
      messageText: Text(
        message,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.surface.withValues(alpha: 0.9),
          fontSize: 12.5,
        ),
      ),
      duration: const Duration(seconds: 3),
    );
  }
}
