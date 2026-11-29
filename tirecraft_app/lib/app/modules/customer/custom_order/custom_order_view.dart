import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../routes/app_routes.dart';
import 'custom_order_controller.dart';

class CustomOrderView extends StatelessWidget {
  const CustomOrderView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CustomOrderController>();

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl * 2,
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Konsultasikan kebutuhan custom via AI atau Chat pengrajin sebelum sepakat harga.',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            Obx(() {
              if (controller.isLoadingArtisans.value) {
                return const LinearProgressIndicator(color: AppColors.accent);
              }
              final chosen = controller.selectedArtisan.value;
              return Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: chosen == null
                        ? AppColors.accent.withValues(alpha: 0.45)
                        : AppColors.border,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      onTap: () => _openArtisanPicker(controller),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: AppColors.primary,
                            child: Icon(
                              Icons.storefront_rounded,
                              color: AppColors.surface,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bengkel Tujuan',
                                  style: AppTextStyles.caption,
                                ),
                                Text(
                                  chosen?.displayName ??
                                      'Belum memilih bengkel',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.h3,
                                ),
                                if (chosen != null)
                                  Text(
                                    '${chosen.city}'
                                    '${chosen.minServicePrice != null ? ' | Jasa mulai ${AppFormatters.rupiah(chosen.minServicePrice!)}' : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption,
                                  )
                                else
                                  Text(
                                    'Jelajahi bengkel di katalog atau cari langsung.',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption,
                                  ),
                              ],
                            ),
                          ),
                          if (chosen != null)
                            TextButton(
                              onPressed: () => Get.toNamed(
                                Routes.shopfront,
                                arguments: chosen.id,
                              ),
                              child: const Text('Profil'),
                            ),
                          const Icon(
                            Icons.swap_horiz_rounded,
                            color: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                    if (chosen == null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Cari Bengkel',
                              variant: AppButtonVariant.outline,
                              icon: Icons.search_rounded,
                              onPressed: () => _openArtisanPicker(controller),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              label: 'Jelajah Katalog',
                              variant: AppButtonVariant.accent,
                              icon: Icons.storefront_outlined,
                              onPressed: controller.browseWorkshopsInCatalog,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: AppSpacing.md),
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
                  AppTextField(
                    label: 'Nama Barang / Ide Kerajinan',
                    controller: controller.itemNameCtrl,
                    hint: 'Contoh: Meja Kopi Ban Bekas',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama barang wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Diameter',
                          controller: controller.diameterCtrl,
                          hint: '70',
                          suffixText: 'cm',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppTextField(
                          label: 'Panjang',
                          controller: controller.lengthCtrl,
                          hint: '70',
                          suffixText: 'cm',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppTextField(
                          label: 'Tinggi',
                          controller: controller.heightCtrl,
                          hint: '45',
                          suffixText: 'cm',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Catatan Desain',
                    controller: controller.notesCtrl,
                    hint: 'Contoh: Pakai kaca di atas dan tali rami di samping',
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Alamat Pengiriman',
                    controller: controller.addressCtrl,
                    hint: 'Alamat lengkap tujuan',
                    maxLines: 2,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Alamat pengiriman wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Obx(() {
                    final bytes = controller.referenceBytes.value;
                    return InkWell(
                      onTap: controller.pickReferenceImage,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.bgPrimary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: bytes != null
                            ? Column(
                                children: [
                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                    child: Image.memory(
                                      bytes,
                                      height: 140,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    'Ketuk untuk mengganti foto referensi',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    'Unggah Foto Referensi (Opsional)',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Obx(
              () => AppButton(
                label: 'Tanya Estimasi Bahan & Harga (AI)',
                variant: AppButtonVariant.outline,
                icon: Icons.auto_awesome_outlined,
                isLoading: controller.isEstimatingAi.value,
                onPressed: controller.askAiEstimate,
              ),
            ),
            Obx(() {
              final est = controller.aiEstimate.value;
              if (est == null) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(top: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.5),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REKOMENDASI GEMINI AI',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Ban Cocok: ${est.recommendedTireType}',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Material Pendukung: ${est.supportingMaterials.join(", ")}',
                      style: AppTextStyles.bodySecondary,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Estimasi Biaya: ${est.estimatedPriceRange}',
                      style: AppTextStyles.price,
                    ),
                    Text(
                      'Estimasi Durasi: ${est.estimatedDays}',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Salin Ringkasan ke Catatan',
                      variant: AppButtonVariant.outline,
                      onPressed: controller.applyAiBriefToNotes,
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: AppSpacing.md),
            Obx(
              () => AppButton(
                label: 'Tanya Pengrajin via Chat Dulu',
                variant: AppButtonVariant.accent,
                icon: Icons.chat_bubble_outline_rounded,
                isLoading: controller.isOpeningChat.value,
                onPressed: controller.consultViaChat,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(
              () => AppButton(
                label: 'Kirim Pengajuan Langsung',
                isLoading: controller.isSubmitting.value,
                onPressed: controller.submitCustomOrder,
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _openArtisanPicker(CustomOrderController controller) {
    final searchCtrl =
        TextEditingController(text: controller.artisanSearchQuery.value);
    AppDialog.sheet(
      title: 'Pilih Bengkel Tujuan',
      child: Obx(() {
        final list = controller.filteredArtisans;
        final cities = controller.availableCities;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: AppSizes.controlHeight,
              child: TextField(
                controller: searchCtrl,
                onChanged: (v) => controller.artisanSearchQuery.value = v,
                decoration: InputDecoration(
                  hintText: 'Cari nama bengkel atau kota...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: controller.artisanSearchQuery.value.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            searchCtrl.clear();
                            controller.artisanSearchQuery.value = '';
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: AppSizes.chipHeight + 2,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cities.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (_, idx) {
                  final city = cities[idx];
                  final selected = controller.artisanCityFilter.value == city;
                  return ChoiceChip(
                    label: Text(city),
                    selected: selected,
                    onSelected: (_) => controller.artisanCityFilter.value = city,
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Rating Tertinggi'),
                  selected: controller.artisanSortMode.value == 'rating',
                  onSelected: (_) =>
                      controller.artisanSortMode.value = 'rating',
                ),
                const SizedBox(width: AppSpacing.xs),
                ChoiceChip(
                  label: const Text('Jasa Termurah'),
                  selected: controller.artisanSortMode.value == 'cheapest',
                  onSelected: (_) =>
                      controller.artisanSortMode.value = 'cheapest',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'Tidak ada bengkel yang cocok dengan filter.',
                          style: AppTextStyles.bodySecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, idx) {
                        final a = list[idx];
                        final isSelected =
                            controller.selectedArtisan.value?.id == a.id;
                        final ratingText = a.reviewCount > 0
                            ? 'Rating ${a.ratingAvg.toStringAsFixed(1)}'
                            : 'Bengkel Baru';
                        final priceText = a.minServicePrice != null
                            ? 'Mulai ${AppFormatters.rupiah(a.minServicePrice!)}'
                            : 'Lihat Etalase';
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.primary,
                            child: Icon(
                              Icons.storefront_rounded,
                              color: AppColors.surface,
                            ),
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  a.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.h3,
                                ),
                              ),
                              if (a.isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 14,
                                  color: AppColors.success,
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            '${a.city} | $ratingText | $priceText',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle,
                                  color: AppColors.accent,
                                )
                              : null,
                          onTap: () {
                            controller.selectedArtisan.value = a;
                            Get.back();
                          },
                        );
                      },
                    ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Bandingkan Bengkel di Katalog',
              variant: AppButtonVariant.outline,
              icon: Icons.storefront_outlined,
              onPressed: () {
                Get.back();
                controller.browseWorkshopsInCatalog();
              },
            ),
          ],
        );
      }),
    );
  }
}
