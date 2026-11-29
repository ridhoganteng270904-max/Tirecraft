import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';

class ArtisanProductsController extends GetxController {
  final ProductRepository _productRepo;
  final AuthRepository _authRepo;

  ArtisanProductsController(this._productRepo, this._authRepo);

  final products = <ProductModel>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final originalPriceCtrl = TextEditingController();
  final stockCtrl = TextEditingController();
  final diameterCtrl = TextEditingController();
  final heightCtrl = TextEditingController();
  final processingDaysCtrl = TextEditingController(text: '3');
  final materialsCtrl = TextEditingController();
  final styleCtrl = TextEditingController();
  final productionAddressCtrl = TextEditingController();
  final productionCityCtrl = TextEditingController();

  final selectedCategory = 'Pot Bunga'.obs;
  final fulfillmentType = FulfillmentType.readyStock.obs;
  final isCustomizable = false.obs;
  final variations = <ProductVariationOption>[].obs;

  // Multi-foto (maks 5) & Video opsional (maks 15 MB)
  final existingMediaUrls = <String>[].obs;
  final pickedNewImages = <XFile>[].obs;
  final videoUrl = RxnString();
  final pickedNewVideo = Rxn<XFile>();

  ProductModel? editingProduct;

  static const List<String> categoryOptions = [
    'Meja & Kursi',
    'Pot Bunga',
    'Tempat Sampah',
    'Dekorasi Dinding',
    'Taman & Hewan',
    'Lainnya',
  ];

  int get totalPhotoCount => existingMediaUrls.length + pickedNewImages.length;

  @override
  void onInit() {
    super.onInit();
    loadMyProducts();
  }

  Future<void> loadMyProducts() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    isLoading.value = true;
    try {
      products.value = await _productRepo.fetchProducts(artisanId: user.id);
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _prefillWorkshopLocation() async {
    try {
      final profile = await _authRepo.fetchCurrentProfile();
      if (productionAddressCtrl.text.trim().isEmpty &&
          (profile?.address ?? '').isNotEmpty) {
        productionAddressCtrl.text = profile!.address!;
      }
      if (productionCityCtrl.text.trim().isEmpty &&
          (profile?.workshopCity ?? '').isNotEmpty) {
        productionCityCtrl.text = profile!.workshopCity!;
      }
    } catch (_) {}
  }

  void openCreateForm() {
    editingProduct = null;
    nameCtrl.clear();
    descCtrl.clear();
    priceCtrl.clear();
    originalPriceCtrl.clear();
    stockCtrl.text = '1';
    diameterCtrl.clear();
    heightCtrl.clear();
    processingDaysCtrl.text = '3';
    materialsCtrl.clear();
    styleCtrl.clear();
    productionAddressCtrl.clear();
    productionCityCtrl.clear();
    selectedCategory.value = categoryOptions.first;
    fulfillmentType.value = FulfillmentType.readyStock;
    isCustomizable.value = false;
    variations.clear();
    existingMediaUrls.clear();
    pickedNewImages.clear();
    videoUrl.value = null;
    pickedNewVideo.value = null;
    _prefillWorkshopLocation();
    Get.toNamed(Routes.artisanProductForm);
  }

  void openEditForm(ProductModel product) {
    editingProduct = product;
    nameCtrl.text = product.name;
    descCtrl.text = product.description ?? '';
    priceCtrl.text = product.price.toStringAsFixed(0);
    originalPriceCtrl.text = product.originalPrice != null
        ? product.originalPrice!.toStringAsFixed(0)
        : '';
    stockCtrl.text = product.stock.toString();
    diameterCtrl.text = product.diameterCm?.toStringAsFixed(0) ?? '';
    heightCtrl.text = product.heightCm?.toStringAsFixed(0) ?? '';
    processingDaysCtrl.text = product.processingDays.toString();
    materialsCtrl.text = product.materials ?? '';
    styleCtrl.text = product.style ?? '';
    productionAddressCtrl.text = product.productionAddress ?? '';
    productionCityCtrl.text = product.productionCity ?? '';
    selectedCategory.value = categoryOptions.contains(product.category)
        ? product.category
        : 'Lainnya';
    fulfillmentType.value = product.fulfillmentType;
    isCustomizable.value = product.isCustomizable;
    variations.assignAll(product.variations);
    existingMediaUrls.assignAll(product.galleryImages);
    pickedNewImages.clear();
    videoUrl.value = product.videoUrl;
    pickedNewVideo.value = null;
    if (productionAddressCtrl.text.trim().isEmpty ||
        productionCityCtrl.text.trim().isEmpty) {
      _prefillWorkshopLocation();
    }
    Get.toNamed(Routes.artisanProductForm);
  }

  void promptAddVariation() {
    final labelCtrl = TextEditingController();
    final deltaCtrl = TextEditingController(text: '0');
    AppDialog.sheet(
      title: 'Tambah Variasi',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Nama Variasi',
            controller: labelCtrl,
            hint: 'Contoh: Diameter 70 cm Kaca Tempered',
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Selisih Harga (Rp)',
            controller: deltaCtrl,
            hint: 'Contoh: 50000 atau -25000',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Tambahkan',
            variant: AppButtonVariant.accent,
            onPressed: () {
              if (labelCtrl.text.trim().isNotEmpty) {
                variations.add(
                  ProductVariationOption(
                    label: labelCtrl.text.trim(),
                    priceDelta: double.tryParse(deltaCtrl.text.trim()) ?? 0,
                  ),
                );
              }
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  Future<void> pickPhotos() async {
    final remaining = 5 - totalPhotoCount;
    if (remaining <= 0) {
      AppSnackbar.warning('Maksimal 5 foto untuk setiap produk.');
      return;
    }
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
    if (picked.isEmpty) return;
    final allowed = picked.take(remaining);
    pickedNewImages.addAll(allowed);
    if (picked.length > remaining) {
      AppSnackbar.info('Hanya $remaining foto tambahan yang dimasukkan (maks 5).');
    }
  }

  void removeExistingPhoto(int index) {
    if (index >= 0 && index < existingMediaUrls.length) {
      existingMediaUrls.removeAt(index);
    }
  }

  void removeNewPhoto(int index) {
    if (index >= 0 && index < pickedNewImages.length) {
      pickedNewImages.removeAt(index);
    }
  }

  Future<void> pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(seconds: 20),
    );
    if (picked == null) return;
    final size = await picked.length();
    if (size > 15 * 1024 * 1024) {
      AppSnackbar.error('Ukuran video maksimal 15 MB agar cepat dimuat.');
      return;
    }
    pickedNewVideo.value = picked;
  }

  void clearVideo() {
    pickedNewVideo.value = null;
    videoUrl.value = null;
  }

  Future<void> saveProduct() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final user = _authRepo.currentUser;
    if (user == null) return;

    if (totalPhotoCount == 0) {
      AppSnackbar.warning('Tambahkan minimal 1 foto produk.');
      return;
    }

    final price = double.parse(priceCtrl.text.trim());
    final rawOrig = originalPriceCtrl.text.trim();
    final originalPrice = rawOrig.isEmpty ? null : double.tryParse(rawOrig);
    if (originalPrice != null && originalPrice <= price) {
      AppSnackbar.error('Harga sebelum diskon harus lebih besar dari harga jual.');
      return;
    }

    isSaving.value = true;
    try {
      final uploadedNewUrls = await Future.wait(
        pickedNewImages.map((file) async {
          final bytes = await file.readAsBytes();
          return _productRepo.uploadProductImage(
            bytes: bytes,
            fileName: file.name,
          );
        }),
      );

      final combinedMedia = <String>[
        ...existingMediaUrls,
        ...uploadedNewUrls,
      ];

      String? finalVideoUrl = videoUrl.value;
      if (pickedNewVideo.value != null) {
        final vBytes = await pickedNewVideo.value!.readAsBytes();
        finalVideoUrl = await _productRepo.uploadProductVideo(
          bytes: vBytes,
          fileName: pickedNewVideo.value!.name,
        );
      }

      final payload = {
        'artisan_id': user.id,
        'name': nameCtrl.text.trim(),
        'category': selectedCategory.value,
        'description': descCtrl.text.trim(),
        'diameter_cm': double.tryParse(diameterCtrl.text),
        'height_cm': double.tryParse(heightCtrl.text),
        'price': price,
        'original_price': originalPrice,
        'stock': int.parse(stockCtrl.text.trim()),
        'image_url': combinedMedia.isNotEmpty ? combinedMedia.first : null,
        'media_urls': combinedMedia,
        'video_url': finalVideoUrl,
        'is_available': true,
        'fulfillment_type': fulfillmentType.value.value,
        'processing_days': int.tryParse(processingDaysCtrl.text.trim()) ?? 3,
        'is_customizable': isCustomizable.value,
        'variations': variations.map((e) => e.toJson()).toList(),
        'materials': materialsCtrl.text.trim().isEmpty
            ? null
            : materialsCtrl.text.trim(),
        'style': styleCtrl.text.trim().isEmpty ? null : styleCtrl.text.trim(),
        'production_address': productionAddressCtrl.text.trim().isEmpty
            ? null
            : productionAddressCtrl.text.trim(),
        'production_city': productionCityCtrl.text.trim().isEmpty
            ? null
            : productionCityCtrl.text.trim(),
      };

      if (editingProduct == null) {
        await _productRepo.createProduct(payload);
        Get.back(closeOverlays: true);
        AppSnackbar.success('Produk berhasil ditambahkan.');
      } else {
        await _productRepo.updateProduct(editingProduct!.id, payload);
        Get.back(closeOverlays: true);
        AppSnackbar.success('Produk berhasil diperbarui.');
      }
      await loadMyProducts();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteProduct(ProductModel product) async {
    final confirmed = await AppDialog.confirm(
      title: 'Hapus Produk',
      message: 'Yakin ingin menghapus "${product.name}" dari etalase?',
      confirmLabel: 'Hapus',
      tone: AppDialogTone.danger,
    );
    if (!confirmed) return;

    try {
      await _productRepo.deleteProduct(product.id);
      AppSnackbar.success('Produk dihapus.');
      await loadMyProducts();
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    originalPriceCtrl.dispose();
    stockCtrl.dispose();
    diameterCtrl.dispose();
    heightCtrl.dispose();
    processingDaysCtrl.dispose();
    materialsCtrl.dispose();
    styleCtrl.dispose();
    productionAddressCtrl.dispose();
    productionCityCtrl.dispose();
    super.onClose();
  }
}
