enum UserRole {
  pelanggan('customer', 'Pelanggan'),
  pengrajin('artisan', 'Pengrajin'),
  admin('admin', 'Admin');

  final String value;
  final String label;

  const UserRole(this.value, this.label);

  static UserRole fromString(String? raw) {
    return UserRole.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => UserRole.pelanggan,
    );
  }
}

class UserProfileModel {
  final String id;
  final String fullName;
  final String? phone;
  final String? address;
  final UserRole role;
  final String? avatarUrl;
  final String? workshopName;
  final String? workshopCity;
  final String? shopDescription;
  final String? shopPolicies;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;

  const UserProfileModel({
    required this.id,
    required this.fullName,
    this.phone,
    this.address,
    required this.role,
    this.avatarUrl,
    this.workshopName,
    this.workshopCity,
    this.shopDescription,
    this.shopPolicies,
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
  });

  String get displayArtisanName =>
      (workshopName != null && workshopName!.trim().isNotEmpty)
          ? workshopName!
          : fullName;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?) ?? 'Pengguna',
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      role: UserRole.fromString(json['role'] as String?),
      avatarUrl: json['avatar_url'] as String?,
      workshopName: json['workshop_name'] as String?,
      workshopCity: json['workshop_city'] as String?,
      shopDescription: json['shop_description'] as String?,
      shopPolicies: json['shop_policies'] as String?,
      isVerified: (json['is_verified'] as bool?) ?? false,
      isActive: (json['is_active'] as bool?) ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}
