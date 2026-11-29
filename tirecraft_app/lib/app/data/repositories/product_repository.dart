import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/product_model.dart';

enum ProductSortOption {
  newest('Terbaru'),
  bestSelling('Terlaris'),
  highestRated('Rating Tertinggi'),
  priceAsc('Termurah'),
  priceDesc('Termahal');

  final String label;
  const ProductSortOption(this.label);
}

class ProductRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  static const String _selectWithArtisan =
      '*, profiles(full_name, workshop_name, workshop_city)';

  Future<List<ProductModel>> fetchProducts({
    String? category,
    String? searchQuery,
    String? artisanId,
    double? minPrice,
    double? maxPrice,
    String? city,
    bool onlyCustomizable = false,
    bool onlyReadyStock = false,
    bool onlyDiscounted = false,
    ProductSortOption sortBy = ProductSortOption.newest,
  }) async {
    var query = _client.from('products').select(_selectWithArtisan);

    if (artisanId != null) {
      query = query.eq('artisan_id', artisanId);
    } else {
      query = query.eq('is_available', true);
    }

    if (category != null && category != 'Semua' && category.isNotEmpty) {
      query = query.eq('category', category);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      query = query.ilike('name', '%${searchQuery.trim()}%');
    }
    if (minPrice != null && minPrice > 0) {
      query = query.gte('price', minPrice);
    }
    if (maxPrice != null && maxPrice > 0) {
      query = query.lte('price', maxPrice);
    }
    if (onlyCustomizable) {
      query = query.eq('is_customizable', true);
    }
    if (onlyReadyStock) {
      query = query.eq('fulfillment_type', 'ready_stock');
    }

    final ordered = switch (sortBy) {
      ProductSortOption.newest => query.order('created_at', ascending: false),
      ProductSortOption.bestSelling =>
        query.order('sales_count', ascending: false),
      ProductSortOption.highestRated =>
        query.order('rating_avg', ascending: false),
      ProductSortOption.priceAsc => query.order('price', ascending: true),
      ProductSortOption.priceDesc => query.order('price', ascending: false),
    };

    final rows = await ordered;
    var items = (rows as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();

    if (onlyDiscounted) {
      items = items.where((p) => p.hasDiscount).toList();
    }

    if (city != null && city.trim().isNotEmpty) {
      final needle = city.trim().toLowerCase();
      items = items
          .where((p) => p.displayCity.toLowerCase().contains(needle))
          .toList();
    }
    return items;
  }

  Future<List<ProductModel>> fetchShopRecommendations({
    required String artisanId,
    required String excludeProductId,
  }) async {
    final rows = await _client
        .from('products')
        .select(_selectWithArtisan)
        .eq('artisan_id', artisanId)
        .eq('is_available', true)
        .neq('id', excludeProductId)
        .order('created_at', ascending: false)
        .limit(6);

    return (rows as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductModel>> fetchSimilarProducts({
    required String category,
    required String excludeProductId,
  }) async {
    final rows = await _client
        .from('products')
        .select(_selectWithArtisan)
        .eq('category', category)
        .eq('is_available', true)
        .neq('id', excludeProductId)
        .order('created_at', ascending: false)
        .limit(6);

    return (rows as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> uploadProductImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (bytes.length > 5 * 1024 * 1024) {
      throw Exception('Ukuran foto maksimal 5 MB.');
    }
    final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = '${DateTime.now().millisecondsSinceEpoch}_$sanitized';
    await _client.storage.from('product-images').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('product-images').getPublicUrl(path);
  }

  Future<String> uploadProductVideo({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (bytes.length > 15 * 1024 * 1024) {
      throw Exception('Ukuran video produk maksimal 15 MB.');
    }
    final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = 'videos/${DateTime.now().millisecondsSinceEpoch}_$sanitized';
    await _client.storage.from('product-images').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true, contentType: 'video/mp4'),
        );
    return _client.storage.from('product-images').getPublicUrl(path);
  }

  Future<ProductModel> createProduct(Map<String, dynamic> payload) async {
    final data = await _client
        .from('products')
        .insert(payload)
        .select(_selectWithArtisan)
        .single();
    return ProductModel.fromJson(data);
  }

  Future<ProductModel> updateProduct(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final data = await _client
        .from('products')
        .update(payload)
        .eq('id', id)
        .select(_selectWithArtisan)
        .single();
    return ProductModel.fromJson(data);
  }

  Future<void> deleteProduct(String id) async {
    await _client.from('products').delete().eq('id', id);
  }
}
