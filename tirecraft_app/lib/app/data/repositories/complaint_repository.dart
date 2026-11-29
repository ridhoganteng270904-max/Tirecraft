import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/complaint_model.dart';

class ComplaintRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  static const String _selectComplaint = '''
    *,
    reporter:profiles!complaints_reporter_id_fkey(full_name),
    artisan:profiles!complaints_artisan_id_fkey(full_name, workshop_name)
  ''';

  Future<ComplaintModel?> fetchOrderComplaint(String orderId) async {
    final data = await _client
        .from('complaints')
        .select(_selectComplaint)
        .eq('order_id', orderId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (data == null) return null;
    return ComplaintModel.fromJson(data);
  }

  Future<List<ComplaintModel>> fetchArtisanComplaints(String artisanId) async {
    final rows = await _client
        .from('complaints')
        .select(_selectComplaint)
        .eq('artisan_id', artisanId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => ComplaintModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ComplaintModel>> fetchAllComplaints() async {
    final rows = await _client
        .from('complaints')
        .select(_selectComplaint)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => ComplaintModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ComplaintModel> createComplaint({
    required String orderId,
    required String reporterId,
    required String artisanId,
    required String reason,
    String? evidenceUrl,
  }) async {
    final data = await _client
        .from('complaints')
        .insert({
          'order_id': orderId,
          'reporter_id': reporterId,
          'artisan_id': artisanId,
          'reason': reason.trim(),
          'evidence_url': evidenceUrl,
          'status': ComplaintStatus.reportedToArtisan.value,
        })
        .select(_selectComplaint)
        .single();

    return ComplaintModel.fromJson(data);
  }

  Future<void> escalateToAdmin(String complaintId) async {
    await _client.from('complaints').update({
      'status': ComplaintStatus.escalatedToAdmin.value,
    }).eq('id', complaintId);
  }

  Future<void> respondAsArtisan({
    required String complaintId,
    required String note,
  }) async {
    await _client.from('complaints').update({
      'artisan_note': note.trim(),
    }).eq('id', complaintId);
  }

  Future<void> resolveAsAdmin({
    required String complaintId,
    required String resolution,
  }) async {
    await _client.from('complaints').update({
      'status': ComplaintStatus.resolved.value,
      'admin_resolution': resolution.trim(),
    }).eq('id', complaintId);
  }
}
