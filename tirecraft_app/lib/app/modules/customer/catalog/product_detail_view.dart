import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/product_card.dart';
import '../../../data/models/product_model.dart';
import 'catalog_controller.dart';

class ProductDetailView extends StatefulWidget {
  const ProductDetailView({super.key});

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  late final CatalogController controller;
  late final ProductModel product;
  final PageController _pageCtrl = PageController();
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CatalogController>();
    product = Get.arguments as ProductModel;
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _openVideo(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      AppSnackbar.error('Tidak dapat membuka video produk.');
    }
  }

  void _openFullImage(List<String> images, int initialIndex) {
    Get.dialog<void>(
      Dialog(
        backgroundColor: AppColors.primary,
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        child: Stack(
          children: [
            SizedBox(
              height: 440,
              child: PageView.builder(
                controller: PageController(initialPage: initialIndex),
                itemCount: images.length,
                itemBuilder: (_, idx) => InteractiveViewer(
                  child: AppImage(
                    url: images[idx],
                    memCacheWidth: 1200,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.xs,
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close_rounded, color: AppColors.surface),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gallery = product.galleryImages;
    final isTablet = AppSizes.isTablet(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          Obx(() {
            final isFav = controller.favoriteIds.contains(product.id);
            return IconButton(
              onPressed: () => controller.toggleFavorite(product),
              tooltip: 'Simpan ke Favorit',
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? AppColors.danger : AppColors.textPrimary,
              ),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.contentMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text('Beranda', style: AppTextStyles.caption),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                            Text(
                              product.category,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: AspectRatio(
                            aspectRatio: isTablet ? 16 / 10 : 4 / 3,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (gallery.isEmpty)
                                  const AppImage(url: null, memCacheWidth: 1080)
                                else
                                  PageView.builder(
                                    controller: _pageCtrl,
                                    itemCount: gallery.length,
                                    onPageChanged: (idx) =>
                                        setState(() => _activeIndex = idx),
                                    itemBuilder: (_, idx) => GestureDetector(
                                      onTap: () =>
                                          _openFullImage(gallery, idx),
                                      child: AppImage(
                                        url: gallery[idx],
                                        memCacheWidth: 1080,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                if (gallery.length > 1)
                                  Positioned(
                                    right: AppSpacing.sm,
                                    bottom: AppSpacing.sm,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.78),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: Text(
                                        '${_activeIndex + 1} / ${gallery.length}',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.surface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (gallery.length > 1) ...[
                          const SizedBox(height: AppSpacing.sm),
                          SizedBox(
                            height: 60,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: gallery.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: AppSpacing.sm),
                              itemBuilder: (_, idx) {
                                final selected = idx == _activeIndex;
                                return GestureDetector(
                                  onTap: () => _pageCtrl.animateToPage(
                                    idx,
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOut,
                                  ),
                                  child: Container(
                                    width: 60,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.accent
                                            : AppColors.border,
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: AppImage(
                                      url: gallery[idx],
                                      memCacheWidth: 240,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        if (product.videoUrl != null &&
                            product.videoUrl!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () => _openVideo(product.videoUrl!),
                            icon: const Icon(Icons.play_circle_outline_rounded),
                            label: const Text('Putar Video Produk'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(
                                double.infinity,
                                AppSizes.controlHeight,
                              ),
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.border),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border:
                                Border.all(color: AppColors.border, width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  _pill(
                                    product.fulfillmentType.label,
                                    product.fulfillmentType ==
                                            FulfillmentType.readyStock
                                        ? AppColors.success
                                        : AppColors.accent,
                                  ),
                                  if (product.hasDiscount)
                                    _pill(
                                      'Hemat ${product.discountPercent}%',
                                      AppColors.danger,
                                    ),
                                  if (product.isCustomizable)
                                    _pill('Bisa Custom', AppColors.primary),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(product.name, style: AppTextStyles.h2),
                              const SizedBox(height: AppSpacing.xs),
                              Obx(() {
                                final unitPrice =
                                    controller.effectiveUnitPrice(product);
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      AppFormatters.rupiah(unitPrice),
                                      style: AppTextStyles.h1.copyWith(
                                        color: AppColors.accent,
                                      ),
                                    ),
                                    if (product.hasDiscount) ...[
                                      const SizedBox(width: AppSpacing.sm),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 3),
                                        child: Text(
                                          AppFormatters.rupiah(
                                            product.originalPrice!,
                                          ),
                                          style: AppTextStyles.body.copyWith(
                                            color: AppColors.textMuted,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              }),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: [
                                  if (product.reviewCount > 0) ...[
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 16,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${product.ratingAvg.toStringAsFixed(1)} (${product.reviewCount} ulasan)',
                                      style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                  ],
                                  Text(
                                    product.stock > 0
                                        ? 'Stok ${product.stock}'
                                        : 'Stok Habis',
                                    style: AppTextStyles.caption.copyWith(
                                      color: product.stock > 0
                                          ? AppColors.success
                                          : AppColors.danger,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: AppSpacing.xl),
                              Text('Sorotan Produk', style: AppTextStyles.h3),
                              const SizedBox(height: AppSpacing.sm),
                              _HighlightRow(
                                icon: Icons.handyman_outlined,
                                label: 'Dibuat oleh',
                                value: product.artisanName ?? 'Pengrajin TireCraft',
                              ),
                              _HighlightRow(
                                icon: Icons.location_on_outlined,
                                label: 'Lokasi produksi',
                                value: product.productionAddress ??
                                    product.displayCity,
                              ),
                              if (product.materials != null &&
                                  product.materials!.isNotEmpty)
                                _HighlightRow(
                                  icon: Icons.layers_outlined,
                                  label: 'Bahan utama',
                                  value: product.materials!,
                                ),
                              if (product.style != null &&
                                  product.style!.isNotEmpty)
                                _HighlightRow(
                                  icon: Icons.palette_outlined,
                                  label: 'Gaya desain',
                                  value: product.style!,
                                ),
                              if (product.diameterCm != null ||
                                  product.heightCm != null)
                                _HighlightRow(
                                  icon: Icons.straighten_outlined,
                                  label: 'Dimensi',
                                  value: AppFormatters.dimensions(
                                    diameterCm: product.diameterCm,
                                    heightCm: product.heightCm,
                                  ),
                                ),
                              _HighlightRow(
                                icon: Icons.schedule_outlined,
                                label: 'Estimasi proses',
                                value: '${product.processingDays} hari kerja',
                              ),
                              const Divider(height: AppSpacing.xl),
                              Text('Deskripsi', style: AppTextStyles.h3),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                (product.description != null &&
                                        product.description!.isNotEmpty)
                                    ? product.description!
                                    : 'Produk kerajinan berbahan ban bekas berkualitas.',
                                style: AppTextStyles.bodySecondary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Material(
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
                            onTap: () =>
                                controller.openShop(product.artisanId),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: AppColors.surfaceSubtle,
                                    child: Icon(
                                      Icons.storefront_outlined,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.artisanName ??
                                              'Pengrajin TireCraft',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.h3,
                                        ),
                                        Text(
                                          '${product.displayCity}, ketuk untuk profil bengkel',
                                          style: AppTextStyles.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Obx(() {
                          final allReviews = controller.pdpReviews;
                          if (allReviews.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          final filtered = controller.filteredPdpReviews;
                          final avg = allReviews.fold<int>(
                                0,
                                (s, r) => s + r.rating,
                              ) /
                              allReviews.length;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Ulasan Pembeli',
                                    style: AppTextStyles.h3,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 18,
                                    color: AppColors.accent,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${avg.toStringAsFixed(1)} (${allReviews.length})',
                                    style: AppTextStyles.h3.copyWith(
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.sm,
                                children: ['Semua', 'Dengan Foto', 'Bintang 5']
                                    .map((f) {
                                  final selected =
                                      controller.pdpReviewFilter.value == f;
                                  return ChoiceChip(
                                    label: Text(f),
                                    selected: selected,
                                    onSelected: (_) =>
                                        controller.pdpReviewFilter.value = f,
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ...filtered.take(5).map(
                                    (r) => Container(
                                      margin: const EdgeInsets.only(
                                        bottom: AppSpacing.sm,
                                      ),
                                      padding:
                                          const EdgeInsets.all(AppSpacing.md),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                        border:
                                            Border.all(color: AppColors.border),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                r.customerName,
                                                style: AppTextStyles.h3,
                                              ),
                                              Row(
                                                children: List.generate(
                                                  r.rating,
                                                  (_) => const Icon(
                                                    Icons.star_rounded,
                                                    size: 15,
                                                    color: AppColors.accent,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            r.comment,
                                            style: AppTextStyles.bodySecondary,
                                          ),
                                          if (r.photoUrl != null &&
                                              r.photoUrl!.isNotEmpty) ...[
                                            const SizedBox(
                                                height: AppSpacing.sm),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadius.sm,
                                              ),
                                              child: AppImage(
                                                url: r.photoUrl,
                                                width: 72,
                                                height: 72,
                                                memCacheWidth: 240,
                                              ),
                                            ),
                                          ],
                                          if (r.artisanReply != null &&
                                              r.artisanReply!.isNotEmpty) ...[
                                            const SizedBox(
                                                height: AppSpacing.xs),
                                            Text(
                                              'Balasan Bengkel: ${r.artisanReply}',
                                              style: AppTextStyles.caption
                                                  .copyWith(
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                          );
                        }),
                        Obx(() {
                          if (controller.shopRecommendations.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return _RecommendationCarousel(
                            title: 'Lainnya dari Bengkel Ini',
                            items: controller.shopRecommendations,
                            onTap: controller.openProductDetail,
                          );
                        }),
                        Obx(() {
                          if (controller.similarProducts.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return _RecommendationCarousel(
                            title: 'Produk Serupa yang Mungkin Anda Suka',
                            items: controller.similarProducts,
                            onTap: controller.openProductDetail,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
                  child: Row(
                    children: [
                      SizedBox(
                        width: AppSizes.controlHeight,
                        height: AppSizes.controlHeight,
                        child: OutlinedButton(
                          onPressed: () => controller.chatArtisan(product),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                          ),
                          child: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: '+ Keranjang',
                          variant: AppButtonVariant.outline,
                          onPressed: product.stock > 0
                              ? () => _openVariantSheet(
                                    context,
                                    controller,
                                    product,
                                    isCart: true,
                                  )
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: 'Beli Sekarang',
                          onPressed: product.stock > 0
                              ? () => _openVariantSheet(
                                    context,
                                    controller,
                                    product,
                                    isCart: false,
                                  )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openVariantSheet(
    BuildContext context,
    CatalogController controller,
    ProductModel product, {
    required bool isCart,
  }) {
    AppDialog.sheet(
      title: 'Pilih Spesifikasi',
      child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppFormatters.rupiah(controller.effectiveUnitPrice(product)),
              style: AppTextStyles.h2.copyWith(color: AppColors.accent),
            ),
            if (product.variations.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text('Variasi', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: product.variations.map((v) {
                  final selected =
                      controller.selectedVariation.value?.label == v.label;
                  return ChoiceChip(
                    label: Text(v.label),
                    selected: selected,
                    onSelected: (_) => controller.selectedVariation.value = v,
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Catatan Personalisasi (Opsional)',
                  style: AppTextStyles.h3,
                ),
                Text(
                  '${controller.personalizationLength.value}/250',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: controller.personalizationCtrl,
              maxLength: 250,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Contoh: Cat warna hitam doff, kaki kayu 15 cm',
                counterText: '',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: isCart ? 'Masukkan Keranjang' : 'Lanjut Checkout',
              variant: AppButtonVariant.accent,
              onPressed: () {
                if (isCart) {
                  controller.addToCart(product);
                } else {
                  controller.prepareCheckout(product);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HighlightRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 112,
            child: Text(label, style: AppTextStyles.caption),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCarousel extends StatelessWidget {
  final String title;
  final List<ProductModel> items;
  final void Function(ProductModel) onTap;

  const _RecommendationCarousel({
    required this.title,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: AppSizes.productCardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, idx) {
              final p = items[idx];
              return SizedBox(
                width: 176,
                child: ProductCard(product: p, onTap: () => onTap(p)),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
