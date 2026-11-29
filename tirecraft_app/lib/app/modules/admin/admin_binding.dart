import 'package:get/get.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/complaint_repository.dart';
import '../../data/repositories/payment_repository.dart';
import 'admin_controller.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository());
    Get.lazyPut<AdminRepository>(() => AdminRepository());
    Get.lazyPut<ComplaintRepository>(() => ComplaintRepository());
    Get.lazyPut<PaymentRepository>(() => PaymentRepository());
    Get.lazyPut<AdminController>(
      () => AdminController(Get.find(), Get.find(), Get.find(), Get.find()),
    );
  }
}
