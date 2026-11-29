import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/user_profile_model.dart';

class AuthRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;

  Future<UserProfileModel?> fetchCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return null;
    return UserProfileModel.fromJson(data);
  }

  Future<UserProfileModel> fetchProfileById(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return UserProfileModel.fromJson(data);
  }

  Future<UserProfileModel> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    if (response.user == null) {
      throw const AuthException('Invalid login credentials');
    }

    final profile = await fetchCurrentProfile();
    if (profile == null) {
      throw const AuthException('Profil pengguna tidak ditemukan.');
    }
    if (!profile.isActive) {
      await _client.auth.signOut();
      throw const AuthException('Akun Anda dinonaktifkan oleh Admin.');
    }
    return profile;
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String address,
    required UserRole role,
    String? workshopName,
    String? workshopCity,
  }) async {
    final safeRole = role == UserRole.pengrajin ? 'artisan' : 'customer';
    await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': fullName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'role': safeRole,
        if (workshopName != null && workshopName.trim().isNotEmpty)
          'workshop_name': workshopName.trim(),
        if (workshopCity != null && workshopCity.trim().isNotEmpty)
          'workshop_city': workshopCity.trim(),
      },
    );
  }

  Future<UserProfileModel> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
    required String address,
    String? workshopName,
    String? workshopCity,
    String? shopDescription,
    String? shopPolicies,
  }) async {
    final payload = <String, dynamic>{
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      if (workshopName != null) 'workshop_name': workshopName.trim(),
      if (workshopCity != null) 'workshop_city': workshopCity.trim(),
      if (shopDescription != null) 'shop_description': shopDescription.trim(),
      if (shopPolicies != null) 'shop_policies': shopPolicies.trim(),
    };

    final updated = await _client
        .from('profiles')
        .update(payload)
        .eq('id', userId)
        .select()
        .single();

    return UserProfileModel.fromJson(updated);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
