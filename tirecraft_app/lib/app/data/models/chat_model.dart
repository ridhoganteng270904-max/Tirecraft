enum ChatMessageType {
  text('text'),
  customOffer('custom_offer'),
  progressPhoto('progress_photo');

  final String value;
  const ChatMessageType(this.value);

  static ChatMessageType fromString(String? raw) {
    return ChatMessageType.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => ChatMessageType.text,
    );
  }
}

class CustomOfferPayload {
  final String itemName;
  final double? diameterCm;
  final double? lengthCm;
  final double? heightCm;
  final int estimatedDays;
  final double price;
  final String status; // pending | accepted | declined

  const CustomOfferPayload({
    required this.itemName,
    this.diameterCm,
    this.lengthCm,
    this.heightCm,
    required this.estimatedDays,
    required this.price,
    this.status = 'pending',
  });

  factory CustomOfferPayload.fromJson(Map<String, dynamic> json) {
    return CustomOfferPayload(
      itemName: (json['item_name'] as String?) ?? 'Kerajinan Custom',
      diameterCm: (json['diameter_cm'] as num?)?.toDouble(),
      lengthCm: (json['length_cm'] as num?)?.toDouble(),
      heightCm: (json['height_cm'] as num?)?.toDouble(),
      estimatedDays: (json['estimated_days'] as int?) ?? 5,
      price: ((json['price'] as num?) ?? 0).toDouble(),
      status: (json['status'] as String?) ?? 'pending',
    );
  }

  Map<String, dynamic> toJson({String? overrideStatus}) => {
        'item_name': itemName,
        'diameter_cm': diameterCm,
        'length_cm': lengthCm,
        'height_cm': heightCm,
        'estimated_days': estimatedDays,
        'price': price,
        'status': overrideStatus ?? status,
      };
}

class ChatRoomModel {
  final String id;
  final String customerId;
  final String artisanId;
  final String? orderId;
  final String? lastMessage;
  final DateTime updatedAt;
  final String? customerName;
  final String? artisanName;

  const ChatRoomModel({
    required this.id,
    required this.customerId,
    required this.artisanId,
    this.orderId,
    this.lastMessage,
    required this.updatedAt,
    this.customerName,
    this.artisanName,
  });

  String counterpartName(String currentUserId) {
    if (currentUserId == customerId) {
      return artisanName ?? 'Pengrajin';
    }
    return customerName ?? 'Pelanggan';
  }

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>?;
    final artisan = json['artisan'] as Map<String, dynamic>?;
    return ChatRoomModel(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      artisanId: json['artisan_id'] as String,
      orderId: json['order_id'] as String?,
      lastMessage: json['last_message'] as String?,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      customerName: customer?['full_name'] as String?,
      artisanName: (artisan?['workshop_name'] as String?)?.isNotEmpty == true
          ? artisan!['workshop_name'] as String
          : artisan?['full_name'] as String?,
    );
  }
}

class ChatMessageModel {
  final String id;
  final String roomId;
  final String senderId;
  final String messageText;
  final String? attachmentUrl;
  final ChatMessageType messageType;
  final CustomOfferPayload? offerPayload;
  final bool isRead;
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.messageText,
    this.attachmentUrl,
    this.messageType = ChatMessageType.text,
    this.offerPayload,
    this.isRead = false,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final offerRaw = json['offer_payload'];
    return ChatMessageModel(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      senderId: json['sender_id'] as String,
      messageText: (json['message_text'] as String?) ?? '',
      attachmentUrl: json['attachment_url'] as String?,
      messageType: ChatMessageType.fromString(json['message_type'] as String?),
      offerPayload: offerRaw is Map<String, dynamic>
          ? CustomOfferPayload.fromJson(offerRaw)
          : null,
      isRead: (json['is_read'] as bool?) ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}
