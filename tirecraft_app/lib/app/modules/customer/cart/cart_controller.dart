import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../routes/app_routes.dart';

class CartController extends GetxController {
  final CartRepository _cartRepo;
  final OrderRepository _orderRepo;
  final AuthRepository _authRepo;

  CartController(this._cartRepo, this._orderRepo, this._authRepo);

  final items = <CartItemModel>[].obs;
  final isLoading = false.obs;
  final isCheckingOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    isLoading.value = true;
    try {
      items.value = await _cartRepo.fetchCart(user.id);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, List<CartItemModel>> get groupedByShop {
    final map = <String, List<CartItemModel>>{};
    for (final item in items) {
      map.putIfAbsent(item.artisanId, () => []).add(item);
    }
    return map;
  }

  Future<void> changeQty(CartItemModel item, int delta) async {
    final next = item.quantity + delta;
    if (next <= 0) {
      await removeItem(item);
      return;
    }
    if (next > item.stock) {
      AppSnackbar.error('Jumlah melebihi stok tersedia.');
      return;
    }
    try {
      await _cartRepo.updateQuantity(item.id, next);
      await loadCart();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  Future<void> removeItem(CartItemModel item) async {
    try {
      await _cartRepo.removeItem(item.id);
      items.removeWhere((i) => i.id == item.id);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  Future<void> editShopNote(String artisanId, String? currentNote) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    final ctrl = TextEditingController(text: currentNote ?? '');
    AppDialog.sheet(
      title: 'Catatan untuk Bengkel',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Catatan Pesanan',
            controller: ctrl,
            hint: 'Contoh: Kirim hari kerja atau bungkus rapi',
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Simpan Catatan',
            variant: AppButtonVariant.accent,
            onPressed: () async {
              Get.back();
              try {
                await _cartRepo.updateShopOrderNote(
                  userId: user.id,
                  artisanId: artisanId,
                  note: ctrl.text,
                );
                await loadCart();
              } catch (e) {
                AppSnackbar.error(ErrorMapper.parse(e));
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> checkoutShopGroup(
    String artisanId,
    List<CartItemModel> shopItems,
  ) async {
    final user = _authRepo.currentUser;
    if (user == null) return;

    final profile = await _authRepo.fetchCurrentProfile();
    final addressCtrl = TextEditingController(text: profile?.address ?? '');

    AppDialog.sheet(
      title: 'Konfirmasi Alamat Pengiriman',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Alamat Lengkap',
            controller: addressCtrl,
            hint: 'Masukkan alamat pengiriman',
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Buat Pesanan Sekarang',
            variant: AppButtonVariant.accent,
            onPressed: () async {
              if (addressCtrl.text.trim().isEmpty) {
                AppSnackbar.error('Alamat pengiriman wajib diisi.');
                return;
              }
              Get.back();
              isCheckingOut.value = true;
              try {
                final created = await _orderRepo.createOrdersFromCartGroup(
                  customerId: user.id,
                  items: shopItems,
                  shippingAddress: addressCtrl.text,
                );
                await _cartRepo.clearShopItems(
                  userId: user.id,
                  artisanId: artisanId,
                );
                await loadCart();
                AppSnackbar.success(
                    'Pesanan berhasil dibuat. Silakan unggah bukti bayar.');
                if (created.isNotEmpty) {
                  Get.toNamed(Routes.orderDetail, arguments: created.first);
                }
              } catch (e) {
                AppSnackbar.error(ErrorMapper.parse(e));
              } finally {
                isCheckingOut.value = false;
              }
            },
          ),
        ],
      ),
    );
  }
}
