import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/order_status_badge.dart';
import '../../../core/widgets/order_status_stepper.dart';
import '../../../data/models/complaint_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/payment_record_model.dart';
import 'customer_orders_controller.dart';

class OrderDetailView extends StatefulWidget {
  const OrderDetailView({super.key});

  @override
  State<OrderDetailView> createState() => _OrderDetailViewState();
}

class _OrderDetailViewState extends State<OrderDetailView> {
  late final CustomerOrdersController controller;
  late final OrderModel _initialOrder;

  OrderModel get _currentOrder =>
      controller.orders.firstWhereOrNull((o) => o.id == _initialOrder.id) ??
      _initialOrder;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CustomerOrdersController>();
    _initialOrder = Get.arguments as OrderModel;
    controller.loadOrderExtras(_initialOrder);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        actions: [
          IconButton(
            onPressed: _showReceiptDialog,
            tooltip: 'Nota Pesanan',
            icon: const Icon(Icons.receipt_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final order = _currentOrder;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(order.receiptCode, style: AppTextStyles.caption),
                            OrderStatusBadge(status: order.status),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OrderStatusStepper(status: order.status),
                        const Divider(height: AppSpacing.xl),
                        Text(order.displayTitle, style: AppTextStyles.h2),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Pengrajin: ${order.artisanName ?? '-'}',
                          style: AppTextStyles.bodySecondary,
                        ),
                        if (order.selectedVariation != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Variasi: ${order.selectedVariation}',
                            style: AppTextStyles.caption,
                          ),
                        ],
                        if (order.personalizationNote != null &&
                            order.personalizationNote!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Personalisasi: ${order.personalizationNote}',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.accent),
                          ),
                        ],
                        const Divider(height: AppSpacing.xl),
                        if (order.customRequest != null) ...[
                          Text('Spesifikasi Custom', style: AppTextStyles.h3),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppFormatters.dimensions(
                              diameterCm: order.customRequest!.diameterCm,
                              lengthCm: order.customRequest!.lengthCm,
                              heightCm: order.customRequest!.heightCm,
                            ),
                            style: AppTextStyles.body,
                          ),
                          if (order.customRequest!.notes != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Catatan: ${order.customRequest!.notes}',
                              style: AppTextStyles.bodySecondary,
                            ),
                          ],
                          const Divider(height: AppSpacing.xl),
                        ],
                        Text('Alamat Pengiriman', style: AppTextStyles.h3),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          order.shippingAddress,
                          style: AppTextStyles.bodySecondary,
                        ),
                        const Divider(height: AppSpacing.xl),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Pembayaran', style: AppTextStyles.h3),
                            Text(
                              order.totalPrice > 0
                                  ? AppFormatters.rupiah(order.totalPrice)
                                  : 'Menunggu Penawaran',
                              style: AppTextStyles.h2
                                  .copyWith(color: AppColors.accent),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Obx(() {
                    final pay = controller.activePayment.value;
                    if (pay == null) return const SizedBox.shrink();
                    return Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: pay.status.color.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: pay.status.color,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Status Pembayaran: ${pay.status.label}',
                                  style: AppTextStyles.h3.copyWith(
                                    color: pay.status.color,
                                  ),
                                ),
                                Text(
                                  'Metode: ${pay.paymentMethod.label}',
                                  style: AppTextStyles.caption,
                                ),
                                if (pay.rejectionNote != null &&
                                    pay.rejectionNote!.isNotEmpty)
                                  Text(
                                    'Catatan: ${pay.rejectionNote}',
                                    style: AppTextStyles.caption
                                        .copyWith(color: AppColors.danger),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (order.progressPhotos.isNotEmpty) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Foto Progres Pengerjaan',
                            style: AppTextStyles.h3,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SizedBox(
                            height: 110,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: order.progressPhotos.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: AppSpacing.sm),
                              itemBuilder: (_, idx) => ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                child: AppImage(
                                  url: order.progressPhotos[idx],
                                  width: 110,
                                  height: 110,
                                  memCacheWidth: 320,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (order.hasShippingInfo ||
                      order.status == OrderStatus.shipped ||
                      order.status == OrderStatus.completed) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: order.status == OrderStatus.shipped
                              ? AppColors.accent.withValues(alpha: 0.45)
                              : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.local_shipping_outlined,
                                size: 18,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'Informasi Pengiriman',
                                style: AppTextStyles.h3,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Kurir / Metode: ${order.courierName ?? 'Kurir Bengkel'}',
                            style: AppTextStyles.body,
                          ),
                          if (order.trackingNumber != null &&
                              order.trackingNumber!.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Nomor Resi: ${order.trackingNumber}',
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: order.trackingNumber!),
                                    );
                                    AppSnackbar.success('Nomor resi disalin.');
                                  },
                                  icon: const Icon(Icons.copy_rounded, size: 16),
                                  label: const Text('Salin'),
                                ),
                              ],
                            ),
                          ],
                          if (order.shippingNotes != null &&
                              order.shippingNotes!.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Catatan: ${order.shippingNotes}',
                              style: AppTextStyles.bodySecondary,
                            ),
                          ],
                          if (order.shippedAt != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Dikirim: ${AppFormatters.dateShort(order.shippedAt!)}',
                              style: AppTextStyles.caption,
                            ),
                          ],
                          if (order.deliveredAt != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Diterima: ${AppFormatters.dateShort(order.deliveredAt!)}',
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.success),
                            ),
                          ],
                          if (order.status == OrderStatus.shipped) ...[
                            const SizedBox(height: AppSpacing.md),
                            AppButton(
                              label: 'Pesanan Diterima',
                              variant: AppButtonVariant.accent,
                              icon: Icons.check_circle_outline_rounded,
                              isLoading: controller.isSubmittingFeedback.value,
                              onPressed: () =>
                                  controller.confirmOrderReceived(order),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (order.status == OrderStatus.waitingPayment) ...[
                    Container(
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
                          Text(
                            'Pencatatan & Bukti Pembayaran',
                            style: AppTextStyles.h3,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Pilih metode pembayaran lalu unggah bukti bayar agar dapat dikonfirmasi oleh pengrajin atau admin.',
                            style: AppTextStyles.bodySecondary,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Obx(
                            () => Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              children: PaymentMethodType.values.map((m) {
                                final selected =
                                    controller.selectedPaymentMethod.value == m;
                                return ChoiceChip(
                                  label: Text(m.label),
                                  selected: selected,
                                  onSelected: (_) => controller
                                      .selectedPaymentMethod.value = m,
                                );
                              }).toList(),
                            ),
                          ),
                          if (order.paymentProofUrl != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: AppImage(
                                url: order.paymentProofUrl,
                                height: 160,
                                width: double.infinity,
                                memCacheWidth: 720,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          Obx(
                            () => AppButton(
                              label: order.paymentProofUrl == null
                                  ? 'Upload Bukti Bayar'
                                  : 'Ganti Bukti Bayar',
                              variant: AppButtonVariant.accent,
                              icon: Icons.upload_file_rounded,
                              isLoading: controller.isUploading.value,
                              onPressed: () =>
                                  controller.uploadPaymentProof(order),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (order.status == OrderStatus.completed) ...[
                    Obx(() {
                      final review = controller.activeReview.value;
                      if (review != null) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.md),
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
                                children: [
                                  Text('Ulasan Anda', style: AppTextStyles.h3),
                                  const Spacer(),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: AppColors.accent,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${review.rating}',
                                    style: AppTextStyles.h3
                                        .copyWith(color: AppColors.accent),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                review.comment,
                                style: AppTextStyles.bodySecondary,
                              ),
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: AppButton(
                          label: 'Beri Ulasan',
                          variant: AppButtonVariant.accent,
                          icon: Icons.star_outline_rounded,
                          onPressed: _openReviewSheet,
                        ),
                      );
                    }),
                  ],
                  Obx(() {
                    final comp = controller.activeComplaint.value;
                    if (comp != null) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: comp.status.color),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Kendala: ${comp.status.label}',
                              style: AppTextStyles.h3
                                  .copyWith(color: comp.status.color),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              comp.reason,
                              style: AppTextStyles.bodySecondary,
                            ),
                            if (comp.artisanNote != null)
                              Text(
                                'Tanggapan Pengrajin: ${comp.artisanNote}',
                                style: AppTextStyles.caption,
                              ),
                            if (comp.adminResolution != null)
                              Text(
                                'Resolusi Admin: ${comp.adminResolution}',
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.success),
                              ),
                            if (comp.status ==
                                ComplaintStatus.reportedToArtisan) ...[
                              const SizedBox(height: AppSpacing.sm),
                              AppButton(
                                label: 'Eskalasi ke Admin',
                                variant: AppButtonVariant.outline,
                                isLoading:
                                    controller.isSubmittingFeedback.value,
                                onPressed: () =>
                                    controller.escalateComplaintToAdmin(comp),
                              ),
                            ],
                          ],
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: AppButton(
                        label: 'Laporkan Kendala Pesanan',
                        variant: AppButtonVariant.outline,
                        icon: Icons.report_problem_outlined,
                        onPressed: _openComplaintSheet,
                      ),
                    );
                  }),
                  AppButton(
                    label: 'Chat Pengrajin',
                    variant: AppButtonVariant.outline,
                    icon: Icons.chat_bubble_outline_rounded,
                    onPressed: () => controller.openOrderChat(order),
                  ),
                ],
              ),
            ),
          ),
        );
        }),
      ),
    );
  }

  void _showReceiptDialog() {
    final order = _currentOrder;
    final payment = controller.activePayment.value;
    AppDialog.infoCard(
      title: 'Nota Pesanan',
      badgeLabel: order.status.label,
      badgeColor: order.status.color,
      rows: [
        MapEntry('Kode Nota', order.receiptCode),
        MapEntry('Tanggal', AppFormatters.dateShort(order.createdAt)),
        MapEntry('Item', '${order.displayTitle} (x${order.quantity})'),
        MapEntry('Bengkel', order.artisanName ?? '-'),
        MapEntry(
          'Pembayaran',
          payment?.status.label ??
              (order.paymentProofUrl != null
                  ? 'Bukti Diunggah'
                  : 'Belum Dibayar'),
        ),
      ],
      footerHighlightLabel: 'Total Transaksi',
      footerHighlightValue: order.totalPrice > 0
          ? AppFormatters.rupiah(order.totalPrice)
          : 'Menunggu Penawaran',
    );
  }

  void _openReviewSheet() {
    final commentCtrl = TextEditingController();
    final rating = 5.obs;
    AppDialog.sheet(
      title: 'Beri Ulasan Produk',
      child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => IconButton(
                  onPressed: () => rating.value = i + 1,
                  icon: Icon(
                    i < rating.value
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: AppColors.accent,
                    size: 32,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Tulis pengalaman Anda tentang hasil kerajinan',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Kirim Ulasan',
              variant: AppButtonVariant.accent,
              isLoading: controller.isSubmittingFeedback.value,
              onPressed: () => controller.submitReview(
                order: _currentOrder,
                rating: rating.value,
                comment: commentCtrl.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openComplaintSheet() {
    final reasonCtrl = TextEditingController();
    AppDialog.sheet(
      title: 'Laporkan Kendala Pesanan',
      child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Laporan pertama dikirim ke pengrajin. Jika belum ada solusi, Anda dapat eskalasi ke Admin.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Jelaskan ketidaksesuaian atau kerusakan barang',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Kirim Laporan',
              variant: AppButtonVariant.danger,
              isLoading: controller.isSubmittingFeedback.value,
              onPressed: () => controller.submitComplaint(
                order: _currentOrder,
                reason: reasonCtrl.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
