import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/product_card.dart';
import 'favorites_controller.dart';

class FavoritesView extends GetView<FavoritesController> {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Favorit & Diikuti'),
          bottom: const TabBar(
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.accent,
            tabs: [
              Tab(text: 'Produk Favorit'),
              Tab(text: 'Bengkel Diikuti'),
            ],
          ),
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            return TabBarView(
              children: [
                controller.favoriteProducts.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.favorite_border_rounded,
                        title: 'Belum Ada Favorit',
                        message:
                            'Ketuk ikon hati pada produk untuk menyimpannya di sini.',
                        actionLabel: 'Muat Ulang',
                        onAction: controller.loadAll,
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        gridDelegate: AppSizes.productGridDelegate,
                        itemCount: controller.favoriteProducts.length,
                        itemBuilder: (_, idx) {
                          final p = controller.favoriteProducts[idx];
                          return ProductCard(
                            product: p,
                            isFavorited: true,
                            onToggleFavorite: () => controller.removeFavorite(p),
                            onTap: () => controller.openProduct(p),
                          );
                        },
                      ),
                controller.followedArtisans.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.storefront_outlined,
                        title: 'Belum Mengikuti Bengkel',
                        message:
                            'Buka profil bengkel pengrajin lalu ketuk Ikuti untuk melihatnya di sini.',
                        actionLabel: 'Muat Ulang',
                        onAction: controller.loadAll,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: controller.followedArtisans.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (_, idx) {
                          final a = controller.followedArtisans[idx];
                          return Material(
                            color: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Icon(
                                  Icons.storefront_rounded,
                                  color: AppColors.surface,
                                ),
                              ),
                              title: Text(
                                a.displayArtisanName,
                                style: AppTextStyles.h3,
                              ),
                              subtitle: Text(
                                a.workshopCity ?? 'Pengrajin Lokal',
                                style: AppTextStyles.caption,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => controller.openShop(a),
                            ),
                          );
                        },
                      ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
