import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'order_status_badge.dart';

/// Visual timeline stepper SSOT untuk melacak progres pesanan secara ringkas.
class OrderStatusStepper extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusStepper({super.key, required this.status});

  int get _currentStep {
    switch (status) {
      case OrderStatus.pending:
      case OrderStatus.negotiating:
        return 0;
      case OrderStatus.waitingPayment:
        return 1;
      case OrderStatus.inProgress:
        return 2;
      case OrderStatus.shipped:
        return 3;
      case OrderStatus.completed:
        return 4;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          children: [
            const Icon(Icons.cancel_outlined, color: AppColors.danger, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Pesanan ini telah dibatalkan.',
              style: AppTextStyles.caption.copyWith(color: AppColors.danger),
            ),
          ],
        ),
      );
    }

    const labels = ['Dipesan', 'Bayar', 'Proses', 'Dikirim', 'Selesai'];
    final activeIdx = _currentStep;

    return Row(
      children: List.generate(labels.length, (i) {
        final isDone = status == OrderStatus.completed
            ? i <= activeIdx
            : i < activeIdx;
        final isCurrent = !isDone && i == activeIdx;
        final nodeColor = isDone
            ? AppColors.success
            : (isCurrent ? AppColors.accent : AppColors.surfaceSubtle);
        final borderColor = isDone
            ? AppColors.success
            : (isCurrent ? AppColors.accent : AppColors.border);
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2,
                      color: i == 0
                          ? Colors.transparent
                          : (isDone || isCurrent
                              ? AppColors.success
                              : AppColors.border),
                    ),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: nodeColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor),
                    ),
                    child: Icon(
                      isDone ? Icons.check : Icons.circle,
                      size: isDone ? 12 : 6,
                      color: (isDone || isCurrent)
                          ? AppColors.surface
                          : AppColors.textMuted,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: i == labels.length - 1
                          ? Colors.transparent
                          : (i < activeIdx
                              ? AppColors.success
                              : AppColors.border),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                labels[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10.5,
                  color: (isDone || isCurrent)
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                  fontWeight:
                      (isDone || isCurrent) ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
