# tirecraft_app

Source code aplikasi mobile Android **TireCraft — Jasa & Penjualan Kerajinan Berbahan Ban Bekas** berbasis **Flutter + GetX + Supabase + Google Gemini AI**.

> Untuk dokumentasi lengkap arsitektur, skema database, perancangan sistem, dan panduan proyek keseluruhan, silakan baca [README.md](../README.md) dan [PERANCANGAN-SISTEM.md](../docs/PERANCANGAN-SISTEM.md).

## Menjalankan & Menguji Modul Flutter

1. Pastikan `tirecraft_app/.env` berisi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` (`sb_publishable_...`).
2. Jalankan perintah berikut dari direktori `tirecraft_app/`:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run --dart-define-from-file=.env
   ```
3. Untuk build APK rilis:
   ```bash
   flutter build apk --release --dart-define-from-file=.env
   ```
