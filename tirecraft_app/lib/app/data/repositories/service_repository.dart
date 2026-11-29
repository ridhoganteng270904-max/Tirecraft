import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/artisan_summary_model.dart';
import '../models/service_model.dart';
import '../models/user_profile_model.dart';

class ServiceRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  Future<List<ServiceModel>> fetchServices({String? artisanId}) async {
    var query = _client
        .from('services')
        .select('*, profiles(full_name, workshop_name, workshop_city)');

    if (artisanId != null) {
      query = query.eq('artisan_id', artisanId);
    } else {
      query = query.eq('is_active', true);
    }

    final rows = await query.order('created_at', ascending: false);
    return (rows as List)
        .map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserProfileModel>> fetchActiveArtisans() async {
    final rows = await _client
        .from('profiles')
        .select()
        .eq('role', 'artisan')
        .eq('is_active', true)
        .order('full_name');
    return (rows as List)
        .map((e) => UserProfileModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil daftar bengkel aktif lengkap dengan harga jasa terendah dan rating ulasan.
  Future<List<ArtisanSummaryModel>> fetchArtisanSummaries() async {
    final results = await Future.wait([
      _client
          .from('profiles')
          .select()
          .eq('role', 'artisan')
          .eq('is_active', true)
          .order('workshop_name'),
      _client
          .from('services')
          .select('artisan_id, base_price')
          .eq('is_active', true),
      _client.from('reviews').select('artisan_id, rating'),
    ]);

    final artisanRows = results[0] as List;
    final serviceRows = results[1] as List;
    final reviewRows = results[2] as List;

    final minPrices = <String, double>{};
    final serviceCounts = <String, int>{};
    for (final s in serviceRows) {
      final map = s as Map<String, dynamic>;
      final aid = map['artisan_id'] as String?;
      if (aid == null) continue;
      final price = ((map['base_price'] as num?) ?? 0).toDouble();
      serviceCounts[aid] = (serviceCounts[aid] ?? 0) + 1;
      if (!minPrices.containsKey(aid) || price < minPrices[aid]!) {
        minPrices[aid] = price;
      }
    }

    final ratingSums = <String, int>{};
    final ratingCounts = <String, int>{};
    for (final r in reviewRows) {
      final map = r as Map<String, dynamic>;
      final aid = map['artisan_id'] as String?;
      if (aid == null) continue;
      final rating = (map['rating'] as int?) ?? 0;
      ratingSums[aid] = (ratingSums[aid] ?? 0) + rating;
      ratingCounts[aid] = (ratingCounts[aid] ?? 0) + 1;
    }

    return artisanRows.map((row) {
      final profile = UserProfileModel.fromJson(row as Map<String, dynamic>);
      final cnt = ratingCounts[profile.id] ?? 0;
      final avg = cnt > 0 ? ratingSums[profile.id]! / cnt : 0.0;
      return ArtisanSummaryModel(
        profile: profile,
        minServicePrice: minPrices[profile.id],
        serviceCount: serviceCounts[profile.id] ?? 0,
        ratingAvg: avg,
        reviewCount: cnt,
      );
    }).toList();
  }

  Future<ServiceModel> createService(Map<String, dynamic> payload) async {
    final data = await _client
        .from('services')
        .insert(payload)
        .select('*, profiles(full_name, workshop_name, workshop_city)')
        .single();
    return ServiceModel.fromJson(data);
  }

  Future<void> deleteService(String id) async {
    await _client.from('services').delete().eq('id', id);
  }
}
