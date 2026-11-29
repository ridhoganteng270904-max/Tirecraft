import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/error_mapper.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';
import '../splash/splash_controller.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo;

  AuthController(this._authRepo);

  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final fullNameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final workshopNameCtrl = TextEditingController();
  final workshopCityCtrl = TextEditingController();

  final selectedRole = UserRole.pelanggan.obs;
  final isLoading = false.obs;
  final obscurePassword = true.obs;

  Future<void> login() async {
    if (!(loginFormKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    try {
      final profile = await _authRepo.signIn(
        email: emailCtrl.text,
        password: passwordCtrl.text,
      );
      SplashController.routeByRole(profile.role);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!(registerFormKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    try {
      await _authRepo.signUp(
        email: emailCtrl.text,
        password: passwordCtrl.text,
        fullName: fullNameCtrl.text,
        phone: phoneCtrl.text,
        address: addressCtrl.text,
        role: selectedRole.value,
        workshopName: selectedRole.value == UserRole.pengrajin
            ? workshopNameCtrl.text
            : null,
        workshopCity: selectedRole.value == UserRole.pengrajin
            ? workshopCityCtrl.text
            : null,
      );
      AppSnackbar.success('Akun berhasil dibuat. Silakan masuk.');
      Get.offNamed(Routes.login);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    fullNameCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    workshopNameCtrl.dispose();
    workshopCityCtrl.dispose();
    super.onClose();
  }
}
