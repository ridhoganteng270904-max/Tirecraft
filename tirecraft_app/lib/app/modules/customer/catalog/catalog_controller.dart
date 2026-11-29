import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../data/models/artisan_summary_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/review_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/favorite_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../routes/app_routes.dart';
import '../cart/cart_controller.dart';
import '../custom_order/custom_order_controller.dart';
import '../shell/customer_shell_controller.dart';

class CatalogController extends GetxController {
  final ProductRepository _productRepo;
  final ServiceRepository _serviceRepo;
  final OrderRepository _orderRepo;
  final AuthRepository _authRepo;
  final ChatRepository _chatRepo;
  final FavoriteRepository _favRepo;
  final ReviewRepository _reviewRepo;
  final CartRepository _cartRepo;

  CatalogController(
    this._productRepo,
    this._serviceRepo,
    this._orderRepo,
    this._authRepo,
    this._chatRepo,
    this._favRepo,
    this._reviewRepo,
    this._cartRepo,
  );

  static const List<String> categories = [
    'Semua',
    'Meja & Kursi',
    'Pot Bunga',
    'Tempat Sampah',
    'Dekorasi Dinding',
    'Taman & Hewan',
    'Lainnya',
  ];

  final products = <ProductModel>[].obs;
  final showcaseProducts = <ProductModel>[].obs;
  final artisans = <ArtisanSummaryModel>[].obs;
  final favoriteIds = <String>{}.obs;

  final selectedCategory = 'Semua'.obs;
  final searchQuery = ''.obs;
  final searchMode = 'Produk'.obs; // 'Produk' | 'Bengkel'
  final workshopSortBy = 'rating'.obs; // 'rating' | 'cheapest'
  final selectedWorkshopCity = 'Semua'.obs;
  final sortBy = ProductSortOption.newest.obs;
  final onlyCustomizable = false.obs;
  final onlyReadyStock = false.obs;
  final onlyDiscounted = false.obs;
  final minPriceCtrl = TextEditingController();
  final maxPriceCtrl = TextEditingController();
  final cityFilterCtrl = TextEditingController();

  final isLoading = false.obs;
  final isSubmittingOrder = false.obs;

  // PDP state
  final pdpReviews = <ReviewModel>[].obs;
  final pdpReviewFilter = 'Semua'.obs;
  final shopRecommendations = <ProductModel>[].obs;
  final similarProducts = <ProductModel>[].obs;
  final isLoadingPdpExtras = false.obs;

  List<ProductModel> get promoProducts =>
      showcaseProducts.where((p) => p.hasDiscount).toList();

  List<ProductModel> get topRatedProducts {
    final sorted = List<ProductModel>.from(showcaseProducts)
      ..sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
    return sorted.take(6).toList();
  }

  List<ReviewModel> get filteredPdpReviews {
    switch (pdpReviewFilter.value) {
      case 'Dengan Foto':
        return pdpReviews
            .where((r) => r.photoUrl != null && r.photoUrl!.isNotEmpty)
            .toList();
      case 'Bintang 5':
        return pdpReviews.where((r) => r.rating == 5).toList();
      default:
        return pdpReviews;
    }
  }

  // Variant & Personalization selection
  final Rxn<ProductVariationOption> selectedVariation =
      Rxn<ProductVariationOption>();
  final personalizationCtrl = TextEditingController();
  final personalizationLength = 0.obs;

  final searchCtrl = TextEditingController();
  final checkoutAddressCtrl = TextEditingController();
  final checkoutNotesCtrl = TextEditingController();
  final checkoutQty = 1.obs;

  @override
  void onInit() {
    super.onInit();
    personalizationCtrl.addListener(() {
      personalizationLength.value = personalizationCtrl.text.length;
    });
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    await Future.wait([
      loadProducts(),
      loadArtisans(),
      loadFavorites(),
    ]);
  }

  Future<void> loadShowcase() async {
    try {
      showcaseProducts.value = await _productRepo.fetchProducts();
    } catch (_) {}
  }

  Future<void> loadArtisans() async {
    try {
      artisans.value = await _serviceRepo.fetchArtisanSummaries();
    } catch (_) {}
  }

  Future<void> loadFavorites() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      favoriteIds.assignAll(await _favRepo.fetchFavoriteProductIds(user.id));
    } catch (_) {}
  }

  bool get _hasServerOnlyFilters =>
      (searchMode.value == 'Produk' && searchQuery.value.trim().isNotEmpty) ||
      minPriceCtrl.text.trim().isNotEmpty ||
      maxPriceCtrl.text.trim().isNotEmpty ||
      cityFilterCtrl.text.trim().isNotEmpty ||
      onlyCustomizable.value ||
      onlyReadyStock.value ||
      onlyDiscounted.value ||
      sortBy.value != ProductSortOption.newest;

  Future<void> loadProducts({bool showSpinner = true}) async {
    if (showSpinner && products.isEmpty) {
      isLoading.value = true;
    }
    try {
      final fetched = await _productRepo.fetchProducts(
        category: selectedCategory.value,
        searchQuery: searchMode.value == 'Produk' ? searchQuery.value : null,
        minPrice: double.tryParse(minPriceCtrl.text.trim()),
        maxPrice: double.tryParse(maxPriceCtrl.text.trim()),
        city: cityFilterCtrl.text,
        onlyCustomizable: onlyCustomizable.value,
        onlyReadyStock: onlyReadyStock.value,
        onlyDiscounted: onlyDiscounted.value,
        sortBy: sortBy.value,
      );
      products.value = fetched;
      if (selectedCategory.value == 'Semua' && !_hasServerOnlyFilters) {
        showcaseProducts.value = fetched;
      }
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  List<String> get workshopCities {
    final cities = artisans
        .map((a) => a.city)
        .where((c) => c.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['Semua', ...cities];
  }

  List<ArtisanSummaryModel> get filteredArtisans {
    final needle = searchQuery.value.trim().toLowerCase();
    final city = selectedWorkshopCity.value;
    final list = artisans.where((a) {
      if (city != 'Semua' && a.city != city) return false;
      if (needle.isEmpty) return true;
      return a.displayName.toLowerCase().contains(needle) ||
          a.city.toLowerCase().contains(needle);
    }).toList();

    list.sort((a, b) {
      if (workshopSortBy.value == 'cheapest') {
        final pa = a.minServicePrice ?? double.infinity;
        final pb = b.minServicePrice ?? double.infinity;
        final cmp = pa.compareTo(pb);
        if (cmp != 0) return cmp;
      }
      final ratingCmp = b.ratingAvg.compareTo(a.ratingAvg);
      if (ratingCmp != 0) return ratingCmp;
      return (b.isVerified ? 1 : 0).compareTo(a.isVerified ? 1 : 0);
    });
    return list;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    if (showcaseProducts.isNotEmpty && !_hasServerOnlyFilters) {
      if (category == 'Semua') {
        products.assignAll(showcaseProducts);
      } else {
        products.assignAll(
          showcaseProducts.where((p) => p.category == category),
        );
      }
      return;
    }
    loadProducts(showSpinner: false);
  }

  void onSearchSubmitted(String value) {
    searchQuery.value = value;
    if (searchMode.value == 'Produk') {
      loadProducts();
    }
  }

  void resetFilters() {
    sortBy.value = ProductSortOption.newest;
    onlyCustomizable.value = false;
    onlyReadyStock.value = false;
    onlyDiscounted.value = false;
    minPriceCtrl.clear();
    maxPriceCtrl.clear();
    cityFilterCtrl.clear();
    loadProducts();
  }

  Future<void> toggleFavorite(ProductModel product) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    final current = favoriteIds.contains(product.id);
    try {
      final next = await _favRepo.toggleFavorite(
        userId: user.id,
        productId: product.id,
        currentlyFavorited: current,
      );
      if (next) {
        favoriteIds.add(product.id);
      } else {
        favoriteIds.remove(product.id);
      }
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  void openProductDetail(ProductModel product) {
    selectedVariation.value =
        product.variations.isNotEmpty ? product.variations.first : null;
    pdpReviewFilter.value = 'Semua';
    personalizationCtrl.clear();
    loadPdpExtras(product);
    Get.toNamed(Routes.productDetail, arguments: product);
  }

  Future<void> loadPdpExtras(ProductModel product) async {
    isLoadingPdpExtras.value = true;
    try {
      final results = await Future.wait([
        _reviewRepo.fetchProductReviews(product.id),
        _productRepo.fetchShopRecommendations(
          artisanId: product.artisanId,
          excludeProductId: product.id,
        ),
        _productRepo.fetchSimilarProducts(
          category: product.category,
          excludeProductId: product.id,
        ),
      ]);
      pdpReviews.value = results[0] as List<ReviewModel>;
      shopRecommendations.value = results[1] as List<ProductModel>;
      similarProducts.value = results[2] as List<ProductModel>;
    } catch (_) {} finally {
      isLoadingPdpExtras.value = false;
    }
  }

  double effectiveUnitPrice(ProductModel product) {
    final delta = selectedVariation.value?.priceDelta ?? 0;
    return (product.price + delta).clamp(0, double.infinity);
  }

  Future<void> addToCart(ProductModel product) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      await _cartRepo.addToCart(
        userId: user.id,
        productId: product.id,
        artisanId: product.artisanId,
        quantity: 1,
        selectedVariation: selectedVariation.value?.label,
        priceDelta: selectedVariation.value?.priceDelta ?? 0,
        personalizationNote: personalizationCtrl.text,
      );
      if (Get.isRegistered<CartController>()) {
        Get.find<CartController>().loadCart();
      }
      Get.back();
      AppSnackbar.success('Ditambahkan ke Keranjang.');
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  void openShop(String artisanId) {
    Get.toNamed(Routes.shopfront, arguments: artisanId);
  }

  Future<void> openChatForArtisan(String artisanId) async {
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

  void startCustomForArtisan(ArtisanSummaryModel shop) {
    if (Get.isRegistered<CustomOrderController>()) {
      Get.find<CustomOrderController>().selectArtisanFromShop(shop.profile);
    }
    if (Get.isRegistered<CustomerShellController>()) {
      Get.find<CustomerShellController>().changeTab(1);
    }
  }

  void prepareCheckout(ProductModel product) {
    checkoutQty.value = 1;
    checkoutNotesCtrl.clear();
    _prefillAddress();
    Get.back(); // Close variant bottom sheet if open
    Get.toNamed(Routes.checkout, arguments: product);
  }

  Future<void> _prefillAddress() async {
    try {
      final profile = await _authRepo.fetchCurrentProfile();
      if (profile?.address != null && profile!.address!.isNotEmpty) {
        checkoutAddressCtrl.text = profile.address!;
      }
    } catch (_) {}
  }

  Future<void> submitOrder(ProductModel product) async {
    final user = _authRepo.currentUser;
    if (user == null) {
      AppSnackbar.error('Sesi login berakhir. Silakan masuk kembali.');
      return;
    }
    if (checkoutAddressCtrl.text.trim().isEmpty) {
      AppSnackbar.error('Alamat pengiriman wajib diisi.');
      return;
    }
    if (checkoutQty.value > product.stock) {
      AppSnackbar.error('Jumlah pesanan melebihi stok tersedia.');
      return;
    }

    isSubmittingOrder.value = true;
    try {
      final unitPrice = effectiveUnitPrice(product);
      final order = await _orderRepo.createReadyStockOrder(
        customerId: user.id,
        artisanId: product.artisanId,
        productId: product.id,
        quantity: checkoutQty.value,
        totalPrice: unitPrice * checkoutQty.value,
        shippingAddress: checkoutAddressCtrl.text,
        notes: checkoutNotesCtrl.text,
        selectedVariation: selectedVariation.value?.label,
        personalizationNote: personalizationCtrl.text,
      );
      AppSnackbar.success('Pesanan dibuat. Silakan unggah bukti bayar.');
      Get.offNamed(Routes.orderDetail, arguments: order);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSubmittingOrder.value = false;
    }
  }

  Future<void> chatArtisan(ProductModel product) async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    try {
      final room = await _chatRepo.getOrCreateRoom(
        customerId: user.id,
        artisanId: product.artisanId,
      );
      Get.toNamed(Routes.chatDetail, arguments: room);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    minPriceCtrl.dispose();
    maxPriceCtrl.dispose();
    cityFilterCtrl.dispose();
    personalizationCtrl.dispose();
    checkoutAddressCtrl.dispose();
    checkoutNotesCtrl.dispose();
    super.onClose();
  }
}
