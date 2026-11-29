import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Single Source of Truth (SSOT) untuk logo brand TireCraft.
class AppLogo extends StatelessWidget {
  final double size;
  final bool showContainer;

  const AppLogo({
    super.key,
    this.size = AppSizes.logoAppBar,
    this.showContainer = false,
  });

  static const String assetPath = 'assets/images/tirecraft_logo.png';

  @override
  Widget build(BuildContext context) {
    final logoImage = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Logo TireCraft',
    );

    if (!showContainer) {
      return SizedBox(width: size, height: size, child: logoImage);
    }

    final double radius = size >= 72 ? AppRadius.lg : AppRadius.sm;
    final double padding = size >= 72 ? AppSpacing.sm : 3.0;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: logoImage,
    );
  }
}
