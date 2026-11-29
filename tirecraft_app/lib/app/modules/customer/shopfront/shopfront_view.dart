import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/product_card.dart';
import '../../../routes/app_routes.dart';
import 'shopfront_controller.dart';

class ShopfrontView extends GetView<ShopfrontController> {
  const ShopfrontView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Bengkel')),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.artisan.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          final shop = controller.artisan.value;
          if (shop == null) {
            return const EmptyStateWidget(
              icon: Icons.storefront_outlined,
              title: 'Bengkel Tidak Ditemukan',
              message: 'Data pengrajin tidak tersedia.',
            );
          }

          final currentSection = controller.selectedSection.value;
          final items = controller.filteredProducts;

          return RefreshIndicator(
            color: AppColors.accent,
            onRefresh: controller.loadShop,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Container(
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
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              shop.displayArtisanName[0].toUpperCase(),
                              style: AppTextStyles.h2.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        shop.displayArtisanName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.h2,
                                      ),
                                    ),
                                    if (shop.isVerified) ...[
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.verified_rounded,
                                        size: 18,
                                        color: AppColors.success,
                                      ),
                                    ],
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 2),
                                    Flexible(
                                      child: Text(
                                        shop.workshopCity ?? 'Pengrajin Lokal',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.caption,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      controller.reviews.isEmpty
                                          ? 'Baru'
                                          : '${controller.averageRating.toStringAsFixed(1)} (${controller.reviews.length})',
                                      style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: controller.toggleFollow,
                            icon: Icon(
                              controller.isFollowing.value
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: controller.isFollowing.value
                                  ? AppColors.accent
                                  : AppColors.textPrimary,
                            ),
                            tooltip: 'Ikuti Bengkel',
                          ),
                        ],
                      ),
                      if (shop.shopDescription != null &&
                          shop.shopDescription!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          shop.shopDescription!,
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Chat Bengkel',
                              variant: AppButtonVariant.outline,
                              icon: Icons.chat_bubble_outline_rounded,
                              onPressed: controller.openCustomChat,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              label: 'Buat Custom',
                              variant: AppButtonVariant.accent,
                              icon: Icons.handyman_outlined,
                              onPressed: controller.goToCustomForm,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (controller.services.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('Layanan Jasa Custom', style: AppTextStyles.h3),
                  const SizedBox(height: AppSpacing.sm),
                  ...controller.services.map(
                    (s) => Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.title, style: AppTextStyles.h3),
                                if (s.description != null &&
                                    s.description!.isNotEmpty)
                                  Text(
                                    s.description!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Mulai ${AppFormatters.rupiah(s.basePrice)}',
                                style: AppTextStyles.price.copyWith(
                                  color: AppColors.accent,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${s.estimatedDays} hari',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text('Etalase Produk', style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.sections.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (_, idx) {
                      final sec = controller.sections[idx];
                      final selected = currentSection == sec;
                      return ChoiceChip(
                        label: Text(sec),
                        selected: selected,
                        onSelected: (_) =>
                            controller.selectedSection.value = sec,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (items.isEmpty)
                  const EmptyStateWidget(
                    icon: Icons.inventory_2_outlined,
                    title: 'Etalase Kosong',
                    message: 'Belum ada produk pada kategori ini.',
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: AppSizes.productGridDelegate,
                    itemCount: items.length,
                    itemBuilder: (_, idx) {
                      final p = items[idx];
                      return ProductCard(
                        product: p,
                        onTap: () =>
                            Get.toNamed(Routes.productDetail, arguments: p),
                      );
                    },
                  ),
                if (shop.shopPolicies != null &&
                    shop.shopPolicies!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kebijakan Bengkel', style: AppTextStyles.h3),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          shop.shopPolicies!,
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                  ),
                ],
                if (controller.reviews.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Ulasan Pembeli (${controller.reviews.length})',
                    style: AppTextStyles.h3,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...controller.reviews.take(5).map(
                        (r) => Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(r.customerName, style: AppTextStyles.h3),
                                  Text(
                                    '${r.rating} ★',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(r.comment, style: AppTextStyles.bodySecondary),
                              if (r.artisanReply != null &&
                                  r.artisanReply!.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Balasan Bengkel: ${r.artisanReply}',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }
}
