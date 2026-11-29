import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/product_card.dart';
import '../../../data/repositories/product_repository.dart';
import '../shell/customer_shell_controller.dart';
import 'catalog_controller.dart';

class CatalogView extends StatelessWidget {
  const CatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CatalogController>();
    final shellController = Get.find<CustomerShellController>();

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: controller.loadInitialData,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: AppSizes.controlHeight,
                        child: TextField(
                          controller: controller.searchCtrl,
                          onChanged: (v) {
                            if (controller.searchMode.value == 'Bengkel') {
                              controller.searchQuery.value = v;
                            }
                          },
                          onSubmitted: controller.onSearchSubmitted,
                          textInputAction: TextInputAction.search,
                          style: AppTextStyles.body,
                          decoration: InputDecoration(
                            hintText: 'Cari produk atau bengkel',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.textSecondary,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                controller.searchCtrl.clear();
                                controller.onSearchSubmitted('');
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: AppSizes.controlHeight,
                      height: AppSizes.controlHeight,
                      child: OutlinedButton(
                        onPressed: () => _openFilterSheet(context, controller),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: AppColors.surface,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Obx(() {
                  final mode = controller.searchMode.value;
                  return Row(
                    children: [
                      _modeChip(
                        label: 'Cari Produk',
                        selected: mode == 'Produk',
                        onTap: () {
                          controller.searchMode.value = 'Produk';
                          controller.loadProducts();
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _modeChip(
                        label: 'Cari Bengkel',
                        selected: mode == 'Bengkel',
                        onTap: () => controller.searchMode.value = 'Bengkel',
                      ),
                    ],
                  );
                }),
                const SizedBox(height: AppSpacing.md),
                Obx(() {
                  final promos = controller.promoProducts;
                  final showShowcase = controller.searchQuery.value.isEmpty &&
                      controller.selectedCategory.value == 'Semua' &&
                      !controller.onlyDiscounted.value &&
                      promos.isNotEmpty;
                  if (!showShowcase) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionHeader(
                        title: 'Penawaran Spesial',
                        actionLabel: 'Lihat Promo',
                        onAction: () {
                          controller.onlyDiscounted.value = true;
                          controller.loadProducts();
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: AppSizes.productCardHeight,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: promos.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: AppSpacing.md),
                          itemBuilder: (_, idx) {
                            final item = promos[idx];
                            final favs = controller.favoriteIds.toSet();
                            return SizedBox(
                              width: 176,
                              child: ProductCard(
                                product: item,
                                isFavorited: favs.contains(item.id),
                                onToggleFavorite: () =>
                                    controller.toggleFavorite(item),
                                onTap: () => controller.openProductDetail(item),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  );
                }),
                Obx(() {
                  if (controller.artisans.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  if (controller.searchMode.value == 'Bengkel') {
                    final shops = controller.filteredArtisans;
                    final cities = controller.workshopCities;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                          title: 'Pilih Bengkel (${shops.length})',
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          height: AppSizes.chipHeight + 2,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: cities.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: AppSpacing.xs),
                            itemBuilder: (_, idx) {
                              final city = cities[idx];
                              final selected =
                                  controller.selectedWorkshopCity.value == city;
                              return ChoiceChip(
                                label: Text(city),
                                selected: selected,
                                onSelected: (_) =>
                                    controller.selectedWorkshopCity.value =
                                        city,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            ChoiceChip(
                              label: const Text('Rating Tertinggi'),
                              selected: controller.workshopSortBy.value == 'rating',
                              onSelected: (_) =>
                                  controller.workshopSortBy.value = 'rating',
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            ChoiceChip(
                              label: const Text('Jasa Termurah'),
                              selected:
                                  controller.workshopSortBy.value == 'cheapest',
                              onSelected: (_) =>
                                  controller.workshopSortBy.value = 'cheapest',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (shops.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              'Bengkel tidak ditemukan untuk kota/pencarian ini.',
                              style: AppTextStyles.bodySecondary,
                            ),
                          )
                        else
                          ...shops.map(
                            (shop) => Container(
                              margin:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: () => controller.openShop(shop.id),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: AppColors.primary,
                                          child: Text(
                                            shop.displayName[0].toUpperCase(),
                                            style: AppTextStyles.h3.copyWith(
                                              color: AppColors.surface,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      shop.displayName,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: AppTextStyles.h3,
                                                    ),
                                                  ),
                                                  if (shop.isVerified) ...[
                                                    const SizedBox(width: 4),
                                                    const Icon(
                                                      Icons.verified_rounded,
                                                      size: 15,
                                                      color: AppColors.success,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              Text(
                                                '${shop.city}'
                                                '${shop.reviewCount > 0 ? ' | Rating ${shop.ratingAvg.toStringAsFixed(1)}' : ' | Bengkel Baru'}'
                                                '${shop.minServicePrice != null ? ' | Mulai ${AppFormatters.rupiah(shop.minServicePrice!)}' : ''}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTextStyles.caption,
                                              ),
                                            ],
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              controller.openShop(shop.id),
                                          child: const Text('Profil'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppButton(
                                          label: 'Chat',
                                          variant: AppButtonVariant.outline,
                                          icon:
                                              Icons.chat_bubble_outline_rounded,
                                          onPressed: () => controller
                                              .openChatForArtisan(shop.id),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: AppButton(
                                          label: 'Buat Custom',
                                          variant: AppButtonVariant.accent,
                                          icon: Icons.handyman_outlined,
                                          onPressed: () => controller
                                              .startCustomForArtisan(shop),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    );
                  }
                  final shopList = controller.artisans;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionHeader(title: 'Bengkel Pengrajin Terverifikasi'),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: 102,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: shopList.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: AppSpacing.sm),
                          itemBuilder: (_, idx) {
                            final shop = shopList[idx];
                            return Material(
                              color: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                side: const BorderSide(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => controller.openShop(shop.id),
                                child: SizedBox(
                                  width: 244,
                                  child: Padding(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: AppColors.primary,
                                          child: Text(
                                            shop.displayName[0].toUpperCase(),
                                            style: AppTextStyles.h3.copyWith(
                                              color: AppColors.surface,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      shop.displayName,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: AppTextStyles.h3
                                                          .copyWith(fontSize: 13),
                                                    ),
                                                  ),
                                                  if (shop.isVerified) ...[
                                                    const SizedBox(width: 4),
                                                    const Icon(
                                                      Icons.verified_rounded,
                                                      size: 14,
                                                      color: AppColors.success,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    size: 12,
                                                    color: AppColors.textSecondary,
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Expanded(
                                                    child: Text(
                                                      shop.city,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          AppTextStyles.caption,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                shop.minServicePrice != null
                                                    ? 'Mulai ${AppFormatters.rupiah(shop.minServicePrice!)}'
                                                    : 'Kunjungi Bengkel',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTextStyles.caption
                                                    .copyWith(
                                                  fontSize: 11,
                                                  color: AppColors.accent,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  );
                }),
                SizedBox(
                  height: AppSizes.chipHeight + 4,
                  child: Obx(() {
                    final currentCategory = controller.selectedCategory.value;
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: CatalogController.categories.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (_, idx) {
                        final cat = CatalogController.categories[idx];
                        final selected = currentCategory == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: selected,
                          onSelected: (_) => controller.selectCategory(cat),
                        );
                      },
                    );
                  }),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.22),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                'JASA CUSTOM',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 10,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Punya Desain Ban Bekas Sendiri?',
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.surface,
                                fontSize: 15.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Diskusikan ukuran dan harga langsung bersama pengrajin.',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.surface.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      ElevatedButton(
                        onPressed: () => shellController.changeTab(1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.surface,
                          elevation: 0,
                          minimumSize: const Size(0, AppSizes.controlHeight),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        child: const Text('Buat Custom'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        controller.onlyDiscounted.value
                            ? 'Produk Sedang Promo'
                            : 'Jelajahi Katalog',
                        style: AppTextStyles.h3,
                      ),
                      if (controller.onlyDiscounted.value)
                        TextButton(
                          onPressed: controller.resetFilters,
                          child: const Text('Tampilkan Semua'),
                        )
                      else
                        Text(
                          '${controller.products.length} produk',
                          style: AppTextStyles.caption,
                        ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
          Obx(() {
            final favs = controller.favoriteIds.toSet();
            if (controller.isLoading.value) {
              return const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
              );
            }
            if (controller.products.isEmpty) {
              return SliverFillRemaining(
                child: EmptyStateWidget(
                  icon: Icons.inventory_2_outlined,
                  title: 'Produk Tidak Ditemukan',
                  message:
                      'Coba ubah filter atau kata kunci pencarian Anda.',
                  actionLabel: 'Reset Filter',
                  onAction: controller.resetFilters,
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xxl * 2,
              ),
              sliver: SliverGrid(
                gridDelegate: AppSizes.productGridDelegate,
                delegate: SliverChildBuilderDelegate(
                  (_, index) {
                    final item = controller.products[index];
                    return ProductCard(
                      product: item,
                      isFavorited: favs.contains(item.id),
                      onToggleFavorite: () => controller.toggleFavorite(item),
                      onTap: () => controller.openProductDetail(item),
                    );
                  },
                  childCount: controller.products.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _modeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  void _openFilterSheet(BuildContext context, CatalogController controller) {
    AppDialog.sheet(
      title: 'Urutkan & Filter',
      child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Get.back();
                  controller.resetFilters();
                },
                child: const Text('Reset Semua'),
              ),
            ),
            Text('Urutkan Berdasarkan', style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: ProductSortOption.values.map((opt) {
                final selected = controller.sortBy.value == opt;
                return ChoiceChip(
                  label: Text(opt.label),
                  selected: selected,
                  onSelected: (_) => controller.sortBy.value = opt,
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hanya Produk Promo Diskon'),
              value: controller.onlyDiscounted.value,
              onChanged: (v) => controller.onlyDiscounted.value = v ?? false,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hanya Produk Bisa Custom'),
              value: controller.onlyCustomizable.value,
              onChanged: (v) => controller.onlyCustomizable.value = v ?? false,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hanya Siap Kirim'),
              value: controller.onlyReadyStock.value,
              onChanged: (v) => controller.onlyReadyStock.value = v ?? false,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Harga Min (Rp)',
                    controller: controller.minPriceCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    label: 'Harga Maks (Rp)',
                    controller: controller.maxPriceCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Kota Produksi / Bengkel',
              controller: controller.cityFilterCtrl,
              hint: 'Contoh: Tegal, Bandung, Yogyakarta',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Terapkan Filter',
              variant: AppButtonVariant.accent,
              onPressed: () {
                Get.back();
                controller.loadProducts();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.h3,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              minimumSize: const Size(0, 32),
            ),
            child: Text(
              actionLabel!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
