import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/models/user_profile_model.dart';
import '../../routes/app_routes.dart';
import 'profile_controller.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Obx(() {
      if (controller.isLoading.value && controller.profile.value == null) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        );
      }

      final user = controller.profile.value;
      final isArtisan = user?.role == UserRole.pengrajin;

      return SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: controller.formKey,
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
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        (user?.fullName.isNotEmpty ?? false)
                            ? user!.fullName[0].toUpperCase()
                            : 'U',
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
                                  user?.fullName ?? 'Pengguna',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.h3,
                                ),
                              ),
                              if (isArtisan && (user?.isVerified ?? false)) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 16,
                                  color: AppColors.success,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Peran: ${user?.role.label ?? '-'}',
                            style: AppTextStyles.caption.copyWith(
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
              const SizedBox(height: AppSpacing.md),
              Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  side: const BorderSide(color: AppColors.border, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    if (!isArtisan)
                      _MenuTile(
                        icon: Icons.favorite_border_rounded,
                        title: 'Favorit & Bengkel Diikuti',
                        onTap: () => Get.toNamed(Routes.favorites),
                      )
                    else
                      _MenuTile(
                        icon: Icons.rate_review_outlined,
                        title: 'Ulasan & Komplain Masuk',
                        onTap: () => Get.toNamed(Routes.artisanFeedback),
                      ),
                    const Divider(height: 1),
                    _MenuTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Panduan & Syarat Ketentuan',
                      onTap: () => Get.toNamed(Routes.helpTerms),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pengaturan Akun', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Nama Lengkap',
                      controller: controller.fullNameCtrl,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Nomor HP',
                      controller: controller.phoneCtrl,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Alamat',
                      controller: controller.addressCtrl,
                      maxLines: 2,
                    ),
                    if (isArtisan) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Nama Bengkel',
                        controller: controller.workshopNameCtrl,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Kota Bengkel',
                        controller: controller.workshopCityCtrl,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Tentang Bengkel',
                        controller: controller.shopDescriptionCtrl,
                        hint: 'Ceritakan pengalaman dan keahlian bengkel Anda',
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Kebijakan Bengkel',
                        controller: controller.shopPoliciesCtrl,
                        hint: 'Aturan pengerjaan, revisi, dan pengiriman',
                        maxLines: 3,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    Obx(
                      () => AppButton(
                        label: 'Simpan Perubahan',
                        isLoading: controller.isSaving.value,
                        onPressed: controller.saveProfile,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Keluar',
                variant: AppButtonVariant.outline,
                icon: Icons.logout_rounded,
                onPressed: controller.logout,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      );
    });
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: AppSpacing.minTouchTarget,
      leading: Icon(icon, color: AppColors.primary, size: 20),
      title: Text(title, style: AppTextStyles.body),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}
