import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/product_model.dart';
import 'catalog_controller.dart';

class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CatalogController>();
    final product = Get.arguments as ProductModel;
    final unitPrice = controller.effectiveUnitPrice(product);

    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Pesanan')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Text(product.name, style: AppTextStyles.h3),
                    if (controller.selectedVariation.value != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Variasi: ${controller.selectedVariation.value!.label}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                    if (controller.personalizationCtrl.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Personalisasi: ${controller.personalizationCtrl.text}',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.accent),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${AppFormatters.rupiah(unitPrice)} / item',
                      style: AppTextStyles.bodySecondary,
                    ),
                    const Divider(height: AppSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Jumlah Pesanan', style: AppTextStyles.body),
                        Obx(
                          () => Row(
                            children: [
                              IconButton(
                                onPressed: controller.checkoutQty.value > 1
                                    ? () => controller.checkoutQty.value--
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                '${controller.checkoutQty.value}',
                                style: AppTextStyles.h3,
                              ),
                              IconButton(
                                onPressed:
                                    controller.checkoutQty.value < product.stock
                                        ? () => controller.checkoutQty.value++
                                        : null,
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Alamat Pengiriman',
                      controller: controller.checkoutAddressCtrl,
                      hint: 'Masukkan alamat lengkap penerima',
                      maxLines: 2,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Catatan Tambahan (Opsional)',
                      controller: controller.checkoutNotesCtrl,
                      hint: 'Misal: patokan rumah atau jam antar',
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Pembayaran', style: AppTextStyles.h3),
                      Text(
                        AppFormatters.rupiah(
                          unitPrice * controller.checkoutQty.value,
                        ),
                        style: AppTextStyles.h2.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Obx(
                () => AppButton(
                  label: 'Buat Pesanan',
                  isLoading: controller.isSubmittingOrder.value,
                  onPressed: () => controller.submitOrder(product),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
