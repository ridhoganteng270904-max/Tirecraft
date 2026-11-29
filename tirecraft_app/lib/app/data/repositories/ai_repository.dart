import '../../core/config/supabase_config.dart';
import '../models/ai_estimate_model.dart';

class AiRepository {
  Future<AiEstimateModel> estimateCustomCraft({
    required String itemName,
    double? diameterCm,
    double? lengthCm,
    double? heightCm,
    String? notes,
    String? referenceImageBase64,
  }) async {
    final response = await SupabaseConfig.client.functions.invoke(
      'ai-craft-assistant',
      body: {
        'item_name': itemName.trim(),
        'diameter_cm': diameterCm,
        'length_cm': lengthCm,
        'height_cm': heightCm,
        'notes': notes?.trim(),
        'reference_image_base64': referenceImageBase64,
      },
    );

    final data = response.data;
    if (response.status != 200 || data is! Map<String, dynamic>) {
      final errMsg = (data is Map && data['error'] != null)
          ? data['error'].toString()
          : 'Layanan AI sedang tidak tersedia (${response.status}).';
      throw Exception(errMsg);
    }

    if (data['error'] != null) {
      throw Exception(data['error'].toString());
    }

    return AiEstimateModel.fromJson(data);
  }
}
