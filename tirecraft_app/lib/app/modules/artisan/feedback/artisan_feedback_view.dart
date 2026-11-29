import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state_widget.dart';
import 'artisan_feedback_controller.dart';

class ArtisanFeedbackView extends GetView<ArtisanFeedbackController> {
  const ArtisanFeedbackView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ulasan & Komplain'),
          bottom: const TabBar(
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.accent,
            tabs: [
              Tab(text: 'Ulasan Pembeli'),
              Tab(text: 'Komplain Masuk'),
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
                controller.reviews.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.star_border_rounded,
                        title: 'Belum Ada Ulasan',
                        message: 'Ulasan dari pembeli akan tampil di sini.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: controller.reviews.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (_, idx) {
                          final r = controller.reviews[idx];
                          return Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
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
                                    Text(
                                      r.customerName,
                                      style: AppTextStyles.h3,
                                    ),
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
                                Text(r.comment, style: AppTextStyles.body),
                                if (r.artisanReply != null &&
                                    r.artisanReply!.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'Balasan Anda: ${r.artisanReply}',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                AppButton(
                                  label: r.artisanReply == null
                                      ? 'Balas Ulasan'
                                      : 'Ubah Balasan',
                                  variant: AppButtonVariant.outline,
                                  onPressed: () =>
                                      controller.promptReplyReview(r),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                controller.complaints.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.check_circle_outline_rounded,
                        title: 'Tidak Ada Komplain',
                        message: 'Belum ada laporan kendala dari pembeli.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: controller.complaints.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (_, idx) {
                          final c = controller.complaints[idx];
                          return Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: c.status.color),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.status.label,
                                  style: AppTextStyles.caption.copyWith(
                                    color: c.status.color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  c.reporterName ?? 'Pelanggan',
                                  style: AppTextStyles.h3,
                                ),
                                const SizedBox(height: 4),
                                Text(c.reason, style: AppTextStyles.body),
                                if (c.artisanNote != null) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'Tanggapan Anda: ${c.artisanNote}',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                AppButton(
                                  label: 'Tanggapi Kendala',
                                  variant: AppButtonVariant.outline,
                                  onPressed: () =>
                                      controller.promptRespondComplaint(c),
                                ),
                              ],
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
