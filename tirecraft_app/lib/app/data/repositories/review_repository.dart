import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/review_model.dart';

class ReviewRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  static const String _selectReview = '''
    *,
    profiles!reviews_customer_id_fkey(full_name),
    products(name)
  ''';

  Future<List<ReviewModel>> fetchProductReviews(String productId) async {
    final rows = await _client
        .from('reviews')
        .select(_selectReview)
        .eq('product_id', productId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ReviewModel>> fetchArtisanReviews(String artisanId) async {
    final rows = await _client
        .from('reviews')
        .select(_selectReview)
        .eq('artisan_id', artisanId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ReviewModel?> fetchOrderReview(String orderId) async {
    final data = await _client
        .from('reviews')
        .select(_selectReview)
        .eq('order_id', orderId)
        .maybeSingle();

    if (data == null) return null;
    return ReviewModel.fromJson(data);
  }

  Future<ReviewModel> createReview({
    required String orderId,
    String? productId,
    required String customerId,
    required String artisanId,
    required int rating,
    required String comment,
    String? photoUrl,
  }) async {
    final data = await _client
        .from('reviews')
        .insert({
          'order_id': orderId,
          'product_id': productId,
          'customer_id': customerId,
          'artisan_id': artisanId,
          'rating': rating,
          'comment': comment.trim(),
          'photo_url': photoUrl,
        })
        .select(_selectReview)
        .single();

    return ReviewModel.fromJson(data);
  }

  Future<void> replyReview({
    required String reviewId,
    required String replyText,
  }) async {
    await _client.from('reviews').update({
      'artisan_reply': replyText.trim(),
      'replied_at': DateTime.now().toIso8601String(),
    }).eq('id', reviewId);
  }
}
