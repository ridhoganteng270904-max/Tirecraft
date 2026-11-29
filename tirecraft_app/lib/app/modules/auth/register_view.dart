import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/models/user_profile_model.dart';
import 'auth_controller.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun TireCraft')),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: controller.registerFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Pilih Peran Akun', style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                Obx(
                  () => Row(
                    children: [
                      Expanded(
                        child: _RoleOption(
                          label: 'Pelanggan',
                          icon: Icons.shopping_bag_outlined,
                          selected:
                              controller.selectedRole.value == UserRole.pelanggan,
                          onTap: () =>
                              controller.selectedRole.value = UserRole.pelanggan,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _RoleOption(
                          label: 'Pengrajin',
                          icon: Icons.handyman_outlined,
                          selected:
                              controller.selectedRole.value == UserRole.pengrajin,
                          onTap: () =>
                              controller.selectedRole.value = UserRole.pengrajin,
                        ),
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
                        label: 'Nama Lengkap',
                        controller: controller.fullNameCtrl,
                        hint: 'Contoh: Budi Santoso',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama lengkap wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Email',
                        controller: controller.emailCtrl,
                        hint: 'nama@email.com',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Masukkan email yang valid'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Nomor HP / WhatsApp',
                        controller: controller.phoneCtrl,
                        hint: '0812xxxxxxxx',
                        keyboardType: TextInputType.phone,
                        validator: (v) => (v == null || v.trim().length < 9)
                            ? 'Nomor HP tidak valid'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Alamat Lengkap',
                        controller: controller.addressCtrl,
                        hint: 'Jalan, Kecamatan, Kota',
                        maxLines: 2,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Alamat wajib diisi'
                            : null,
                      ),
                      Obx(() {
                        if (controller.selectedRole.value !=
                            UserRole.pengrajin) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          children: [
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: 'Nama Bengkel / Usaha',
                              controller: controller.workshopNameCtrl,
                              hint: 'Contoh: Bengkel Ban Kreatif Tegal',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Nama bengkel wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: 'Kota / Kabupaten',
                              controller: controller.workshopCityCtrl,
                              hint: 'Contoh: Kota Tegal',
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: AppSpacing.md),
                      Obx(
                        () => AppTextField(
                          label: 'Kata Sandi',
                          controller: controller.passwordCtrl,
                          hint: 'Minimal 6 karakter',
                          obscureText: controller.obscurePassword.value,
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Minimal 6 karakter'
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Obx(
                        () => AppButton(
                          label: 'Daftar Akun',
                          variant: AppButtonVariant.accent,
                          isLoading: controller.isLoading.value,
                          onPressed: controller.register,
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
  }
}

class _RoleOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        height: AppSpacing.minTouchTarget,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.surface : AppColors.textPrimary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  color: selected ? AppColors.surface : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
