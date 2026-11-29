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
import '../../../routes/app_routes.dart';
import 'customer_orders_controller.dart';

class CustomerOrdersView extends StatelessWidget {
  const CustomerOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CustomerOrdersController>();

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: controller.loadOrders,
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: Obx(() {
              final currentFilter = controller.selectedFilter.value;
              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: CustomerOrdersController.filters.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (_, idx) {
                  final f = CustomerOrdersController.filters[idx];
                  final selected = currentFilter == f;
                  return ChoiceChip(
                    label: Text(f),
                    selected: selected,
                    onSelected: (_) => controller.selectedFilter.value = f,
                  );
                },
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }
              final list = controller.filteredOrders;
              if (list.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum Ada Pesanan',
                  message:
                      'Pesanan produk maupun pengajuan jasa custom Anda akan muncul di sini.',
                  actionLabel: 'Muat Ulang',
                  onAction: controller.loadOrders,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xxl * 2,
                ),
                itemCount: list.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, index) {
                  final order = list[index];
                  final thumbUrl = order.productImageUrl ??
                      order.customRequest?.referenceImageUrl;
                  return InkWell(
                    onTap: () =>
                        Get.toNamed(Routes.orderDetail, arguments: order),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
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
                                child: Text(
                                  '${order.receiptCode} (${AppFormatters.dateShort(order.createdAt)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption,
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
                                      : _thumbPlaceholder(order),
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
                                    const SizedBox(height: 2),
                                    Text(
                                      order.artisanName ?? 'Pengrajin TireCraft',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      order.totalPrice > 0
                                          ? AppFormatters.rupiah(order.totalPrice)
                                          : 'Menunggu Penawaran',
                                      style: AppTextStyles.price.copyWith(
                                        color: AppColors.accent,
                                      ),
                                    ),
                                    if (order.hasShippingInfo) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'Kurir: ${order.courierName ?? '-'}'
                                        '${(order.trackingNumber != null && order.trackingNumber!.isNotEmpty) ? ' | ${order.trackingNumber}' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: AppSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: 'Chat',
                                  variant: AppButtonVariant.outline,
                                  icon: Icons.chat_bubble_outline_rounded,
                                  onPressed: () => controller.openOrderChat(order),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: AppButton(
                                  label: order.status == OrderStatus.waitingPayment
                                      ? 'Upload Bayar'
                                      : (order.status == OrderStatus.shipped
                                          ? 'Lacak & Terima'
                                          : 'Lihat Detail'),
                                  variant:
                                      (order.status ==
                                                  OrderStatus.waitingPayment ||
                                              order.status ==
                                                  OrderStatus.shipped)
                                          ? AppButtonVariant.accent
                                          : AppButtonVariant.primary,
                                  onPressed: () => Get.toNamed(
                                    Routes.orderDetail,
                                    arguments: order,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _thumbPlaceholder(OrderModel order) {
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
