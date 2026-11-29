import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class HelpTermsView extends StatelessWidget {
  const HelpTermsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan & S&K')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            _SectionCard(
              title: 'Panduan Pemesanan Produk Jadi',
              items: [
                '1. Pilih produk di Katalog atau dari halaman Bengkel Pengrajin.',
                '2. Pilih variasi ukuran/finishing dan tulis catatan jika diperlukan.',
                '3. Masukkan ke Keranjang atau langsung Buat Pesanan.',
                '4. Transfer pembayaran lalu unggah bukti bayar pada Detail Pesanan.',
              ],
            ),
            SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Panduan Pesanan Custom (Jasa)',
              items: [
                '1. Kunjungi Bengkel Pengrajin atau buka tab Custom.',
                '2. Gunakan Tanya Estimasi AI untuk gambaran bahan dan biaya awal.',
                '3. Diskusikan ukuran dan desain lewat Chat dengan Pengrajin.',
                '4. Setujui Kartu Penawaran Custom di chat, lalu unggah bukti bayar.',
              ],
            ),
            SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Syarat & Ketentuan (S&K)',
              items: [
                '1. Pelanggan wajib memberikan alamat dan spesifikasi ukuran yang akurat.',
                '2. Pengrajin wajib mengerjakan pesanan sesuai kesepakatan dan mengirim foto progres.',
                '3. Pesanan custom yang sudah diproses tidak dapat dibatalkan sepihak.',
                '4. Kendala pesanan dapat dilaporkan ke pengrajin terlebih dahulu, lalu dieskalasi ke Admin jika belum terselesaikan.',
              ],
            ),
            SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Tentang TireCraft',
              items: [
                'TireCraft adalah platform mobile penjualan kerajinan dan penyedia jasa pembuatan produk berbahan dasar ban bekas untuk mendukung pemasaran pengrajin lokal.',
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<String> items;

  const _SectionCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.sm),
          ...items.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(text, style: AppTextStyles.bodySecondary),
            ),
          ),
        ],
      ),
    );
  }
}
