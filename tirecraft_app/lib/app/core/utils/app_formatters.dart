import 'package:intl/intl.dart';

/// Helper format mata uang Rupiah, tanggal, dan dimensi produk.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(num value) => _rupiahFormat.format(value);

  static String dateShort(DateTime date) =>
      DateFormat('dd MMM yyyy', 'id_ID').format(date.toLocal());

  static String timeShort(DateTime date) =>
      DateFormat('HH:mm', 'id_ID').format(date.toLocal());

  static String dimensions({
    double? diameterCm,
    double? lengthCm,
    double? heightCm,
  }) {
    final parts = <String>[];
    if (diameterCm != null && diameterCm > 0) {
      parts.add('Diameter ${diameterCm.toStringAsFixed(0)} cm');
    }
    if (lengthCm != null && lengthCm > 0) {
      parts.add('Panjang ${lengthCm.toStringAsFixed(0)} cm');
    }
    if (heightCm != null && heightCm > 0) {
      parts.add('Tinggi ${heightCm.toStringAsFixed(0)} cm');
    }
    return parts.isEmpty ? '-' : parts.join(', ');
  }
}
