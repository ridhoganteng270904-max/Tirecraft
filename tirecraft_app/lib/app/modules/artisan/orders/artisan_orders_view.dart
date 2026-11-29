import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/order_status_badge.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/payment_record_model.dart';
import 'artisan_orders_controller.dart';

class ArtisanOrdersView extends StatelessWidget {
  const ArtisanOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ArtisanOrdersController>();

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: controller.loadOrders,
      child: Obx(() {
        final currentFilter = controller.selectedFilter.value;
        final list = controller.filteredOrders;

        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl * 2,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Perlu Tindakan',
                    value: '${controller.pendingCount}',
                    accentColor: AppColors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatCard(
                    label: 'Sedang Dikerjakan',
                    value: '${controller.inProgressCount}',
                    accentColor: AppColors.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dana Terkonfirmasi', style: AppTextStyles.caption),
                        const SizedBox(height: 2),
                        Text(
                          AppFormatters.rupiah(controller.confirmedRevenue),
                          style: AppTextStyles.price
                              .copyWith(color: AppColors.success),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 32, color: AppColors.border),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Menunggu Konfirmasi',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppFormatters.rupiah(controller.pendingPaymentTotal),
                          style: AppTextStyles.price
                              .copyWith(color: AppColors.warning),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: AppSizes.chipHeight + 4,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ArtisanOrdersController.filters.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (_, idx) {
                  final f = ArtisanOrdersController.filters[idx];
                  final selected = currentFilter == f;
                  return ChoiceChip(
                    label: Text(f),
                    selected: selected,
                    onSelected: (_) => controller.selectedFilter.value = f,
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (list.isEmpty)
              EmptyStateWidget(
                icon: Icons.inbox_outlined,
                title: 'Belum Ada Pesanan',
                message:
                    'Pesanan produk maupun pengajuan custom akan tampil di sini.',
                actionLabel: 'Muat Ulang',
                onAction: controller.loadOrders,
              )
            else
              ...list.map((order) => _buildOrderCard(controller, order)),
          ],
        );
      }),
    );
  }

  Widget _buildOrderCard(ArtisanOrdersController controller, OrderModel order) {
    final thumbUrl =
        order.productImageUrl ?? order.customRequest?.referenceImageUrl;
    final payment = controller.paymentForOrder(order.id);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.receiptCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Pelanggan: ${order.customerName ?? '-'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: thumbUrl != null && thumbUrl.isNotEmpty
                      ? AppImage(
                          url: thumbUrl,
                          width: 56,
                          height: 56,
                          memCacheWidth: 160,
                        )
                      : _thumbBox(order),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3,
                    ),
                    if (order.selectedVariation != null)
                      Text(
                        order.selectedVariation!,
                        style: AppTextStyles.caption,
                      ),
                    if (order.customRequest != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.dimensions(
                          diameterCm: order.customRequest!.diameterCm,
                          lengthCm: order.customRequest!.lengthCm,
                          heightCm: order.customRequest!.heightCm,
                        ),
                        style: AppTextStyles.caption,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      order.totalPrice > 0
                          ? AppFormatters.rupiah(order.totalPrice)
                          : 'Harga belum ditetapkan',
                      style:
                          AppTextStyles.price.copyWith(color: AppColors.accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (payment != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: payment.status.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '${payment.paymentMethod.label}: ${payment.status.label}',
                style: AppTextStyles.caption.copyWith(
                  color: payment.status.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ] else if (order.paymentProofUrl != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Bukti bayar sudah diunggah pelanggan.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (order.progressPhotos.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${order.progressPhotos.length} foto progres terkirim.',
              style: AppTextStyles.caption,
            ),
          ],
          if (order.hasShippingInfo) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Kurir: ${order.courierName ?? '-'}'
              '${(order.trackingNumber != null && order.trackingNumber!.isNotEmpty) ? ' | Resi: ${order.trackingNumber}' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const Divider(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Chat',
                  variant: AppButtonVariant.outline,
                  onPressed: () => controller.openChatWithCustomer(order),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (order.orderType == OrderType.custom &&
                  (order.status == OrderStatus.pending ||
                      order.status == OrderStatus.negotiating))
                Expanded(
                  child: AppButton(
                    label: 'Set Harga',
                    variant: AppButtonVariant.accent,
                    onPressed: () => controller.promptCustomPriceDialog(order),
                  ),
                )
              else if (payment != null &&
                  payment.status == PaymentRecordStatus.pendingConfirmation)
                Expanded(
                  child: AppButton(
                    label: 'Konfirmasi Bayar',
                    variant: AppButtonVariant.accent,
                    onPressed: () =>
                        controller.confirmOrderPayment(order, payment),
                  ),
                )
              else if (order.status == OrderStatus.waitingPayment)
                Expanded(
                  child: AppButton(
                    label: 'Proses',
                    onPressed: () => controller.updateOrderStatus(
                      order,
                      OrderStatus.inProgress,
                    ),
                  ),
                )
              else if (order.status == OrderStatus.inProgress) ...[
                Expanded(
                  child: AppButton(
                    label: 'Foto Progres',
                    variant: AppButtonVariant.outline,
                    onPressed: () => controller.uploadProgressPhoto(order),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Kirim',
                    variant: AppButtonVariant.accent,
                    onPressed: () => controller.promptShipOrderDialog(order),
                  ),
                ),
              ] else if (order.status == OrderStatus.shipped)
                Expanded(
                  child: AppButton(
                    label: 'Selesaikan',
                    variant: AppButtonVariant.accent,
                    onPressed: () => controller.updateOrderStatus(
                      order,
                      OrderStatus.completed,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumbBox(OrderModel order) {
    return Container(
      color: AppColors.surfaceSubtle,
      child: Icon(
        order.orderType == OrderType.custom
            ? Icons.handyman_outlined
            : Icons.tire_repair_outlined,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTextStyles.h1.copyWith(color: accentColor),
          ),
        ],
      ),
    );
  }
}
