class AiEstimateModel {
  final String recommendedTireType;
  final List<String> supportingMaterials;
  final String estimatedPriceRange;
  final String estimatedDays;
  final String artisanBrief;

  const AiEstimateModel({
    required this.recommendedTireType,
    required this.supportingMaterials,
    required this.estimatedPriceRange,
    required this.estimatedDays,
    required this.artisanBrief,
  });

  factory AiEstimateModel.fromJson(Map<String, dynamic> json) {
    final materialsRaw = json['supporting_materials'];
    final materials = materialsRaw is List
        ? materialsRaw.map((e) => e.toString()).toList()
        : <String>[];

    return AiEstimateModel(
      recommendedTireType:
          (json['recommended_tire_type'] as String?) ?? '-',
      supportingMaterials: materials,
      estimatedPriceRange:
          (json['estimated_price_range'] as String?) ?? '-',
      estimatedDays: (json['estimated_days'] as String?) ?? '-',
      artisanBrief: (json['artisan_brief'] as String?) ?? '',
    );
  }

  String toFormattedSummary() {
    return 'Rekomendasi AI: $recommendedTireType | Bahan: ${supportingMaterials.join(", ")} | Estimasi: $estimatedPriceRange ($estimatedDays). Ringkasan: $artisanBrief';
  }
}
