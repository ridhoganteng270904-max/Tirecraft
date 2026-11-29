import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/user_profile_model.dart';

class AdminRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  Future<List<UserProfileModel>> fetchAllUsers() async {
    final rows = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return (rows as List)
        .map((e) => UserProfileModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> toggleUserActive(String userId, bool isActive) async {
    await _client
        .from('profiles')
        .update({'is_active': isActive})
        .eq('id', userId);
  }

  Future<void> toggleArtisanVerified(String userId, bool isVerified) async {
    await _client
        .from('profiles')
        .update({'is_verified': isVerified})
        .eq('id', userId);
  }

  Future<List<ProductModel>> fetchAllProducts() async {
    final rows = await _client
        .from('products')
        .select('*, profiles(full_name, workshop_name, workshop_city)')
        .order('created_at', ascending: false);
    return (rows as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<OrderModel>> fetchAllOrders() async {
    final rows = await _client
        .from('orders')
        .select('''
          *,
          products(name, image_url),
          customer:profiles!orders_customer_id_fkey(full_name),
          artisan:profiles!orders_artisan_id_fkey(full_name, workshop_name),
          custom_requests(*)
        ''')
        .order('created_at', ascending: false);
    return (rows as List)
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
