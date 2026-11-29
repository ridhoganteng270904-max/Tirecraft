class CartItemModel {
  final String id;
  final String userId;
  final String productId;
  final String artisanId;
  final int quantity;
  final String? selectedVariation;
  final double priceDelta;
  final String? personalizationNote;
  final String? orderNote;
  final String productName;
  final double basePrice;
  final int stock;
  final String? imageUrl;
  final String artisanName;

  const CartItemModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.artisanId,
    required this.quantity,
    this.selectedVariation,
    this.priceDelta = 0,
    this.personalizationNote,
    this.orderNote,
    required this.productName,
    required this.basePrice,
    required this.stock,
    this.imageUrl,
    required this.artisanName,
  });

  double get unitPrice => (basePrice + priceDelta).clamp(0, double.infinity);
  double get subtotal => unitPrice * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final product = json['products'] as Map<String, dynamic>?;
    final artisan = json['profiles'] as Map<String, dynamic>?;
    return CartItemModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      productId: json['product_id'] as String,
      artisanId: json['artisan_id'] as String,
      quantity: (json['quantity'] as int?) ?? 1,
      selectedVariation: json['selected_variation'] as String?,
      priceDelta: ((json['price_delta'] as num?) ?? 0).toDouble(),
      personalizationNote: json['personalization_note'] as String?,
      orderNote: json['order_note'] as String?,
      productName: (product?['name'] as String?) ?? 'Produk',
      basePrice: ((product?['price'] as num?) ?? 0).toDouble(),
      stock: (product?['stock'] as int?) ?? 0,
      imageUrl: product?['image_url'] as String?,
      artisanName: (artisan?['workshop_name'] as String?)?.isNotEmpty == true
          ? artisan!['workshop_name'] as String
          : (artisan?['full_name'] as String?) ?? 'Pengrajin',
    );
  }
}
