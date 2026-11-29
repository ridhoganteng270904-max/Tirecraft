import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/order_status_badge.dart';
import '../../data/models/complaint_model.dart';
import '../../data/models/payment_record_model.dart';
import '../../data/models/user_profile_model.dart';
import 'admin_controller.dart';

class AdminDashboardView extends GetView<AdminController> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const AppLogo(size: AppSizes.logoAppBar),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Panel Admin',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h2.copyWith(fontSize: 17),
                    ),
                    Text(
                      'TireCraft Admin',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: controller.loadAllData,
              tooltip: 'Muat Ulang',
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              onPressed: controller.logout,
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: controller.isLoading.value
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                )
              : IndexedStack(
                  index: controller.currentIndex.value,
                  children: [
                    _OverviewTab(controller: controller),
                    _UsersTab(controller: controller),
                    _ProductsTab(controller: controller),
                    _ComplaintsTab(controller: controller),
                  ],
                ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: (idx) => controller.currentIndex.value = idx,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Ringkasan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline_rounded),
              activeIcon: Icon(Icons.people_rounded),
              label: 'Pengguna',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2_rounded),
              label: 'Produk',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.report_problem_outlined),
              activeIcon: Icon(Icons.report_problem_rounded),
              label: 'Komplain',
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final AdminController controller;

  const _OverviewTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: controller.loadAllData,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Pengguna',
                  value: '${controller.users.length}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _KpiCard(
                  label: 'Produk',
                  value: '${controller.products.length}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _KpiCard(
                  label: 'Transaksi',
                  value: '${controller.orders.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Pembayaran Terkonfirmasi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.rupiah(controller.totalConfirmedAmount),
                        style:
                            AppTextStyles.h2.copyWith(color: AppColors.success),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '${controller.pendingPaymentsCount} Menunggu',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (controller.payments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Catatan & Konfirmasi Pembayaran', style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.sm),
            ...controller.payments.map(
              (pay) => Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pay.receiptCode ?? 'Nota Transaksi',
                            style: AppTextStyles.h3,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: pay.status.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            pay.status.label,
                            style: AppTextStyles.caption.copyWith(
                              color: pay.status.color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pay.customerName ?? '-'} ke ${pay.artisanName ?? '-'}',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          pay.paymentMethod.label,
                          style: AppTextStyles.caption,
                        ),
                        Text(
                          AppFormatters.rupiah(pay.amount),
                          style: AppTextStyles.price,
                        ),
                      ],
                    ),
                    if (pay.status == PaymentRecordStatus.pendingConfirmation) ...[
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        label: 'Konfirmasi Pembayaran',
                        variant: AppButtonVariant.accent,
                        onPressed: () => controller.confirmPaymentAsAdmin(pay),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text('Pemantauan Pesanan & Jasa', style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.md),
          if (controller.orders.isEmpty)
            const EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              title: 'Belum Ada Transaksi',
              message: 'Transaksi produk dan jasa custom akan tampil di sini.',
            )
          else
            ...controller.orders.map(
              (o) => Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${o.receiptCode} (${o.orderType.label})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        OrderStatusBadge(status: o.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(o.displayTitle, style: AppTextStyles.h3),
                    const SizedBox(height: 2),
                    Text(
                      '${o.customerName ?? '-'} ke ${o.artisanName ?? '-'}',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      o.totalPrice > 0
                          ? AppFormatters.rupiah(o.totalPrice)
                          : 'Belum ada harga final',
                      style: AppTextStyles.price,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  final AdminController controller;

  const _UsersTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller.users.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.people_outline_rounded,
        title: 'Belum Ada Pengguna',
        message: 'Data pelanggan dan pengrajin akan tampil di sini.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: controller.users.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, idx) {
        final u = controller.users[idx];
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u.fullName, style: AppTextStyles.h3),
                        Text(
                          u.workshopCity != null
                              ? '${u.role.label}, ${u.workshopCity}'
                              : u.role.label,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  if (u.role != UserRole.admin)
                    Switch(
                      value: u.isActive,
                      activeThumbColor: AppColors.success,
                      onChanged: (val) => controller.toggleUserStatus(u, val),
                    ),
                ],
              ),
              if (u.role == UserRole.pengrajin) ...[
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Verifikasi Bengkel', style: AppTextStyles.caption),
                    Switch(
                      value: u.isVerified,
                      activeThumbColor: AppColors.accent,
                      onChanged: (val) =>
                          controller.toggleArtisanVerified(u, val),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ProductsTab extends StatelessWidget {
  final AdminController controller;

  const _ProductsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller.products.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.inventory_2_outlined,
        title: 'Belum Ada Produk',
        message: 'Produk dari pengrajin akan tampil di sini.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: controller.products.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, idx) {
        final p = controller.products[idx];
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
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
                    Text(p.name, style: AppTextStyles.h3),
                    Text(
                      '${p.artisanName ?? '-'} (${p.category}, Stok ${p.stock})',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Text(AppFormatters.rupiah(p.price), style: AppTextStyles.price),
            ],
          ),
        );
      },
    );
  }
}

class _ComplaintsTab extends StatelessWidget {
  final AdminController controller;

  const _ComplaintsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller.complaints.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.check_circle_outline_rounded,
        title: 'Tidak Ada Komplain',
        message: 'Laporan kendala pesanan akan tampil di sini.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: controller.complaints.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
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
                '${c.reporterName ?? 'Pelanggan'} ke ${c.artisanName ?? 'Pengrajin'}',
                style: AppTextStyles.h3,
              ),
              const SizedBox(height: 4),
              Text(c.reason, style: AppTextStyles.body),
              if (c.artisanNote != null)
                Text(
                  'Tanggapan Pengrajin: ${c.artisanNote}',
                  style: AppTextStyles.caption,
                ),
              if (c.adminResolution != null)
                Text(
                  'Resolusi Admin: ${c.adminResolution}',
                  style:
                      AppTextStyles.caption.copyWith(color: AppColors.success),
                ),
              if (c.status != ComplaintStatus.resolved) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Selesaikan Komplain',
                  variant: AppButtonVariant.accent,
                  onPressed: () => controller.promptResolveComplaint(c),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;

  const _KpiCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppTextStyles.h1),
        ],
      ),
    );
  }
}
