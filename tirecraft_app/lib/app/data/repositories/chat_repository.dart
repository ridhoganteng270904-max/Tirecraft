import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/widgets/order_status_badge.dart';
import '../models/chat_model.dart';
import '../models/order_model.dart';
import 'order_repository.dart';

class ChatRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  static const String _roomSelect = '''
    *,
    customer:profiles!chat_rooms_customer_id_fkey(full_name),
    artisan:profiles!chat_rooms_artisan_id_fkey(full_name, workshop_name)
  ''';

  Future<List<ChatRoomModel>> fetchUserRooms(String userId) async {
    final rows = await _client
        .from('chat_rooms')
        .select(_roomSelect)
        .or('customer_id.eq.$userId,artisan_id.eq.$userId')
        .order('updated_at', ascending: false);

    return (rows as List)
        .map((e) => ChatRoomModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ChatRoomModel> getOrCreateRoom({
    required String customerId,
    required String artisanId,
    String? orderId,
  }) async {
    var query = _client
        .from('chat_rooms')
        .select(_roomSelect)
        .eq('customer_id', customerId)
        .eq('artisan_id', artisanId);

    if (orderId != null) {
      query = query.eq('order_id', orderId);
    } else {
      query = query.isFilter('order_id', null);
    }

    final existing = await query.maybeSingle();
    if (existing != null) {
      return ChatRoomModel.fromJson(existing);
    }

    final created = await _client
        .from('chat_rooms')
        .insert({
          'customer_id': customerId,
          'artisan_id': artisanId,
          'order_id': orderId,
        })
        .select(_roomSelect)
        .single();

    return ChatRoomModel.fromJson(created);
  }

  Stream<List<ChatMessageModel>> streamMessages(String roomId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('room_id', roomId)
        .order('created_at', ascending: true)
        .map(
          (rows) => rows.map(ChatMessageModel.fromJson).toList(),
        );
  }

  Future<void> sendMessage({
    required String roomId,
    required String senderId,
    required String text,
    String? attachmentUrl,
  }) async {
    await _client.from('messages').insert({
      'room_id': roomId,
      'sender_id': senderId,
      'message_text': text.trim(),
      'message_type': ChatMessageType.text.value,
      'attachment_url': attachmentUrl,
    });
  }

  Future<void> sendCustomOffer({
    required String roomId,
    required String senderId,
    required CustomOfferPayload offer,
  }) async {
    await _client.from('messages').insert({
      'room_id': roomId,
      'sender_id': senderId,
      'message_text': 'Penawaran Custom: ${offer.itemName}',
      'message_type': ChatMessageType.customOffer.value,
      'offer_payload': offer.toJson(),
    });
  }

  Future<OrderModel> acceptCustomOffer({
    required ChatRoomModel room,
    required ChatMessageModel offerMessage,
    required CustomOfferPayload offer,
    required String shippingAddress,
    required OrderRepository orderRepo,
  }) async {
    final createdOrder = await orderRepo.createCustomOrder(
      customerId: room.customerId,
      artisanId: room.artisanId,
      itemName: offer.itemName,
      diameterCm: offer.diameterCm,
      lengthCm: offer.lengthCm,
      heightCm: offer.heightCm,
      shippingAddress: shippingAddress,
      notes: 'Penawaran disetujui melalui chat (${offer.estimatedDays} hari)',
      initialPrice: offer.price,
      initialStatus: OrderStatus.waitingPayment,
    );

    await _client.from('messages').update({
      'offer_payload': offer.toJson(overrideStatus: 'accepted'),
    }).eq('id', offerMessage.id);

    await _client.from('chat_rooms').update({
      'order_id': createdOrder.id,
    }).eq('id', room.id);

    return createdOrder;
  }
}
