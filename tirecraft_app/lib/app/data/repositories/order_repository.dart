import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/widgets/order_status_badge.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';

class OrderRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  static const String _orderSelect = '''
    *,
    products(name, image_url),
    customer:profiles!orders_customer_id_fkey(full_name),
    artisan:profiles!orders_artisan_id_fkey(full_name, workshop_name),
    custom_requests(*)
  ''';

  Future<List<OrderModel>> fetchCustomerOrders(String customerId) async {
    final rows = await _client
        .from('orders')
        .select(_orderSelect)
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<OrderModel>> fetchArtisanOrders(String artisanId) async {
    final rows = await _client
        .from('orders')
        .select(_orderSelect)
        .eq('artisan_id', artisanId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrderModel> createReadyStockOrder({
    required String customerId,
    required String artisanId,
    required String productId,
    required int quantity,
    required double totalPrice,
    required String shippingAddress,
    String? notes,
    String? selectedVariation,
    String? personalizationNote,
  }) async {
    final data = await _client
        .from('orders')
        .insert({
          'customer_id': customerId,
          'artisan_id': artisanId,
          'order_type': OrderType.product.value,
          'product_id': productId,
          'quantity': quantity,
          'total_price': totalPrice,
          'status': OrderStatus.waitingPayment.value,
          'shipping_address': shippingAddress.trim(),
          'notes': notes?.trim(),
          'selected_variation': selectedVariation,
          'personalization_note': personalizationNote?.trim(),
        })
        .select(_orderSelect)
        .single();

    return OrderModel.fromJson(data);
  }

  Future<List<OrderModel>> createOrdersFromCartGroup({
    required String customerId,
    required List<CartItemModel> items,
    required String shippingAddress,
  }) async {
    final created = <OrderModel>[];
    for (final item in items) {
      final order = await createReadyStockOrder(
        customerId: customerId,
        artisanId: item.artisanId,
        productId: item.productId,
        quantity: item.quantity,
        totalPrice: item.subtotal,
        shippingAddress: shippingAddress,
        notes: item.orderNote,
        selectedVariation: item.selectedVariation,
        personalizationNote: item.personalizationNote,
      );
      created.add(order);
    }
    return created;
  }

  Future<OrderModel> createCustomOrder({
    required String customerId,
    required String artisanId,
    required String itemName,
    double? diameterCm,
    double? lengthCm,
    double? heightCm,
    required String shippingAddress,
    String? notes,
    String? referenceImageUrl,
    String? aiRecommendation,
    double initialPrice = 0,
    OrderStatus initialStatus = OrderStatus.pending,
  }) async {
    final orderRow = await _client
        .from('orders')
        .insert({
          'customer_id': customerId,
          'artisan_id': artisanId,
          'order_type': OrderType.custom.value,
          'quantity': 1,
          'total_price': initialPrice,
          'status': initialStatus.value,
          'shipping_address': shippingAddress.trim(),
          'notes': notes?.trim(),
        })
        .select('id')
        .single();

    final orderId = orderRow['id'] as String;

    await _client.from('custom_requests').insert({
      'order_id': orderId,
      'item_name': itemName.trim(),
      'diameter_cm': diameterCm,
      'length_cm': lengthCm,
      'height_cm': heightCm,
      'notes': notes?.trim(),
      'reference_image_url': referenceImageUrl,
      'ai_recommendation': aiRecommendation,
    });

    final fullOrder = await _client
        .from('orders')
        .select(_orderSelect)
        .eq('id', orderId)
        .single();

    return OrderModel.fromJson(fullOrder);
  }

  Future<String> uploadImage({
    required String bucket,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final path = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  Future<void> attachPaymentProof({
    required String orderId,
    required String proofUrl,
  }) async {
    await _client
        .from('orders')
        .update({'payment_proof_url': proofUrl})
        .eq('id', orderId);
  }

  Future<void> appendProgressPhoto({
    required OrderModel order,
    required String photoUrl,
  }) async {
    final updatedPhotos = [...order.progressPhotos, photoUrl];
    await _client
        .from('orders')
        .update({'progress_photos': updatedPhotos})
        .eq('id', order.id);
  }

  Future<void> updateOrder({
    required String orderId,
    required OrderStatus status,
    double? totalPrice,
    String? courierName,
    String? trackingNumber,
    String? shippingNotes,
    DateTime? shippedAt,
    DateTime? deliveredAt,
  }) async {
    final payload = <String, dynamic>{
      'status': status.value,
      if (totalPrice != null) 'total_price': totalPrice,
      if (courierName != null) 'courier_name': courierName.trim(),
      if (trackingNumber != null) 'tracking_number': trackingNumber.trim(),
      if (shippingNotes != null) 'shipping_notes': shippingNotes.trim(),
      if (shippedAt != null) 'shipped_at': shippedAt.toUtc().toIso8601String(),
      if (deliveredAt != null)
        'delivered_at': deliveredAt.toUtc().toIso8601String(),
    };
    await _client.from('orders').update(payload).eq('id', orderId);
  }
}
