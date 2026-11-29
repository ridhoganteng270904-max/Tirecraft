enum FulfillmentType {
  readyStock('ready_stock', 'Siap Kirim'),
  madeToOrder('made_to_order', 'Pre-Order');

  final String value;
  final String label;

  const FulfillmentType(this.value, this.label);

  static FulfillmentType fromString(String? raw) {
    return FulfillmentType.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => FulfillmentType.readyStock,
    );
  }
}

class ProductVariationOption {
  final String label;
  final double priceDelta;

  const ProductVariationOption({
    required this.label,
    required this.priceDelta,
  });

  factory ProductVariationOption.fromJson(Map<String, dynamic> json) {
    return ProductVariationOption(
      label: (json['label'] as String?) ?? '',
      priceDelta: ((json['price_delta'] as num?) ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'price_delta': priceDelta,
      };
}

class ProductModel {
  final String id;
  final String artisanId;
  final String name;
  final String category;
  final String? description;
  final double? diameterCm;
  final double? heightCm;
  final double price;
  final double? originalPrice;
  final int stock;
  final String? imageUrl;
  final List<String> mediaUrls;
  final String? videoUrl;
  final bool isAvailable;
  final FulfillmentType fulfillmentType;
  final int processingDays;
  final bool isCustomizable;
  final List<ProductVariationOption> variations;
  final String? productionAddress;
  final String? productionCity;
  final String? materials;
  final String? style;
  final double ratingAvg;
  final int reviewCount;
  final int salesCount;
  final DateTime createdAt;
  final String? artisanName;
  final String? artisanCity;

  const ProductModel({
    required this.id,
    required this.artisanId,
    required this.name,
    required this.category,
    this.description,
    this.diameterCm,
    this.heightCm,
    required this.price,
    this.originalPrice,
    required this.stock,
    this.imageUrl,
    this.mediaUrls = const [],
    this.videoUrl,
    this.isAvailable = true,
    this.fulfillmentType = FulfillmentType.readyStock,
    this.processingDays = 3,
    this.isCustomizable = false,
    this.variations = const [],
    this.productionAddress,
    this.productionCity,
    this.materials,
    this.style,
    this.ratingAvg = 0,
    this.reviewCount = 0,
    this.salesCount = 0,
    required this.createdAt,
    this.artisanName,
    this.artisanCity,
  });

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercent {
    if (!hasDiscount || originalPrice == null || originalPrice! <= 0) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  List<String> get galleryImages {
    final list = <String>[];
    for (final url in mediaUrls) {
      if (url.trim().isNotEmpty && !list.contains(url.trim())) {
        list.add(url.trim());
      }
    }
    if (imageUrl != null &&
        imageUrl!.trim().isNotEmpty &&
        !list.contains(imageUrl!.trim())) {
      list.insert(0, imageUrl!.trim());
    }
    return list;
  }

  String? get primaryImage =>
      galleryImages.isNotEmpty ? galleryImages.first : null;

  String get displayCity {
    if (productionCity != null && productionCity!.trim().isNotEmpty) {
      return productionCity!.trim();
    }
    if (artisanCity != null && artisanCity!.trim().isNotEmpty) {
      return artisanCity!.trim();
    }
    return 'Indonesia';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final artisan = json['profiles'] as Map<String, dynamic>?;
    final rawVars = json['variations'];
    final variations = rawVars is List
        ? rawVars
            .whereType<Map<String, dynamic>>()
            .map(ProductVariationOption.fromJson)
            .toList()
        : <ProductVariationOption>[];

    final rawMedia = json['media_urls'];
    final mediaUrls = rawMedia is List
        ? rawMedia
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    return ProductModel(
      id: json['id'] as String,
      artisanId: json['artisan_id'] as String,
      name: (json['name'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Lainnya',
      description: json['description'] as String?,
      diameterCm: (json['diameter_cm'] as num?)?.toDouble(),
      heightCm: (json['height_cm'] as num?)?.toDouble(),
      price: ((json['price'] as num?) ?? 0).toDouble(),
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      stock: (json['stock'] as int?) ?? 0,
      imageUrl: json['image_url'] as String?,
      mediaUrls: mediaUrls,
      videoUrl: json['video_url'] as String?,
      isAvailable: (json['is_available'] as bool?) ?? true,
      fulfillmentType:
          FulfillmentType.fromString(json['fulfillment_type'] as String?),
      processingDays: (json['processing_days'] as int?) ?? 3,
      isCustomizable: (json['is_customizable'] as bool?) ?? false,
      variations: variations,
      productionAddress: json['production_address'] as String?,
      productionCity: json['production_city'] as String?,
      materials: json['materials'] as String?,
      style: json['style'] as String?,
      ratingAvg: ((json['rating_avg'] as num?) ?? 0).toDouble(),
      reviewCount: (json['review_count'] as int?) ?? 0,
      salesCount: (json['sales_count'] as int?) ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      artisanName: (artisan?['workshop_name'] as String?)?.isNotEmpty == true
          ? artisan!['workshop_name'] as String
          : artisan?['full_name'] as String?,
      artisanCity: artisan?['workshop_city'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final gallery = galleryImages;
    return {
      'artisan_id': artisanId,
      'name': name,
      'category': category,
      'description': description,
      'diameter_cm': diameterCm,
      'height_cm': heightCm,
      'price': price,
      'original_price': originalPrice,
      'stock': stock,
      'image_url': gallery.isNotEmpty ? gallery.first : imageUrl,
      'media_urls': gallery,
      'video_url': videoUrl,
      'is_available': isAvailable,
      'fulfillment_type': fulfillmentType.value,
      'processing_days': processingDays,
      'is_customizable': isCustomizable,
      'variations': variations.map((e) => e.toJson()).toList(),
      'production_address': productionAddress,
      'production_city': productionCity,
      'materials': materials,
      'style': style,
    };
  }
}
