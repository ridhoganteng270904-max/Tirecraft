import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'cart_controller.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Belanja')),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          if (controller.items.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.shopping_cart_outlined,
              title: 'Keranjang Kosong',
              message: 'Tambahkan produk kerajinan ban bekas dari katalog.',
              actionLabel: 'Muat Ulang',
              onAction: controller.loadCart,
            );
          }

          final groups = controller.groupedByShop.entries.toList();
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: groups.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (_, gIdx) {
              final artisanId = groups[gIdx].key;
              final shopItems = groups[gIdx].value;
              final shopName = shopItems.first.artisanName;
              final shopNote = shopItems.first.orderNote;
              final groupTotal =
                  shopItems.fold<double>(0, (s, i) => s + i.subtotal);

              return Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            shopName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.h3,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              controller.editShopNote(artisanId, shopNote),
                          child: Text(
                            shopNote != null && shopNote.isNotEmpty
                                ? 'Ubah Catatan'
                                : '+ Catatan',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (shopNote != null && shopNote.isNotEmpty) ...[
                      Text('Catatan: $shopNote', style: AppTextStyles.caption),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const Divider(),
                    ...shopItems.map(
                      (item) => Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: SizedBox(
                                width: 56,
                                height: 56,
                                child: item.imageUrl != null &&
                                        item.imageUrl!.isNotEmpty
                                    ? Image.network(
                                        item.imageUrl!,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        color: AppColors.surfaceSubtle,
                                        child: const Icon(
                                          Icons.tire_repair_outlined,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.h3,
                                  ),
                                  if (item.selectedVariation != null)
                                    Text(
                                      item.selectedVariation!,
                                      style: AppTextStyles.caption,
                                    ),
                                  if (item.personalizationNote != null &&
                                      item.personalizationNote!.isNotEmpty)
                                    Text(
                                      'Personalisasi: ${item.personalizationNote}',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.accent,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormatters.rupiah(item.unitPrice),
                                    style: AppTextStyles.price,
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () =>
                                            controller.changeQty(item, -1),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          size: 20,
                                        ),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: AppTextStyles.body,
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            controller.changeQty(item, 1),
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                          size: 20,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: () =>
                                            controller.removeItem(item),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal Bengkel', style: AppTextStyles.body),
                        Text(
                          AppFormatters.rupiah(groupTotal),
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Obx(
                      () => AppButton(
                        label: 'Checkout Bengkel Ini',
                        isLoading: controller.isCheckingOut.value,
                        onPressed: () =>
                            controller.checkoutShopGroup(artisanId, shopItems),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
