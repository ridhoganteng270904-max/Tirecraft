import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum PaymentMethodType {
  bankTransfer('bank_transfer', 'Transfer Bank'),
  eWallet('e_wallet', 'E-Wallet / QRIS'),
  cashOnDelivery('cash_on_delivery', 'Bayar di Tempat (COD)');

  final String value;
  final String label;

  const PaymentMethodType(this.value, this.label);

  static PaymentMethodType fromString(String? raw) {
    return PaymentMethodType.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => PaymentMethodType.bankTransfer,
    );
  }
}

enum PaymentRecordStatus {
  pendingConfirmation('pending_confirmation', 'Menunggu Konfirmasi', AppColors.warning),
  confirmed('confirmed', 'Terkonfirmasi', AppColors.success),
  rejected('rejected', 'Ditolak', AppColors.danger);

  final String value;
  final String label;
  final Color color;

  const PaymentRecordStatus(this.value, this.label, this.color);

  static PaymentRecordStatus fromString(String? raw) {
    return PaymentRecordStatus.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => PaymentRecordStatus.pendingConfirmation,
    );
  }
}

class PaymentRecordModel {
  final String id;
  final String orderId;
  final String customerId;
  final String artisanId;
  final double amount;
  final PaymentMethodType paymentMethod;
  final String? proofUrl;
  final PaymentRecordStatus status;
  final String? confirmedBy;
  final DateTime? confirmedAt;
  final String? rejectionNote;
  final DateTime createdAt;
  final String? receiptCode;
  final String? customerName;
  final String? artisanName;

  const PaymentRecordModel({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.artisanId,
    required this.amount,
    required this.paymentMethod,
    this.proofUrl,
    required this.status,
    this.confirmedBy,
    this.confirmedAt,
    this.rejectionNote,
    required this.createdAt,
    this.receiptCode,
    this.customerName,
    this.artisanName,
  });

  factory PaymentRecordModel.fromJson(Map<String, dynamic> json) {
    final order = json['orders'] as Map<String, dynamic>?;
    final customer = json['customer'] as Map<String, dynamic>?;
    final artisan = json['artisan'] as Map<String, dynamic>?;
    return PaymentRecordModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      customerId: json['customer_id'] as String,
      artisanId: json['artisan_id'] as String,
      amount: ((json['amount'] as num?) ?? 0).toDouble(),
      paymentMethod: PaymentMethodType.fromString(json['payment_method'] as String?),
      proofUrl: json['proof_url'] as String?,
      status: PaymentRecordStatus.fromString(json['status'] as String?),
      confirmedBy: json['confirmed_by'] as String?,
      confirmedAt: json['confirmed_at'] != null
          ? DateTime.parse(json['confirmed_at'] as String)
          : null,
      rejectionNote: json['rejection_note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      receiptCode: order?['receipt_code'] as String?,
      customerName: customer?['full_name'] as String?,
      artisanName: (artisan?['workshop_name'] as String?)?.isNotEmpty == true
          ? artisan!['workshop_name'] as String
          : artisan?['full_name'] as String?,
    );
  }
}
