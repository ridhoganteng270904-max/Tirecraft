import 'package:get/get.dart';
import '../../../data/repositories/ai_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/complaint_repository.dart';
import '../../../data/repositories/favorite_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../profile/profile_controller.dart';
import '../cart/cart_controller.dart';
import '../catalog/catalog_controller.dart';
import '../custom_order/custom_order_controller.dart';
import '../orders/customer_orders_controller.dart';
import 'customer_shell_controller.dart';

class CustomerShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository(), fenix: true);
    Get.lazyPut<ProductRepository>(() => ProductRepository(), fenix: true);
    Get.lazyPut<ServiceRepository>(() => ServiceRepository(), fenix: true);
    Get.lazyPut<OrderRepository>(() => OrderRepository(), fenix: true);
    Get.lazyPut<ChatRepository>(() => ChatRepository(), fenix: true);
    Get.lazyPut<AiRepository>(() => AiRepository(), fenix: true);
    Get.lazyPut<FavoriteRepository>(() => FavoriteRepository(), fenix: true);
    Get.lazyPut<ReviewRepository>(() => ReviewRepository(), fenix: true);
    Get.lazyPut<CartRepository>(() => CartRepository(), fenix: true);
    Get.lazyPut<ComplaintRepository>(() => ComplaintRepository(), fenix: true);
    Get.lazyPut<PaymentRepository>(() => PaymentRepository(), fenix: true);

    Get.lazyPut<CustomerShellController>(() => CustomerShellController());
    Get.lazyPut<CartController>(
      () => CartController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut<CatalogController>(
      () => CatalogController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
    );
    Get.lazyPut<CustomOrderController>(
      () => CustomOrderController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
    );
    Get.lazyPut<CustomerOrdersController>(
      () => CustomerOrdersController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut<ProfileController>(() => ProfileController(Get.find()));
  }
}
