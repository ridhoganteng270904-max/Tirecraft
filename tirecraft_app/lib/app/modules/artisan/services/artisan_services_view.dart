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
import 'artisan_services_controller.dart';

class ArtisanServicesView extends StatelessWidget {
  const ArtisanServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ArtisanServicesController>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: AppButton(
            label: 'Tambah Informasi Layanan',
            icon: Icons.add_rounded,
            onPressed: () => _openAddDialog(context, controller),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            if (controller.services.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.handyman_outlined,
                title: 'Belum Ada Layanan Jasa',
                message:
                    'Tambahkan layanan custom yang Anda tawarkan, misalnya pembuatan meja atau pot ban.',
                actionLabel: 'Tambah Layanan',
                onAction: () => _openAddDialog(context, controller),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl * 2,
              ),
              itemCount: controller.services.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, idx) {
                final s = controller.services[idx];
                return Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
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
                                s.description!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                s.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySecondary,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Mulai ${AppFormatters.rupiah(s.basePrice)} (Estimasi ${s.estimatedDays} hari)',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => controller.deleteService(s.id),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  void _openAddDialog(
    BuildContext context,
    ArtisanServicesController controller,
  ) {
    AppDialog.sheet(
      title: 'Tambah Layanan Jasa',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Judul Layanan',
            controller: controller.titleCtrl,
            hint: 'Contoh: Pembuatan Meja & Kursi Ban Custom',
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Deskripsi',
            controller: controller.descCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Harga Mulai (Rp)',
                  controller: controller.basePriceCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppTextField(
                  label: 'Estimasi (Hari)',
                  controller: controller.estDaysCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Obx(
            () => AppButton(
              label: 'Simpan Layanan',
              isLoading: controller.isSaving.value,
              onPressed: controller.addService,
            ),
          ),
        ],
      ),
    );
  }
}
