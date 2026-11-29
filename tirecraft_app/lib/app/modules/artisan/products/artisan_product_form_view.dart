import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/product_model.dart';
import 'artisan_products_controller.dart';

class ArtisanProductFormView extends StatelessWidget {
  const ArtisanProductFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ArtisanProductsController>();
    final isEdit = controller.editingProduct != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Obx(() {
                      final existing = controller.existingMediaUrls;
                      final picked = controller.pickedNewImages;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Foto Produk (${controller.totalPhotoCount}/5)',
                                style: AppTextStyles.h3,
                              ),
                              TextButton.icon(
                                onPressed: controller.pickPhotos,
                                icon: const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 18,
                                ),
                                label: const Text('Tambah Foto'),
                              ),
                            ],
                          ),
                          if (controller.totalPhotoCount == 0)
                            Container(
                              height: 92,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                'Belum ada foto. Ketuk Tambah Foto (maks 5).',
                                style: AppTextStyles.caption,
                              ),
                            )
                          else
                            SizedBox(
                              height: 92,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  ...List.generate(existing.length, (i) {
                                    return _PhotoTile(
                                      isCover: i == 0,
                                      onRemove: () =>
                                          controller.removeExistingPhoto(i),
                                      child: AppImage(
                                        url: existing[i],
                                        width: 88,
                                        height: 88,
                                        memCacheWidth: 240,
                                      ),
                                    );
                                  }),
                                  ...List.generate(picked.length, (i) {
                                    return _PhotoTile(
                                      isCover: existing.isEmpty && i == 0,
                                      onRemove: () =>
                                          controller.removeNewPhoto(i),
                                      child: FutureBuilder<Uint8List>(
                                        future: picked[i].readAsBytes(),
                                        builder: (_, snap) {
                                          if (!snap.hasData) {
                                            return const SizedBox(
                                              width: 88,
                                              height: 88,
                                            );
                                          }
                                          return Image.memory(
                                            snap.data!,
                                            width: 88,
                                            height: 88,
                                            fit: BoxFit.cover,
                                          );
                                        },
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                        ],
                      );
                    }),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Nama Produk',
                      controller: controller.nameCtrl,
                      hint: 'Contoh: Pot Bunga Ban Ukir Cat Terakota',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama produk wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Kategori',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        initialValue: controller.selectedCategory.value,
                        items: ArtisanProductsController.categoryOptions
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) controller.selectedCategory.value = v;
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Harga Jual (Rp)',
                            controller: controller.priceCtrl,
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                (double.tryParse(v ?? '') == null)
                                    ? 'Harga tidak valid'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppTextField(
                            label: 'Harga Sebelum Diskon',
                            controller: controller.originalPriceCtrl,
                            hint: 'Opsional (untuk promo)',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Stok',
                            controller: controller.stockCtrl,
                            keyboardType: TextInputType.number,
                            validator: (v) => (int.tryParse(v ?? '') == null)
                                ? 'Stok tidak valid'
                                : null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppTextField(
                            label: 'Estimasi Proses',
                            controller: controller.processingDaysCtrl,
                            suffixText: 'hari',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Ketersediaan Pengerjaan',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    Obx(
                      () => Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Siap Kirim'),
                            selected: controller.fulfillmentType.value ==
                                FulfillmentType.readyStock,
                            onSelected: (_) => controller.fulfillmentType
                                .value = FulfillmentType.readyStock,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          ChoiceChip(
                            label: const Text('Pre-Order'),
                            selected: controller.fulfillmentType.value ==
                                FulfillmentType.madeToOrder,
                            onSelected: (_) => controller.fulfillmentType
                                .value = FulfillmentType.madeToOrder,
                          ),
                        ],
                      ),
                    ),
                    Obx(
                      () => SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Bisa Pesan Custom Ukuran'),
                        value: controller.isCustomizable.value,
                        onChanged: (v) => controller.isCustomizable.value = v,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Diameter (Opsional)',
                            controller: controller.diameterCtrl,
                            suffixText: 'cm',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppTextField(
                            label: 'Tinggi (Opsional)',
                            controller: controller.heightCtrl,
                            suffixText: 'cm',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Bahan Utama (Sorotan)',
                      controller: controller.materialsCtrl,
                      hint: 'Contoh: Ban SUV R16, Kaca Tempered 6mm',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Kota Produksi',
                            controller: controller.productionCityCtrl,
                            hint: 'Contoh: Kota Tegal',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppTextField(
                            label: 'Gaya Desain',
                            controller: controller.styleCtrl,
                            hint: 'Minimalis / Rustic',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Alamat Bengkel Produksi',
                      controller: controller.productionAddressCtrl,
                      maxLines: 2,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Deskripsi Produk',
                      controller: controller.descCtrl,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Variasi (Opsional)',
                                  style: AppTextStyles.h3),
                              TextButton(
                                onPressed: controller.promptAddVariation,
                                child: const Text('+ Tambah'),
                              ),
                            ],
                          ),
                          if (controller.variations.isNotEmpty)
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              children: controller.variations
                                  .map(
                                    (v) => InputChip(
                                      label: Text(
                                        '${v.label} (${v.priceDelta >= 0 ? '+' : ''}${v.priceDelta.toStringAsFixed(0)})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      onDeleted: () =>
                                          controller.variations.remove(v),
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Obx(() {
                      final hasVideo = controller.pickedNewVideo.value != null ||
                          (controller.videoUrl.value ?? '').isNotEmpty;
                      return Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: hasVideo
                                  ? 'Video Terpasang (Ganti)'
                                  : 'Video Produk (Opsional)',
                              variant: AppButtonVariant.outline,
                              icon: Icons.videocam_outlined,
                              onPressed: controller.pickVideo,
                            ),
                          ),
                          if (hasVideo) ...[
                            const SizedBox(width: AppSpacing.sm),
                            IconButton(
                              onPressed: controller.clearVideo,
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.danger,
                              ),
                              tooltip: 'Hapus Video',
                            ),
                          ],
                        ],
                      );
                    }),
                    const SizedBox(height: AppSpacing.xl),
                    Obx(
                      () => AppButton(
                        label: isEdit ? 'Simpan Perubahan' : 'Simpan Produk',
                        variant: AppButtonVariant.accent,
                        isLoading: controller.isSaving.value,
                        onPressed: controller.saveProduct,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final bool isCover;
  final VoidCallback onRemove;
  final Widget child;

  const _PhotoTile({
    required this.isCover,
    required this.onRemove,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: AppSpacing.sm),
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: isCover ? AppColors.accent : AppColors.border,
          width: isCover ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          if (isCover)
            Positioned(
              left: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'Sampul',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 9,
                    color: AppColors.surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          Positioned(
            right: 2,
            top: 2,
            child: InkWell(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: AppColors.surface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
