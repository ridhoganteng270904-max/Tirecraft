import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../data/models/ai_estimate_model.dart';
import '../../../data/models/artisan_summary_model.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/ai_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../routes/app_routes.dart';
import '../catalog/catalog_controller.dart';
import '../shell/customer_shell_controller.dart';

class CustomOrderController extends GetxController {
  final ServiceRepository _serviceRepo;
  final OrderRepository _orderRepo;
  final AiRepository _aiRepo;
  final AuthRepository _authRepo;
  final ChatRepository _chatRepo;

  CustomOrderController(
    this._serviceRepo,
    this._orderRepo,
    this._aiRepo,
    this._authRepo,
    this._chatRepo,
  );

  final formKey = GlobalKey<FormState>();
  final itemNameCtrl = TextEditingController();
  final diameterCtrl = TextEditingController();
  final lengthCtrl = TextEditingController();
  final heightCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  final addressCtrl = TextEditingController();

  final artisans = <ArtisanSummaryModel>[].obs;
  final selectedArtisan = Rxn<ArtisanSummaryModel>();
  final artisanSearchQuery = ''.obs;
  final artisanCityFilter = 'Semua'.obs;
  final artisanSortMode = 'rating'.obs; // 'rating' | 'cheapest'
  final referenceBytes = Rxn<Uint8List>();
  final referenceFileName = RxnString();
  final aiEstimate = Rxn<AiEstimateModel>();

  final isLoadingArtisans = false.obs;
  final isEstimatingAi = false.obs;
  final isSubmitting = false.obs;
  final isOpeningChat = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadArtisans();
    _prefillAddress();
  }

  List<String> get availableCities {
    final cities = artisans
        .map((a) => a.city)
        .where((c) => c.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['Semua', ...cities];
  }

  List<ArtisanSummaryModel> get filteredArtisans {
    final q = artisanSearchQuery.value.trim().toLowerCase();
    final city = artisanCityFilter.value;
    final list = artisans.where((a) {
      if (city != 'Semua' && a.city != city) return false;
      if (q.isEmpty) return true;
      return a.displayName.toLowerCase().contains(q) ||
          a.city.toLowerCase().contains(q);
    }).toList();

    list.sort((a, b) {
      if (artisanSortMode.value == 'cheapest') {
        final pa = a.minServicePrice ?? double.infinity;
        final pb = b.minServicePrice ?? double.infinity;
        final cmp = pa.compareTo(pb);
        if (cmp != 0) return cmp;
      }
      final ratingCmp = b.ratingAvg.compareTo(a.ratingAvg);
      if (ratingCmp != 0) return ratingCmp;
      return (b.isVerified ? 1 : 0).compareTo(a.isVerified ? 1 : 0);
    });
    return list;
  }

  Future<void> loadArtisans() async {
    isLoadingArtisans.value = true;
    try {
      artisans.value = await _serviceRepo.fetchArtisanSummaries();
      final chosenId = selectedArtisan.value?.id;
      if (chosenId != null) {
        final refreshed = artisans.firstWhereOrNull((a) => a.id == chosenId);
        if (refreshed != null) selectedArtisan.value = refreshed;
      }
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoadingArtisans.value = false;
    }
  }

  void selectArtisanFromShop(UserProfileModel artisan) {
    final matched = artisans.firstWhereOrNull((a) => a.id == artisan.id);
    selectedArtisan.value = matched ?? ArtisanSummaryModel(profile: artisan);
  }

  void browseWorkshopsInCatalog() {
    if (Get.isRegistered<CatalogController>()) {
      Get.find<CatalogController>().searchMode.value = 'Bengkel';
    }
    if (Get.isRegistered<CustomerShellController>()) {
      Get.find<CustomerShellController>().changeTab(0);
    }
  }

  Future<void> _prefillAddress() async {
    try {
      final profile = await _authRepo.fetchCurrentProfile();
      if (profile?.address != null && profile!.address!.isNotEmpty) {
        addressCtrl.text = profile.address!;
      }
    } catch (_) {}
  }

  Future<void> pickReferenceImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (picked == null) return;
    referenceBytes.value = await picked.readAsBytes();
    referenceFileName.value = picked.name;
  }

  Future<void> askAiEstimate() async {
    if (itemNameCtrl.text.trim().isEmpty) {
      AppSnackbar.error('Isi nama barang custom terlebih dahulu.');
      return;
    }

    isEstimatingAi.value = true;
    try {
      final base64Img = referenceBytes.value != null
          ? base64Encode(referenceBytes.value!)
          : null;
      aiEstimate.value = await _aiRepo.estimateCustomCraft(
        itemName: itemNameCtrl.text,
        diameterCm: double.tryParse(diameterCtrl.text),
        lengthCm: double.tryParse(lengthCtrl.text),
        heightCm: double.tryParse(heightCtrl.text),
        notes: notesCtrl.text,
        referenceImageBase64: base64Img,
      );
      AppSnackbar.success('Estimasi AI siap digunakan.');
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isEstimatingAi.value = false;
    }
  }

  void applyAiBriefToNotes() {
    final est = aiEstimate.value;
    if (est == null) return;
    final current = notesCtrl.text.trim();
    notesCtrl.text = current.isEmpty
        ? est.artisanBrief
        : '$current\n\n[Brief AI]: ${est.artisanBrief}';
    AppSnackbar.info('Ringkasan AI ditambahkan ke catatan.');
  }

  Future<void> consultViaChat() async {
    final user = _authRepo.currentUser;
    final artisan = selectedArtisan.value;
    if (user == null || artisan == null) {
      AppSnackbar.error('Pilih bengkel pengrajin terlebih dahulu.');
      return;
    }

    isOpeningChat.value = true;
    try {
      final room = await _chatRepo.getOrCreateRoom(
        customerId: user.id,
        artisanId: artisan.id,
      );

      final item = itemNameCtrl.text.trim();
      if (item.isNotEmpty) {
        final dims = AppFormatters.dimensions(
          diameterCm: double.tryParse(diameterCtrl.text),
          lengthCm: double.tryParse(lengthCtrl.text),
          heightCm: double.tryParse(heightCtrl.text),
        );
        final aiPart = aiEstimate.value != null
            ? '\nEstimasi AI: ${aiEstimate.value!.estimatedPriceRange} (${aiEstimate.value!.estimatedDays})'
            : '';
        final draftMsg =
            'Halo ${artisan.displayName}, saya ingin konsultasi custom:\nBarang: $item\nUkuran: $dims\nCatatan: ${notesCtrl.text.trim().isEmpty ? '-' : notesCtrl.text.trim()}$aiPart';

        await _chatRepo.sendMessage(
          roomId: room.id,
          senderId: user.id,
          text: draftMsg,
        );
      }

      Get.toNamed(Routes.chatDetail, arguments: room);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isOpeningChat.value = false;
    }
  }

  Future<void> submitCustomOrder() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final user = _authRepo.currentUser;
    final artisan = selectedArtisan.value;
    if (user == null) {
      AppSnackbar.error('Sesi login tidak valid.');
      return;
    }
    if (artisan == null) {
      AppSnackbar.error('Pilih bengkel pengrajin tujuan terlebih dahulu.');
      return;
    }

    isSubmitting.value = true;
    try {
      String? refUrl;
      if (referenceBytes.value != null && referenceFileName.value != null) {
        refUrl = await _orderRepo.uploadImage(
          bucket: 'custom-references',
          bytes: referenceBytes.value!,
          fileName: referenceFileName.value!,
        );
      }

      final order = await _orderRepo.createCustomOrder(
        customerId: user.id,
        artisanId: artisan.id,
        itemName: itemNameCtrl.text,
        diameterCm: double.tryParse(diameterCtrl.text),
        lengthCm: double.tryParse(lengthCtrl.text),
        heightCm: double.tryParse(heightCtrl.text),
        shippingAddress: addressCtrl.text,
        notes: notesCtrl.text,
        referenceImageUrl: refUrl,
        aiRecommendation: aiEstimate.value?.toFormattedSummary(),
      );

      itemNameCtrl.clear();
      diameterCtrl.clear();
      lengthCtrl.clear();
      heightCtrl.clear();
      notesCtrl.clear();
      referenceBytes.value = null;
      referenceFileName.value = null;
      aiEstimate.value = null;

      AppSnackbar.success('Pengajuan custom dikirim ke pengrajin.');
      Get.toNamed(Routes.orderDetail, arguments: order);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    itemNameCtrl.dispose();
    diameterCtrl.dispose();
    lengthCtrl.dispose();
    heightCtrl.dispose();
    notesCtrl.dispose();
    addressCtrl.dispose();
    super.onClose();
  }
}
