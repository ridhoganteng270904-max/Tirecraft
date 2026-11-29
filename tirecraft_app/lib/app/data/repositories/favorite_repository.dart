import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/product_model.dart';
import '../models/user_profile_model.dart';

class FavoriteRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  Future<Set<String>> fetchFavoriteProductIds(String userId) async {
    final rows = await _client
        .from('favorites')
        .select('product_id')
        .eq('user_id', userId);
    return (rows as List).map((e) => e['product_id'] as String).toSet();
  }

  Future<List<ProductModel>> fetchFavoriteProducts(String userId) async {
    final rows = await _client
        .from('favorites')
        .select(
          'product_id, products(*, profiles(full_name, workshop_name, workshop_city))',
        )
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List)
        .where((e) => e['products'] != null)
        .map((e) => ProductModel.fromJson(e['products'] as Map<String, dynamic>))
        .toList();
  }

  Future<bool> toggleFavorite({
    required String userId,
    required String productId,
    required bool currentlyFavorited,
  }) async {
    if (currentlyFavorited) {
      await _client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
      return false;
    } else {
      await _client.from('favorites').insert({
        'user_id': userId,
        'product_id': productId,
      });
      return true;
    }
  }

  Future<Set<String>> fetchFollowedArtisanIds(String userId) async {
    final rows = await _client
        .from('shop_follows')
        .select('artisan_id')
        .eq('follower_id', userId);
    return (rows as List).map((e) => e['artisan_id'] as String).toSet();
  }

  Future<List<UserProfileModel>> fetchFollowedArtisans(String userId) async {
    final rows = await _client
        .from('shop_follows')
        .select('artisan:profiles!shop_follows_artisan_id_fkey(*)')
        .eq('follower_id', userId)
        .order('created_at', ascending: false);

    return (rows as List)
        .where((e) => e['artisan'] != null)
        .map((e) => UserProfileModel.fromJson(e['artisan'] as Map<String, dynamic>))
        .toList();
  }

  Future<bool> toggleFollow({
    required String followerId,
    required String artisanId,
    required bool currentlyFollowing,
  }) async {
    if (currentlyFollowing) {
      await _client
          .from('shop_follows')
          .delete()
          .eq('follower_id', followerId)
          .eq('artisan_id', artisanId);
      return false;
    } else {
      await _client.from('shop_follows').insert({
        'follower_id': followerId,
        'artisan_id': artisanId,
      });
      return true;
    }
  }
}
