import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/error_mapper.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepo;

  ProfileController(this._authRepo);

  final formKey = GlobalKey<FormState>();
  final fullNameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final workshopNameCtrl = TextEditingController();
  final workshopCityCtrl = TextEditingController();
  final shopDescriptionCtrl = TextEditingController();
  final shopPoliciesCtrl = TextEditingController();

  final Rxn<UserProfileModel> profile = Rxn<UserProfileModel>();
  final isLoading = false.obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    try {
      final data = await _authRepo.fetchCurrentProfile();
      profile.value = data;
      if (data != null) {
        fullNameCtrl.text = data.fullName;
        phoneCtrl.text = data.phone ?? '';
        addressCtrl.text = data.address ?? '';
        workshopNameCtrl.text = data.workshopName ?? '';
        workshopCityCtrl.text = data.workshopCity ?? '';
        shopDescriptionCtrl.text = data.shopDescription ?? '';
        shopPoliciesCtrl.text = data.shopPolicies ?? '';
      }
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveProfile() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final current = profile.value;
    if (current == null) return;

    isSaving.value = true;
    try {
      profile.value = await _authRepo.updateProfile(
        userId: current.id,
        fullName: fullNameCtrl.text,
        phone: phoneCtrl.text,
        address: addressCtrl.text,
        workshopName: current.role == UserRole.pengrajin
            ? workshopNameCtrl.text
            : null,
        workshopCity: current.role == UserRole.pengrajin
            ? workshopCityCtrl.text
            : null,
        shopDescription: current.role == UserRole.pengrajin
            ? shopDescriptionCtrl.text
            : null,
        shopPolicies: current.role == UserRole.pengrajin
            ? shopPoliciesCtrl.text
            : null,
      );
      AppSnackbar.success('Profil berhasil diperbarui.');
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> logout() async {
    await _authRepo.signOut();
    Get.offAllNamed(Routes.login);
  }

  @override
  void onClose() {
    fullNameCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    workshopNameCtrl.dispose();
    workshopCityCtrl.dispose();
    shopDescriptionCtrl.dispose();
    shopPoliciesCtrl.dispose();
    super.onClose();
  }
}
