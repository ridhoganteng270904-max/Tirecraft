import 'package:get/get.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/favorite_repository.dart';
import '../../../routes/app_routes.dart';

class FavoritesController extends GetxController {
  final FavoriteRepository _favRepo;
  final AuthRepository _authRepo;

  FavoritesController(this._favRepo, this._authRepo);

  final favoriteProducts = <ProductModel>[].obs;
  final followedArtisans = <UserProfileModel>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _favRepo.fetchFavoriteProducts(user.id),
        _favRepo.fetchFollowedArtisans(user.id),
      ]);
      favoriteProducts.value = results[0] as List<ProductModel>;
      followedArtisans.value = results[1] as List<UserProfileModel>;
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeFavorite(ProductModel product) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      await _favRepo.toggleFavorite(
        userId: user.id,
        productId: product.id,
        currentlyFavorited: true,
      );
      favoriteProducts.removeWhere((p) => p.id == product.id);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  void openProduct(ProductModel p) =>
      Get.toNamed(Routes.productDetail, arguments: p);

  void openShop(UserProfileModel artisan) =>
      Get.toNamed(Routes.shopfront, arguments: artisan.id);
}
