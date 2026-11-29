import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/error_mapper.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../routes/app_routes.dart';

class ChatController extends GetxController {
  final ChatRepository _chatRepo;
  final AuthRepository _authRepo;
  final OrderRepository _orderRepo;

  ChatController(this._chatRepo, this._authRepo, this._orderRepo);

  final rooms = <ChatRoomModel>[].obs;
  final Rxn<UserProfileModel> currentProfile = Rxn<UserProfileModel>();
  final isLoadingRooms = false.obs;
  final isSending = false.obs;
  final isProcessingOffer = false.obs;
  final messageCtrl = TextEditingController();

  static const List<String> artisanQuickReplies = [
    'Bisa custom ukuran sesuai permintaan.',
    'Estimasi pengerjaan 4–6 hari kerja.',
    'Bisa kirim foto referensi atau ukurannya?',
  ];

  String get currentUserId => _authRepo.currentUser?.id ?? '';
  bool get isArtisan => currentProfile.value?.role == UserRole.pengrajin;

  @override
  void onInit() {
    super.onInit();
    _initUserAndRooms();
  }

  Future<void> _initUserAndRooms() async {
    try {
      currentProfile.value = await _authRepo.fetchCurrentProfile();
    } catch (_) {}
    await loadRooms();
  }

  Future<void> loadRooms() async {
    if (currentUserId.isEmpty) return;
    isLoadingRooms.value = true;
    try {
      rooms.value = await _chatRepo.fetchUserRooms(currentUserId);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoadingRooms.value = false;
    }
  }

  void openRoom(ChatRoomModel room) {
    Get.toNamed(Routes.chatDetail, arguments: room);
  }

  Stream<List<ChatMessageModel>> streamRoomMessages(String roomId) {
    return _chatRepo.streamMessages(roomId);
  }

  Future<void> sendMessage(String roomId, {String? overrideText}) async {
    final text = (overrideText ?? messageCtrl.text).trim();
    if (text.isEmpty || currentUserId.isEmpty) return;

    isSending.value = true;
    if (overrideText == null) messageCtrl.clear();
    try {
      await _chatRepo.sendMessage(
        roomId: roomId,
        senderId: currentUserId,
        text: text,
      );
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSending.value = false;
    }
  }

  Future<void> sendCustomOffer({
    required String roomId,
    required CustomOfferPayload offer,
  }) async {
    if (currentUserId.isEmpty) return;
    isProcessingOffer.value = true;
    try {
      await _chatRepo.sendCustomOffer(
        roomId: roomId,
        senderId: currentUserId,
        offer: offer,
      );
      Get.back(closeOverlays: true);
      AppSnackbar.success('Penawaran custom dikirim.');
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isProcessingOffer.value = false;
    }
  }

  Future<void> acceptOffer({
    required ChatRoomModel room,
    required ChatMessageModel message,
    required CustomOfferPayload offer,
  }) async {
    isProcessingOffer.value = true;
    try {
      final profile = await _authRepo.fetchCurrentProfile();
      final address = (profile?.address != null && profile!.address!.isNotEmpty)
          ? profile.address!
          : 'Konfirmasi alamat via chat pengrajin';
      final order = await _chatRepo.acceptCustomOffer(
        room: room,
        offerMessage: message,
        offer: offer,
        shippingAddress: address,
        orderRepo: _orderRepo,
      );
      AppSnackbar.success('Penawaran disetujui. Silakan unggah bukti bayar.');
      Get.toNamed(Routes.orderDetail, arguments: order);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isProcessingOffer.value = false;
    }
  }

  @override
  void onClose() {
    messageCtrl.dispose();
    super.onClose();
  }
}
