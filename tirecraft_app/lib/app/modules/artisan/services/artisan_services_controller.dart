import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../data/models/service_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/service_repository.dart';

class ArtisanServicesController extends GetxController {
  final ServiceRepository _serviceRepo;
  final AuthRepository _authRepo;

  ArtisanServicesController(this._serviceRepo, this._authRepo);

  final services = <ServiceModel>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final basePriceCtrl = TextEditingController();
  final estDaysCtrl = TextEditingController(text: '5');

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  Future<void> loadServices() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    isLoading.value = true;
    try {
      services.value = await _serviceRepo.fetchServices(artisanId: user.id);
    } catch (e) {
      AppSnackbar.error('Gagal memuat layanan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addService() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    if (titleCtrl.text.trim().isEmpty) {
      AppSnackbar.error('Nama layanan wajib diisi.');
      return;
    }

    isSaving.value = true;
    try {
      await _serviceRepo.createService({
        'artisan_id': user.id,
        'title': titleCtrl.text.trim(),
        'description': descCtrl.text.trim(),
        'base_price': double.tryParse(basePriceCtrl.text.trim()) ?? 0,
        'estimated_days': int.tryParse(estDaysCtrl.text.trim()) ?? 7,
        'is_active': true,
      });
      titleCtrl.clear();
      descCtrl.clear();
      basePriceCtrl.clear();
      estDaysCtrl.text = '5';
      Get.back();
      AppSnackbar.success('Informasi layanan ditambahkan.');
      await loadServices();
    } catch (e) {
      AppSnackbar.error('Gagal menambah layanan: $e');
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteService(String id) async {
    try {
      await _serviceRepo.deleteService(id);
      AppSnackbar.success('Layanan dihapus.');
      await loadServices();
    } catch (e) {
      AppSnackbar.error('Gagal menghapus layanan: $e');
    }
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    basePriceCtrl.dispose();
    estDaysCtrl.dispose();
    super.onClose();
  }
}
