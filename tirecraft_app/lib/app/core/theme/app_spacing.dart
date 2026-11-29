import 'package:flutter/material.dart';

/// Single Source of Truth (SSOT) untuk skala jarak (4-point grid) dan radius.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  /// Target sentuh minimum standar aksesibilitas mobile-first.
  static const double minTouchTarget = 48.0;
}

class AppRadius {
  AppRadius._();

  static const double sm = 10.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double pill = 999.0;
}

/// SSOT ukuran komponen, breakpoint responsif (HP 360dp vs Tablet 600dp+), dan delegasi grid.
class AppSizes {
  AppSizes._();

  static const double controlHeight = 48.0;
  static const double chipHeight = 36.0;
  static const double logoSplash = 112.0;
  static const double logoAuth = 96.0;
  static const double logoAppBar = 40.0;
  static const double dialogMaxWidth = 420.0;
  static const double sheetMaxWidth = 540.0;
  static const double contentMaxWidth = 860.0;
  static const double toastMaxWidth = 440.0;

  static const double productCardMaxWidth = 215.0;
  static const double productCardHeight = 282.0;

  static SliverGridDelegateWithMaxCrossAxisExtent get productGridDelegate =>
      const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: productCardMaxWidth,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        mainAxisExtent: productCardHeight,
      );

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 540;
}
