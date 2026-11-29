import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/order_status_badge.dart';
import '../../../data/models/complaint_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/payment_record_model.dart';
import '../../../data/models/review_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/complaint_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../../routes/app_routes.dart';

class CustomerOrdersController extends GetxController {
  final OrderRepository _orderRepo;
  final AuthRepository _authRepo;
  final ChatRepository _chatRepo;
  final ReviewRepository _reviewRepo;
  final ComplaintRepository _complaintRepo;
  final PaymentRepository _paymentRepo;

  CustomerOrdersController(
    this._orderRepo,
    this._authRepo,
    this._chatRepo,
    this._reviewRepo,
    this._complaintRepo,
    this._paymentRepo,
  );

  final orders = <OrderModel>[].obs;
  final selectedFilter = 'Semua'.obs;
  final isLoading = false.obs;
  final isUploading = false.obs;

  final activeReview = Rxn<ReviewModel>();
  final activeComplaint = Rxn<ComplaintModel>();
  final activePayment = Rxn<PaymentRecordModel>();
  final selectedPaymentMethod = PaymentMethodType.bankTransfer.obs;
  final isSubmittingFeedback = false.obs;

  static const List<String> filters = [
    'Semua',
    'Menunggu Bayar',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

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
      orders.value = await _orderRepo.fetchCustomerOrders(user.id);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadOrderExtras(OrderModel order) async {
    activeReview.value = null;
    activeComplaint.value = null;
    activePayment.value = null;
    try {
      final results = await Future.wait([
        _reviewRepo.fetchOrderReview(order.id),
        _complaintRepo.fetchOrderComplaint(order.id),
        _paymentRepo.fetchByOrderId(order.id),
      ]);
      activeReview.value = results[0] as ReviewModel?;
      activeComplaint.value = results[1] as ComplaintModel?;
      activePayment.value = results[2] as PaymentRecordModel?;
    } catch (_) {}
  }

  List<OrderModel> get filteredOrders {
    switch (selectedFilter.value) {
      case 'Menunggu Bayar':
        return orders
            .where((o) =>
                o.status == OrderStatus.waitingPayment ||
                o.status == OrderStatus.pending ||
                o.status == OrderStatus.negotiating)
            .toList();
      case 'Diproses':
        return orders
            .where((o) => o.status == OrderStatus.inProgress)
            .toList();
      case 'Dikirim':
        return orders
            .where((o) => o.status == OrderStatus.shipped)
            .toList();
      case 'Selesai':
        return orders
            .where((o) => o.status == OrderStatus.completed)
            .toList();
      default:
        return orders;
    }
  }

  Future<void> uploadPaymentProof(OrderModel order) async {
    final user = _authRepo.currentUser;
    if (user == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
    if (picked == null) return;

    isUploading.value = true;
    try {
      final bytes = await picked.readAsBytes();
      final url = await _orderRepo.uploadImage(
        bucket: 'payment-proofs',
        bytes: bytes,
        fileName: picked.name,
      );
      await _orderRepo.attachPaymentProof(orderId: order.id, proofUrl: url);
      activePayment.value = await _paymentRepo.submitPaymentRecord(
        orderId: order.id,
        customerId: user.id,
        artisanId: order.artisanId,
        amount: order.totalPrice,
        method: selectedPaymentMethod.value,
        proofUrl: url,
      );
      AppSnackbar.success(
        'Bukti pembayaran tercatat dan menunggu konfirmasi.',
      );
      await loadOrders();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> confirmOrderReceived(OrderModel order) async {
    final ok = await AppDialog.confirm(
      title: 'Konfirmasi Pesanan Diterima',
      message:
          'Pastikan produk pesanan ${order.receiptCode} sudah diterima dalam kondisi baik.',
      confirmLabel: 'Sudah Diterima',
      tone: AppDialogTone.success,
    );
    if (!ok) return;

    isSubmittingFeedback.value = true;
    try {
      await _orderRepo.updateOrder(
        orderId: order.id,
        status: OrderStatus.completed,
        deliveredAt: DateTime.now(),
      );
      await loadOrders();
      AppSnackbar.success(
        'Pesanan selesai. Anda kini dapat memberikan ulasan.',
      );
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSubmittingFeedback.value = false;
    }
  }

  Future<void> submitReview({
    required OrderModel order,
    required int rating,
    required String comment,
  }) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    if (comment.trim().isEmpty) {
      AppSnackbar.error('Isi komentar ulasan Anda.');
      return;
    }
    isSubmittingFeedback.value = true;
    try {
      activeReview.value = await _reviewRepo.createReview(
        orderId: order.id,
        productId: order.productId,
        customerId: user.id,
        artisanId: order.artisanId,
        rating: rating,
        comment: comment,
      );
      Get.back(closeOverlays: true);
      AppSnackbar.success('Terima kasih atas ulasan Anda.');
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSubmittingFeedback.value = false;
    }
  }

  Future<void> submitComplaint({
    required OrderModel order,
    required String reason,
  }) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    if (reason.trim().isEmpty) {
      AppSnackbar.error('Jelaskan kendala pesanan Anda.');
      return;
    }
    isSubmittingFeedback.value = true;
    try {
      activeComplaint.value = await _complaintRepo.createComplaint(
        orderId: order.id,
        reporterId: user.id,
        artisanId: order.artisanId,
        reason: reason,
      );
      Get.back(closeOverlays: true);
      AppSnackbar.success('Kendala dikirim ke pengrajin.');
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSubmittingFeedback.value = false;
    }
  }

  Future<void> escalateComplaintToAdmin(ComplaintModel complaint) async {
    isSubmittingFeedback.value = true;
    try {
      await _complaintRepo.escalateToAdmin(complaint.id);
      activeComplaint.value =
          await _complaintRepo.fetchOrderComplaint(complaint.orderId);
      AppSnackbar.info('Laporan diteruskan ke Admin TireCraft.');
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSubmittingFeedback.value = false;
    }
  }

  Future<void> openOrderChat(OrderModel order) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      final room = await _chatRepo.getOrCreateRoom(
        customerId: user.id,
        artisanId: order.artisanId,
        orderId: order.id,
      );
      Get.toNamed(Routes.chatDetail, arguments: room);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }
}
