class ReviewModel {
  final String id;
  final String orderId;
  final String? productId;
  final String customerId;
  final String artisanId;
  final int rating;
  final String comment;
  final String? photoUrl;
  final String? artisanReply;
  final DateTime createdAt;
  final String customerName;
  final String? productName;

  const ReviewModel({
    required this.id,
    required this.orderId,
    this.productId,
    required this.customerId,
    required this.artisanId,
    required this.rating,
    required this.comment,
    this.photoUrl,
    this.artisanReply,
    required this.createdAt,
    required this.customerName,
    this.productName,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final customer = json['profiles'] as Map<String, dynamic>?;
    final product = json['products'] as Map<String, dynamic>?;
    return ReviewModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      productId: json['product_id'] as String?,
      customerId: json['customer_id'] as String,
      artisanId: json['artisan_id'] as String,
      rating: (json['rating'] as int?) ?? 5,
      comment: (json['comment'] as String?) ?? '',
      photoUrl: json['photo_url'] as String?,
      artisanReply: json['artisan_reply'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      customerName: (customer?['full_name'] as String?) ?? 'Pelanggan',
      productName: product?['name'] as String?,
    );
  }
}
