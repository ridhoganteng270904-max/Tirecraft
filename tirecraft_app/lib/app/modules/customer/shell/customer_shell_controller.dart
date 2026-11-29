import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class CustomerShellController extends GetxController {
  final currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }

  void openChatRooms() {
    Get.toNamed(Routes.chatRooms);
  }
}
