import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/payment_record_model.dart';

class PaymentRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  static const String _selectWithMeta =
      '*, orders(receipt_code), customer:profiles!payment_records_customer_id_fkey(full_name), artisan:profiles!payment_records_artisan_id_fkey(full_name, workshop_name)';

  Future<PaymentRecordModel?> fetchByOrderId(String orderId) async {
    final row = await _client
        .from('payment_records')
        .select(_selectWithMeta)
        .eq('order_id', orderId)
        .maybeSingle();
    if (row == null) return null;
    return PaymentRecordModel.fromJson(row);
  }

  Future<List<PaymentRecordModel>> fetchForArtisan(String artisanId) async {
    final rows = await _client
        .from('payment_records')
        .select(_selectWithMeta)
        .eq('artisan_id', artisanId)
        .order('created_at', ascending: false);
    return (rows as List)
        .map((e) => PaymentRecordModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<PaymentRecordModel>> fetchAllForAdmin() async {
    final rows = await _client
        .from('payment_records')
        .select(_selectWithMeta)
        .order('created_at', ascending: false);
    return (rows as List)
        .map((e) => PaymentRecordModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PaymentRecordModel> submitPaymentRecord({
    required String orderId,
    required String customerId,
    required String artisanId,
    required double amount,
    required PaymentMethodType method,
    String? proofUrl,
  }) async {
    final payload = {
      'order_id': orderId,
      'customer_id': customerId,
      'artisan_id': artisanId,
      'amount': amount,
      'payment_method': method.value,
      'proof_url': proofUrl,
      'status': PaymentRecordStatus.pendingConfirmation.value,
      'rejection_note': null,
    };

    final row = await _client
        .from('payment_records')
        .upsert(payload, onConflict: 'order_id')
        .select(_selectWithMeta)
        .single();
    return PaymentRecordModel.fromJson(row);
  }

  Future<void> confirmPayment({
    required String paymentId,
    required String orderId,
    required String confirmerId,
  }) async {
    await _client.from('payment_records').update({
      'status': PaymentRecordStatus.confirmed.value,
      'confirmed_by': confirmerId,
      'confirmed_at': DateTime.now().toUtc().toIso8601String(),
      'rejection_note': null,
    }).eq('id', paymentId);

    await _client.from('orders').update({
      'status': 'in_progress',
    }).eq('id', orderId);
  }

  Future<void> rejectPayment({
    required String paymentId,
    required String note,
  }) async {
    await _client.from('payment_records').update({
      'status': PaymentRecordStatus.rejected.value,
      'rejection_note': note.trim(),
    }).eq('id', paymentId);
  }
}
