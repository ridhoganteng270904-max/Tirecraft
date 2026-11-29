import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/cart_item_model.dart';

class CartRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  static const String _selectCart = '''
    *,
    products(name, price, stock, image_url),
    profiles!cart_items_artisan_id_fkey(full_name, workshop_name)
  ''';

  Future<List<CartItemModel>> fetchCart(String userId) async {
    final rows = await _client
        .from('cart_items')
        .select(_selectCart)
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addToCart({
    required String userId,
    required String productId,
    required String artisanId,
    required int quantity,
    String? selectedVariation,
    double priceDelta = 0,
    String? personalizationNote,
  }) async {
    await _client.from('cart_items').insert({
      'user_id': userId,
      'product_id': productId,
      'artisan_id': artisanId,
      'quantity': quantity,
      'selected_variation': selectedVariation,
      'price_delta': priceDelta,
      'personalization_note': personalizationNote?.trim(),
    });
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    await _client
        .from('cart_items')
        .update({'quantity': quantity})
        .eq('id', cartItemId);
  }

  Future<void> updateShopOrderNote({
    required String userId,
    required String artisanId,
    required String note,
  }) async {
    await _client
        .from('cart_items')
        .update({'order_note': note.trim()})
        .eq('user_id', userId)
        .eq('artisan_id', artisanId);
  }

  Future<void> removeItem(String cartItemId) async {
    await _client.from('cart_items').delete().eq('id', cartItemId);
  }

  Future<void> clearShopItems({
    required String userId,
    required String artisanId,
  }) async {
    await _client
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('artisan_id', artisanId);
  }
}
