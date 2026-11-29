import 'package:flutter/material.dart';

/// Single Source of Truth (SSOT) untuk seluruh warna aplikasi TireCraft.
/// Dilarang menulis hex color atau Colors.* langsung di dalam View.
class AppColors {
  AppColors._();

  static const Color bgPrimary = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFEFECE6);
  static const Color border = Color(0xFFE2DFD7);

  static const Color textPrimary = Color(0xFF1C1E21);
  static const Color textSecondary = Color(0xFF5F6368);
  static const Color textMuted = Color(0xFF9AA0A6);

  static const Color primary = Color(0xFF1F2421);
  static const Color accent = Color(0xFFC86D1F);

  static const Color success = Color(0xFF2E6F40);
  static const Color warning = Color(0xFFB45309);
  static const Color info = Color(0xFF1D4ED8);
  static const Color danger = Color(0xFFB91C1C);
}
