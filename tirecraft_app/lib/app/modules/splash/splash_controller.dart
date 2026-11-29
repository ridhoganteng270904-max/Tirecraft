import 'package:get/get.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  final AuthRepository _authRepo;

  SplashController(this._authRepo);

  @override
  void onReady() {
    super.onReady();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    try {
      final profile = await _authRepo.fetchCurrentProfile();
      if (profile == null || !profile.isActive) {
        Get.offAllNamed(Routes.login);
        return;
      }
      routeByRole(profile.role);
    } catch (_) {
      Get.offAllNamed(Routes.login);
    }
  }

  static void routeByRole(UserRole role) {
    switch (role) {
      case UserRole.pelanggan:
        Get.offAllNamed(Routes.customerShell);
      case UserRole.pengrajin:
        Get.offAllNamed(Routes.artisanShell);
      case UserRole.admin:
        Get.offAllNamed(Routes.adminShell);
    }
  }
}
