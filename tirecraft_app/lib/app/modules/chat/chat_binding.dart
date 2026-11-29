import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/order_repository.dart';
import 'chat_controller.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository());
    Get.lazyPut<ChatRepository>(() => ChatRepository());
    Get.lazyPut<OrderRepository>(() => OrderRepository());
    Get.lazyPut<ChatController>(
      () => ChatController(Get.find(), Get.find(), Get.find()),
    );
  }
}
