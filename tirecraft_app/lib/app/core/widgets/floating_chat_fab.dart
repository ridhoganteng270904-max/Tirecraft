import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Floating Chat Action Button (FAB) dengan unread badge sesuai Design System.
class FloatingChatFab extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onTap;

  const FloatingChatFab({
    super.key,
    this.unreadCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        FloatingActionButton(
          heroTag: 'floating_chat_fab',
          onPressed: onTap,
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.surface,
          elevation: 2,
          shape: const CircleBorder(),
          child: const Icon(Icons.chat_bubble_outline_rounded, size: 24),
        ),
        if (unreadCount > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.surface, width: 1.5),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : unreadCount.toString(),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.surface,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
