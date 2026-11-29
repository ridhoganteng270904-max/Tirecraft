class ServiceModel {
  final String id;
  final String artisanId;
  final String title;
  final String? description;
  final double basePrice;
  final int estimatedDays;
  final bool isActive;
  final String? artisanName;
  final String? artisanCity;

  const ServiceModel({
    required this.id,
    required this.artisanId,
    required this.title,
    this.description,
    required this.basePrice,
    required this.estimatedDays,
    this.isActive = true,
    this.artisanName,
    this.artisanCity,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final artisan = json['profiles'] as Map<String, dynamic>?;
    return ServiceModel(
      id: json['id'] as String,
      artisanId: json['artisan_id'] as String,
      title: (json['title'] as String?) ?? '',
      description: json['description'] as String?,
      basePrice: ((json['base_price'] as num?) ?? 0).toDouble(),
      estimatedDays: (json['estimated_days'] as int?) ?? 7,
      isActive: (json['is_active'] as bool?) ?? true,
      artisanName: (artisan?['workshop_name'] as String?)?.isNotEmpty == true
          ? artisan!['workshop_name'] as String
          : artisan?['full_name'] as String?,
      artisanCity: artisan?['workshop_city'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'artisan_id': artisanId,
      'title': title,
      'description': description,
      'base_price': basePrice,
      'estimated_days': estimatedDays,
      'is_active': isActive,
    };
  }
}
