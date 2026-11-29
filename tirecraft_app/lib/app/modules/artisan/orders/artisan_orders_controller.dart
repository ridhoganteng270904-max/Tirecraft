import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/order_status_badge.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/payment_record_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../routes/app_routes.dart';

class ArtisanOrdersController extends GetxController {
  final OrderRepository _orderRepo;
  final AuthRepository _authRepo;
  final ChatRepository _chatRepo;
  final PaymentRepository _paymentRepo;

  ArtisanOrdersController(
    this._orderRepo,
    this._authRepo,
    this._chatRepo,
    this._paymentRepo,
  );

  static const List<String> filters = [
    'Semua',
    'Perlu Tindakan',
    'Diproses',
    'Selesai',
  ];

  final orders = <OrderModel>[].obs;
  final paymentRecords = <PaymentRecordModel>[].obs;
  final selectedFilter = 'Semua'.obs;
  final isLoading = false.obs;
  final isUpdating = false.obs;

  int get pendingCount => orders
      .where((o) =>
          o.status == OrderStatus.pending ||
          o.status == OrderStatus.negotiating ||
          o.status == OrderStatus.waitingPayment)
      .length;

  int get inProgressCount => orders
      .where((o) =>
          o.status == OrderStatus.inProgress ||
          o.status == OrderStatus.shipped)
      .length;

  double get confirmedRevenue => paymentRecords
      .where((p) => p.status == PaymentRecordStatus.confirmed)
      .fold<double>(0, (sum, p) => sum + p.amount);

  double get pendingPaymentTotal => paymentRecords
      .where((p) => p.status == PaymentRecordStatus.pendingConfirmation)
      .fold<double>(0, (sum, p) => sum + p.amount);

  PaymentRecordModel? paymentForOrder(String orderId) {
    for (final p in paymentRecords) {
      if (p.orderId == orderId) return p;
    }
    return null;
  }

  List<OrderModel> get filteredOrders {
    switch (selectedFilter.value) {
      case 'Perlu Tindakan':
        return orders
            .where((o) =>
                o.status == OrderStatus.pending ||
                o.status == OrderStatus.negotiating ||
                o.status == OrderStatus.waitingPayment)
            .toList();
      case 'Diproses':
        return orders
            .where((o) =>
                o.status == OrderStatus.inProgress ||
                o.status == OrderStatus.shipped)
            .toList();
      case 'Selesai':
        return orders
            .where((o) => o.status == OrderStatus.completed)
            .toList();
      default:
        return orders;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _orderRepo.fetchArtisanOrders(user.id),
        _paymentRepo.fetchForArtisan(user.id),
      ]);
      orders.value = results[0] as List<OrderModel>;
      paymentRecords.value = results[1] as List<PaymentRecordModel>;
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmOrderPayment(
    OrderModel order,
    PaymentRecordModel payment,
  ) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    final ok = await AppDialog.confirm(
      title: 'Konfirmasi Pembayaran',
      message:
          'Pastikan dana transfer telah masuk. Pesanan ${order.receiptCode} akan berstatus Sedang Dikerjakan.',
      confirmLabel: 'Konfirmasi',
      tone: AppDialogTone.success,
    );
    if (!ok) return;

    isUpdating.value = true;
    try {
      await _paymentRepo.confirmPayment(
        paymentId: payment.id,
        orderId: order.id,
        confirmerId: user.id,
      );
      AppSnackbar.success('Pembayaran terkonfirmasi dan pesanan diproses.');
      await loadOrders();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> setCustomPriceAndRequestPayment(
    OrderModel order,
    String rawPrice,
  ) async {
    final parsed = double.tryParse(rawPrice.replaceAll('.', '').trim());
    if (parsed == null || parsed <= 0) {
      AppSnackbar.error('Masukkan nominal harga yang valid.');
      return;
    }

    isUpdating.value = true;
    try {
      await _orderRepo.updateOrder(
        orderId: order.id,
        status: OrderStatus.waitingPayment,
        totalPrice: parsed,
      );
      AppSnackbar.success('Penawaran harga dikirim ke pelanggan.');
      await loadOrders();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> updateOrderStatus(OrderModel order, OrderStatus nextStatus) async {
    isUpdating.value = true;
    try {
      await _orderRepo.updateOrder(
        orderId: order.id,
        status: nextStatus,
        deliveredAt: nextStatus == OrderStatus.completed ? DateTime.now() : null,
      );
      AppSnackbar.success('Status diubah ke ${nextStatus.label}.');
      await loadOrders();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> shipOrder({
    required OrderModel order,
    required String courierName,
    String? trackingNumber,
    String? shippingNotes,
  }) async {
    if (courierName.trim().isEmpty) {
      AppSnackbar.error('Pilih atau isi nama kurir/metode pengiriman.');
      return;
    }
    isUpdating.value = true;
    try {
      await _orderRepo.updateOrder(
        orderId: order.id,
        status: OrderStatus.shipped,
        courierName: courierName,
        trackingNumber: trackingNumber,
        shippingNotes: shippingNotes,
        shippedAt: DateTime.now(),
      );
      AppSnackbar.success('Pesanan ditandai dikirim.');
      await loadOrders();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isUpdating.value = false;
    }
  }

  void promptShipOrderDialog(OrderModel order) {
    final courierCtrl = TextEditingController(text: 'Kurir Bengkel');
    final resiCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final selectedPreset = 'Kurir Bengkel'.obs;
    const presets = [
      'Kurir Bengkel',
      'JNE Cargo',
      'J&T Cargo',
      'Ambil di Bengkel',
    ];

    AppDialog.sheet(
      title: 'Kirim Pesanan',
      child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: presets.map((p) {
                final active = selectedPreset.value == p;
                return ChoiceChip(
                  label: Text(p),
                  selected: active,
                  onSelected: (_) {
                    selectedPreset.value = p;
                    courierCtrl.text = p;
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Kurir / Metode Pengiriman',
              controller: courierCtrl,
              hint: 'Contoh: JNE Cargo / Kurir Bengkel',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nomor Resi (Opsional)',
              controller: resiCtrl,
              hint: 'Isi nomor resi ekspedisi jika ada',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Catatan Pengiriman (Opsional)',
              controller: notesCtrl,
              hint: 'Contoh: Estimasi tiba 2-3 hari kerja',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Konfirmasi Kirim',
              variant: AppButtonVariant.accent,
              onPressed: () {
                Get.back();
                shipOrder(
                  order: order,
                  courierName: courierCtrl.text,
                  trackingNumber: resiCtrl.text,
                  shippingNotes: notesCtrl.text,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> uploadProgressPhoto(OrderModel order) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
    if (picked == null) return;

    isUpdating.value = true;
    try {
      final bytes = await picked.readAsBytes();
      final url = await _orderRepo.uploadImage(
        bucket: 'evidence-images',
        bytes: bytes,
        fileName: picked.name,
      );
      await _orderRepo.appendProgressPhoto(order: order, photoUrl: url);
      AppSnackbar.success('Foto progres diunggah.');
      await loadOrders();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> openChatWithCustomer(OrderModel order) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      final room = await _chatRepo.getOrCreateRoom(
        customerId: order.customerId,
        artisanId: user.id,
        orderId: order.id,
      );
      Get.toNamed(Routes.chatDetail, arguments: room);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  void promptCustomPriceDialog(OrderModel order) {
    final priceCtrl = TextEditingController(
      text: order.totalPrice > 0 ? order.totalPrice.toStringAsFixed(0) : '',
    );
    AppDialog.sheet(
      title: 'Tetapkan Harga Custom',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Harga Kesepakatan (Rp)',
            controller: priceCtrl,
            hint: 'Contoh: 375000',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Kirim Penawaran',
            variant: AppButtonVariant.accent,
            onPressed: () {
              Get.back();
              setCustomPriceAndRequestPayment(order, priceCtrl.text);
            },
          ),
        ],
      ),
    );
  }
}
