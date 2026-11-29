import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/complaint_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../profile/profile_controller.dart';
import '../orders/artisan_orders_controller.dart';
import '../products/artisan_products_controller.dart';
import '../services/artisan_services_controller.dart';
import 'artisan_shell_controller.dart';

class ArtisanShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository(), fenix: true);
    Get.lazyPut<ProductRepository>(() => ProductRepository(), fenix: true);
    Get.lazyPut<ServiceRepository>(() => ServiceRepository(), fenix: true);
    Get.lazyPut<OrderRepository>(() => OrderRepository(), fenix: true);
    Get.lazyPut<ChatRepository>(() => ChatRepository(), fenix: true);
    Get.lazyPut<ReviewRepository>(() => ReviewRepository(), fenix: true);
    Get.lazyPut<ComplaintRepository>(() => ComplaintRepository(), fenix: true);
    Get.lazyPut<PaymentRepository>(() => PaymentRepository(), fenix: true);

    Get.lazyPut<ArtisanShellController>(() => ArtisanShellController());
    Get.lazyPut<ArtisanOrdersController>(
      () => ArtisanOrdersController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
    );
    Get.lazyPut<ArtisanProductsController>(
      () => ArtisanProductsController(Get.find(), Get.find()),
    );
    Get.lazyPut<ArtisanServicesController>(
      () => ArtisanServicesController(Get.find(), Get.find()),
    );
    Get.lazyPut<ProfileController>(() => ProfileController(Get.find()));
  }
}
