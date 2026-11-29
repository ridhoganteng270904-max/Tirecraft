import '../../core/widgets/order_status_badge.dart';
import 'custom_request_model.dart';

enum OrderType {
  product('product', 'Produk Jadi'),
  custom('custom', 'Jasa Custom');

  final String value;
  final String label;

  const OrderType(this.value, this.label);

  static OrderType fromString(String? raw) {
    return OrderType.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => OrderType.product,
    );
  }
}

class OrderModel {
  final String id;
  final String receiptCode;
  final String customerId;
  final String artisanId;
  final OrderType orderType;
  final String? productId;
  final int quantity;
  final double totalPrice;
  final OrderStatus status;
  final String? paymentProofUrl;
  final String shippingAddress;
  final String? notes;
  final String? selectedVariation;
  final String? personalizationNote;
  final List<String> progressPhotos;
  final String? courierName;
  final String? trackingNumber;
  final String? shippingNotes;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;
  final DateTime createdAt;
  final String? productName;
  final String? productImageUrl;
  final String? customerName;
  final String? artisanName;
  final CustomRequestModel? customRequest;

  const OrderModel({
    required this.id,
    required this.receiptCode,
    required this.customerId,
    required this.artisanId,
    required this.orderType,
    this.productId,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    this.paymentProofUrl,
    required this.shippingAddress,
    this.notes,
    this.selectedVariation,
    this.personalizationNote,
    this.progressPhotos = const [],
    this.courierName,
    this.trackingNumber,
    this.shippingNotes,
    this.shippedAt,
    this.deliveredAt,
    required this.createdAt,
    this.productName,
    this.productImageUrl,
    this.customerName,
    this.artisanName,
    this.customRequest,
  });

  bool get hasShippingInfo =>
      (courierName != null && courierName!.isNotEmpty) ||
      (trackingNumber != null && trackingNumber!.isNotEmpty) ||
      (shippingNotes != null && shippingNotes!.isNotEmpty);

  String get displayTitle {
    if (orderType == OrderType.custom) {
      return 'Custom: ${customRequest?.itemName ?? 'Kerajinan Ban'}';
    }
    return productName ?? 'Produk Kerajinan Ban';
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final product = json['products'] as Map<String, dynamic>?;
    final customer = json['customer'] as Map<String, dynamic>?;
    final artisan = json['artisan'] as Map<String, dynamic>?;
    final customRaw = json['custom_requests'];

    CustomRequestModel? custom;
    if (customRaw is Map<String, dynamic>) {
      custom = CustomRequestModel.fromJson(customRaw);
    } else if (customRaw is List && customRaw.isNotEmpty) {
      custom =
          CustomRequestModel.fromJson(customRaw.first as Map<String, dynamic>);
    }

    final rawProgress = json['progress_photos'];
    final progressPhotos = rawProgress is List
        ? rawProgress.map((e) => e.toString()).toList()
        : <String>[];

    final rawId = json['id'] as String;
    final prefix = rawId.length >= 6 ? rawId.substring(0, 6) : rawId;
    final fallbackCode = 'TC-${prefix.toUpperCase()}';

    return OrderModel(
      id: rawId,
      receiptCode: (json['receipt_code'] as String?) ?? fallbackCode,
      customerId: json['customer_id'] as String,
      artisanId: json['artisan_id'] as String,
      orderType: OrderType.fromString(json['order_type'] as String?),
      productId: json['product_id'] as String?,
      quantity: (json['quantity'] as int?) ?? 1,
      totalPrice: ((json['total_price'] as num?) ?? 0).toDouble(),
      status: OrderStatus.fromString((json['status'] as String?) ?? 'pending'),
      paymentProofUrl: json['payment_proof_url'] as String?,
      shippingAddress: (json['shipping_address'] as String?) ?? '',
      notes: json['notes'] as String?,
      selectedVariation: json['selected_variation'] as String?,
      personalizationNote: json['personalization_note'] as String?,
      progressPhotos: progressPhotos,
      courierName: json['courier_name'] as String?,
      trackingNumber: json['tracking_number'] as String?,
      shippingNotes: json['shipping_notes'] as String?,
      shippedAt: json['shipped_at'] != null
          ? DateTime.tryParse(json['shipped_at'] as String)
          : null,
      deliveredAt: json['delivered_at'] != null
          ? DateTime.tryParse(json['delivered_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      productName: product?['name'] as String?,
      productImageUrl: product?['image_url'] as String?,
      customerName: customer?['full_name'] as String?,
      artisanName: (artisan?['workshop_name'] as String?)?.isNotEmpty == true
          ? artisan!['workshop_name'] as String
          : artisan?['full_name'] as String?,
      customRequest: custom,
    );
  }
}
