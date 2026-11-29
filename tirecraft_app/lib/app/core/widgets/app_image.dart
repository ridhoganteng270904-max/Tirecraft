import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Pemutar & penampil gambar teroptimasi dengan disk/memory caching (SSOT).
class AppImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int memCacheWidth;
  final IconData fallbackIcon;
  final double fallbackIconSize;

  const AppImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.memCacheWidth = 540,
    this.fallbackIcon = Icons.tire_repair_outlined,
    this.fallbackIconSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    final cleaned = url?.trim() ?? '';
    if (cleaned.isEmpty) {
      return _fallback();
    }

    return CachedNetworkImage(
      imageUrl: cleaned,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: memCacheWidth,
      maxWidthDiskCache: memCacheWidth,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => Container(
        width: width,
        height: height,
        color: AppColors.surfaceSubtle,
        child: Center(
          child: Icon(
            Icons.image_outlined,
            size: fallbackIconSize * 0.75,
            color: AppColors.textMuted.withValues(alpha: 0.65),
          ),
        ),
      ),
      errorWidget: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.surfaceSubtle,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: fallbackIconSize,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
