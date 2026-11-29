import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Enum SSOT untuk status pesanan di seluruh aplikasi.
enum OrderStatus {
  pending('pending', 'Menunggu Konfirmasi', AppColors.warning),
  negotiating('negotiating', 'Negosiasi Harga', AppColors.info),
  waitingPayment('waiting_payment', 'Menunggu Bayar', AppColors.warning),
  inProgress('in_progress', 'Sedang Dikerjakan', AppColors.info),
  shipped('shipped', 'Dikirim', AppColors.accent),
  completed('completed', 'Selesai', AppColors.success),
  cancelled('cancelled', 'Dibatalkan', AppColors.danger);

  final String value;
  final String label;
  final Color color;

  const OrderStatus(this.value, this.label, this.color);

  static OrderStatus fromString(String raw) {
    return OrderStatus.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => OrderStatus.pending,
    );
  }
}

/// Widget tunggal SSOT untuk merender badge status pesanan.
class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md - 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.caption.copyWith(
          color: status.color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
