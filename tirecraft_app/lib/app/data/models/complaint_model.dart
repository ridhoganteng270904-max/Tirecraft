import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum ComplaintStatus {
  reportedToArtisan(
    'reported_to_artisan',
    'Menunggu Tanggapan Pengrajin',
    AppColors.warning,
  ),
  escalatedToAdmin(
    'escalated_to_admin',
    'Ditangani Admin',
    AppColors.danger,
  ),
  resolved('resolved', 'Selesai', AppColors.success);

  final String value;
  final String label;
  final Color color;

  const ComplaintStatus(this.value, this.label, this.color);

  static ComplaintStatus fromString(String? raw) {
    return ComplaintStatus.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => ComplaintStatus.reportedToArtisan,
    );
  }
}

class ComplaintModel {
  final String id;
  final String orderId;
  final String reporterId;
  final String artisanId;
  final String reason;
  final String? evidenceUrl;
  final ComplaintStatus status;
  final String? artisanNote;
  final String? adminResolution;
  final DateTime createdAt;
  final String? reporterName;
  final String? artisanName;

  const ComplaintModel({
    required this.id,
    required this.orderId,
    required this.reporterId,
    required this.artisanId,
    required this.reason,
    this.evidenceUrl,
    required this.status,
    this.artisanNote,
    this.adminResolution,
    required this.createdAt,
    this.reporterName,
    this.artisanName,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    final reporter = json['reporter'] as Map<String, dynamic>?;
    final artisan = json['artisan'] as Map<String, dynamic>?;
    return ComplaintModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      reporterId: json['reporter_id'] as String,
      artisanId: json['artisan_id'] as String,
      reason: (json['reason'] as String?) ?? '',
      evidenceUrl: json['evidence_url'] as String?,
      status: ComplaintStatus.fromString(json['status'] as String?),
      artisanNote: json['artisan_note'] as String?,
      adminResolution: json['admin_resolution'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      reporterName: reporter?['full_name'] as String?,
      artisanName: (artisan?['workshop_name'] as String?)?.isNotEmpty == true
          ? artisan!['workshop_name'] as String
          : artisan?['full_name'] as String?,
    );
  }
}
