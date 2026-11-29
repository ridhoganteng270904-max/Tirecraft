import 'user_profile_model.dart';

/// Ringkasan terstruktur (SSOT) bengkel pengrajin untuk pencarian & pembandingan di Katalog dan Custom Order.
class ArtisanSummaryModel {
  final UserProfileModel profile;
  final double? minServicePrice;
  final int serviceCount;
  final double ratingAvg;
  final int reviewCount;

  const ArtisanSummaryModel({
    required this.profile,
    this.minServicePrice,
    this.serviceCount = 0,
    this.ratingAvg = 0,
    this.reviewCount = 0,
  });

  String get id => profile.id;
  String get displayName => profile.displayArtisanName;
  String get city => profile.workshopCity ?? 'Pengrajin Lokal';
  bool get isVerified => profile.isVerified;
}
