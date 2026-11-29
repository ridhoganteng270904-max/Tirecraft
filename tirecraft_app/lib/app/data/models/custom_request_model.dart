class CustomRequestModel {
  final String id;
  final String orderId;
  final String itemName;
  final double? diameterCm;
  final double? lengthCm;
  final double? heightCm;
  final String? notes;
  final String? referenceImageUrl;
  final String? aiRecommendation;

  const CustomRequestModel({
    required this.id,
    required this.orderId,
    required this.itemName,
    this.diameterCm,
    this.lengthCm,
    this.heightCm,
    this.notes,
    this.referenceImageUrl,
    this.aiRecommendation,
  });

  factory CustomRequestModel.fromJson(Map<String, dynamic> json) {
    return CustomRequestModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      itemName: (json['item_name'] as String?) ?? '',
      diameterCm: (json['diameter_cm'] as num?)?.toDouble(),
      lengthCm: (json['length_cm'] as num?)?.toDouble(),
      heightCm: (json['height_cm'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      referenceImageUrl: json['reference_image_url'] as String?,
      aiRecommendation: json['ai_recommendation'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'order_id': orderId,
      'item_name': itemName,
      'diameter_cm': diameterCm,
      'length_cm': lengthCm,
      'height_cm': heightCm,
      'notes': notes,
      'reference_image_url': referenceImageUrl,
      'ai_recommendation': aiRecommendation,
    };
  }
}
