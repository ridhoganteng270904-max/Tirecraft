import 'package:get/get.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/review_model.dart';
import '../../../data/models/service_model.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/favorite_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../routes/app_routes.dart';
import '../custom_order/custom_order_controller.dart';
import '../shell/customer_shell_controller.dart';

class ShopfrontController extends GetxController {
  final AuthRepository _authRepo;
  final ProductRepository _productRepo;
  final ServiceRepository _serviceRepo;
  final ReviewRepository _reviewRepo;
  final FavoriteRepository _favRepo;
  final ChatRepository _chatRepo;

  ShopfrontController(
    this._authRepo,
    this._productRepo,
    this._serviceRepo,
    this._reviewRepo,
    this._favRepo,
    this._chatRepo,
  );

  final artisan = Rxn<UserProfileModel>();
  final products = <ProductModel>[].obs;
  final services = <ServiceModel>[].obs;
  final reviews = <ReviewModel>[].obs;
  final isFollowing = false.obs;
  final isLoading = false.obs;
  final selectedSection = 'Semua'.obs;

  late final String artisanId;

  @override
  void onInit() {
    super.onInit();
    artisanId = Get.arguments as String;
    loadShop();
  }

  Future<void> loadShop() async {
    isLoading.value = true;
    try {
      final userId = _authRepo.currentUser?.id;
      final futures = await Future.wait([
        _authRepo.fetchProfileById(artisanId),
        _productRepo.fetchProducts(artisanId: artisanId),
        _serviceRepo.fetchServices(artisanId: artisanId),
        _reviewRepo.fetchArtisanReviews(artisanId),
        if (userId != null)
          _favRepo.fetchFollowedArtisanIds(userId)
        else
          Future.value(<String>{}),
      ]);

      artisan.value = futures[0] as UserProfileModel;
      products.value = (futures[1] as List<ProductModel>)
          .where((p) => p.isAvailable)
          .toList();
      services.value = futures[2] as List<ServiceModel>;
      reviews.value = futures[3] as List<ReviewModel>;
      final followed = futures[4] as Set<String>;
      isFollowing.value = followed.contains(artisanId);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  List<String> get sections {
    final cats = products.map((p) => p.category).toSet().toList();
    return ['Semua', ...cats];
  }

  List<ProductModel> get filteredProducts {
    if (selectedSection.value == 'Semua') return products;
    return products.where((p) => p.category == selectedSection.value).toList();
  }

  double get averageRating {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  Future<void> toggleFollow() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      isFollowing.value = await _favRepo.toggleFollow(
        followerId: user.id,
        artisanId: artisanId,
        currentlyFollowing: isFollowing.value,
      );
      AppSnackbar.info(
        isFollowing.value ? 'Mengikuti bengkel.' : 'Berhenti mengikuti bengkel.',
      );
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  Future<void> openCustomChat() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      final room = await _chatRepo.getOrCreateRoom(
        customerId: user.id,
        artisanId: artisanId,
      );
      Get.toNamed(Routes.chatDetail, arguments: room);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  void goToCustomForm() {
    final target = artisan.value;
    if (target != null && Get.isRegistered<CustomOrderController>()) {
      Get.find<CustomOrderController>().selectArtisanFromShop(target);
    }
    if (Get.isRegistered<CustomerShellController>()) {
      Get.find<CustomerShellController>().changeTab(1);
      Get.until((route) => route.settings.name == Routes.customerShell);
    }
  }
}
