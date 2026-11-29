import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/error_mapper.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/models/complaint_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/payment_record_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/complaint_repository.dart';
import '../../data/repositories/payment_repository.dart';
import '../../routes/app_routes.dart';

class AdminController extends GetxController {
  final AdminRepository _adminRepo;
  final AuthRepository _authRepo;
  final ComplaintRepository _complaintRepo;
  final PaymentRepository _paymentRepo;

  AdminController(
    this._adminRepo,
    this._authRepo,
    this._complaintRepo,
    this._paymentRepo,
  );

  final currentIndex = 0.obs;
  final isLoading = false.obs;

  final users = <UserProfileModel>[].obs;
  final products = <ProductModel>[].obs;
  final orders = <OrderModel>[].obs;
  final complaints = <ComplaintModel>[].obs;
  final payments = <PaymentRecordModel>[].obs;

  double get totalConfirmedAmount => payments
      .where((p) => p.status == PaymentRecordStatus.confirmed)
      .fold<double>(0, (sum, p) => sum + p.amount);

  int get pendingPaymentsCount => payments
      .where((p) => p.status == PaymentRecordStatus.pendingConfirmation)
      .length;

  @override
  void onInit() {
    super.onInit();
    loadAllData();
  }

  Future<void> loadAllData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _adminRepo.fetchAllUsers(),
        _adminRepo.fetchAllProducts(),
        _adminRepo.fetchAllOrders(),
        _complaintRepo.fetchAllComplaints(),
        _paymentRepo.fetchAllForAdmin(),
      ]);
      users.value = results[0] as List<UserProfileModel>;
      products.value = results[1] as List<ProductModel>;
      orders.value = results[2] as List<OrderModel>;
      complaints.value = results[3] as List<ComplaintModel>;
      payments.value = results[4] as List<PaymentRecordModel>;
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleUserStatus(UserProfileModel user, bool active) async {
    try {
      await _adminRepo.toggleUserActive(user.id, active);
      AppSnackbar.success(
        'Status ${user.fullName} diubah menjadi ${active ? 'Aktif' : 'Nonaktif'}.',
      );
      await loadAllData();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  Future<void> toggleArtisanVerified(
    UserProfileModel user,
    bool verified,
  ) async {
    try {
      await _adminRepo.toggleArtisanVerified(user.id, verified);
      AppSnackbar.success(
        '${user.displayArtisanName} ${verified ? 'Terverifikasi' : 'Belum Terverifikasi'}.',
      );
      await loadAllData();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  Future<void> confirmPaymentAsAdmin(PaymentRecordModel payment) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    final ok = await AppDialog.confirm(
      title: 'Konfirmasi Pembayaran',
      message:
          'Konfirmasi transfer untuk pesanan ${payment.receiptCode ?? '-'}?',
      confirmLabel: 'Konfirmasi',
      tone: AppDialogTone.success,
    );
    if (!ok) return;

    try {
      await _paymentRepo.confirmPayment(
        paymentId: payment.id,
        orderId: payment.orderId,
        confirmerId: user.id,
      );
      AppSnackbar.success('Pembayaran terkonfirmasi.');
      await loadAllData();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  void promptResolveComplaint(ComplaintModel complaint) {
    final ctrl = TextEditingController(text: complaint.adminResolution ?? '');
    AppDialog.sheet(
      title: 'Selesaikan Komplain',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Keputusan / Solusi Admin',
            controller: ctrl,
            hint: 'Tuliskan langkah penyelesaian yang disepakati',
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Tandai Selesai',
            variant: AppButtonVariant.accent,
            onPressed: () async {
              Get.back();
              try {
                await _complaintRepo.resolveAsAdmin(
                  complaintId: complaint.id,
                  resolution: ctrl.text.trim().isEmpty
                      ? 'Diselesaikan oleh Admin.'
                      : ctrl.text,
                );
                AppSnackbar.success('Komplain diselesaikan.');
                await loadAllData();
              } catch (e) {
                AppSnackbar.error(ErrorMapper.parse(e));
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> logout() async {
    final ok = await AppDialog.confirm(
      title: 'Keluar Akun',
      message: 'Anda yakin ingin keluar dari panel Admin?',
      confirmLabel: 'Keluar',
      tone: AppDialogTone.info,
    );
    if (!ok) return;
    await _authRepo.signOut();
    Get.offAllNamed(Routes.login);
  }
}
