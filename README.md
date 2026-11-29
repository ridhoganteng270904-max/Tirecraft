# TireCraft — Aplikasi Jasa & Penjualan Kerajinan Berbahan Ban Bekas

**TireCraft** adalah aplikasi mobile Android berbasis **Flutter + GetX** yang mempertemukan pelanggan dengan pengrajin UMKM kerajinan daur ulang ban bekas dalam satu platform (*Single Multi-Role App*). Aplikasi ini menggabungkan marketplace produk jadi (*Ready Stock* & *Pre-Order*), pengajuan jasa *custom* sesuai ukuran, **Asisten Konsultasi AI (Google Gemini API)**, komunikasi *real-time chat* beserta *Custom Offer*, pelacakan progres & pengiriman 5 tahap, hingga tata kelola Admin.

---

## Fitur Utama Berdasarkan Peran (Multi-Role)

### 1. Pelanggan (`customer`)
- **Jelajah Katalog & Penemuan Bengkel:** Cari **Produk** atau **Bengkel**, filter berdasarkan kategori (`Meja & Kursi`, `Pot Bunga`, `Tempat Sampah`, `Dekorasi Dinding`, `Taman & Hewan`, `Lainnya`), filter kota bengkel, dan urutkan bengkel (*Rating Tertinggi* / *Jasa Termurah*).
- **Detail Produk & Etalase Bengkel (*Shopfront*):** Lihat galeri multi-foto, tipe pemenuhan (`Siap Kirim` / `Pre-Order`), variasi harga dinamis, produk serupa, profil bengkel, daftar layanan jasa, tombol **Ikuti Bengkel**, dan simpan ke **Favorit**.
- **Keranjang Multi-Shop & Checkout:** Kelompokkan belanjaan per bengkel dengan catatan pesanan terpisah sebelum *checkout* (`bank_transfer`, `e_wallet`, atau `cash_on_delivery`).
- **Pengajuan Jasa *Custom* + Asisten AI Gemini:** Pilih bengkel tujuan, masukkan dimensi (`Diameter`, `Panjang`, `Tinggi` cm), catatan, serta opsional foto referensi, lalu tekan **Tanya Estimasi AI** untuk memperoleh rekomendasi jenis ban, bahan pendukung, rentang harga Rupiah, estimasi hari pengerjaan, dan ringkasan *brief*.
- **Chat Realtime & Persetujuan Penawaran:** Negosiasi langsung dengan pengrajin (*WebSocket*), kirim lampiran foto, dan setujui **Kartu Penawaran (`Custom Offer`)** langsung dari gelembung chat.
- **Pelacakan 5 Tahap, Bukti Bayar, Nota, Ulasan & Komplain:** Pantau *stepper* pesanan (**Dibuat → Bayar → Diproses → Dikirim → Selesai**), unggah bukti bayar, cek nama kurir & nomor resi, konfirmasi barang diterima, buka **Nota/Struk** (`TC-YYMMDD-XXXX`), beri ulasan bintang + foto, atau ajukan komplain 2 langkah.

### 2. Pengrajin (`artisan`)
- **Ringkasan KPI & Pesanan Masuk:** Pantau pesanan perlu tindakan, sedang diproses, pendapatan terkonfirmasi, dan pembayaran menunggu verifikasi.
- **Kelola Layanan Jasa & Katalog Produk:** CRUD layanan custom (tarif dasar & estimasi hari) serta CRUD produk kerajinan lengkap dengan multi-foto, variasi harga, stok, dan opsi `is_customizable`.
- **Negosiasi, Pembayaran, Progres & Pengiriman:** Tetapkan harga final atau kirim kartu `Custom Offer` di chat, verifikasi bukti transfer pelanggan, unggah **Foto Progres Pengerjaan**, serta input kurir & nomor resi pengiriman.
- **Ulasan & Tanggapan Komplain:** Balas ulasan pembeli dan berikan tanggapan awal pada laporan kendala pelanggan.

### 3. Admin (`admin`)
- **Dashboard Pengawasan:** Ringkasan metrik pengguna, produk, transaksi, pembayaran terkonfirmasi, serta pembayaran tertunda.
- **Manajemen Pengguna & Verifikasi Bengkel:** Aktifkan/nonaktifkan akun dan kelola status verifikasi pengrajin.
- **Pemantauan Katalog & Resolusi Komplain:** Pantau seluruh katalog produk serta selesaikan sengketa komplain yang dieskalasi dari pelanggan/pengrajin.

---

## Arsitektur & Teknologi

| Lapisan | Teknologi & Implementasi |
| :--- | :--- |
| **Mobile App** | Flutter (Dart `>=3.3.0 <4.0.0`), GetX (`^4.6.6`), Material 3 SSOT Theme & Widgets |
| **Database** | Supabase PostgreSQL (13 tabel relasional, trigger otomatis, Row Level Security / RLS) |
| **Autentikasi** | Supabase Auth (JWT + ECC P-256 + `handle_new_user()` pencegah registrasi `admin` publik) |
| **Realtime** | Supabase Realtime WebSocket (`chat_rooms`, `messages`, perubahan pesanan) |
| **Penyimpanan Media** | Supabase Storage (5 buckets: `product-images`, `custom-references`, `payment-proofs`, `chat-attachments`, `evidence-images`) |
| **Serverless AI Proxy** | Supabase Edge Function Deno ([ai-craft-assistant](./supabase/functions/ai-craft-assistant/index.ts)) |
| **Model AI Publik** | Google Gemini API (`gemini-3-flash-preview` dengan fallback otomatis ke `gemini-3.1-flash-lite`) |
| **Keep-Alive Otomasi** | GitHub Actions Cron setiap 3 hari ([supabase-keepalive.yml](./.github/workflows/supabase-keepalive.yml)) |

---

## Struktur Direktori Proyek

```text
.
├── README.md                                        # Dokumentasi utama proyek
├── .github/workflows/
│   └── supabase-keepalive.yml                       # Cron ping Supabase tiap 3 hari (anti auto-pause)
├── docs/                                            # Dokumentasi lengkap analisis & perancangan sistem
│   ├── PERANCANGAN-SISTEM.md                        # Dokumen terpadu: Use Case, Arsitektur & Model AI Publik
│   ├── 01-PRD.md                                    # Product Requirements Document
│   ├── 02-USE-CASE-DAN-USER-FLOW.md                 # Use Case Diagram, Spesifikasi & Sequence Flow
│   ├── 03-ARSITEKTUR-SISTEM.md                      # High-Level & Modular Flutter GetX Architecture
│   ├── 04-DATABASE-SCHEMA-DAN-RLS.md                # ERD, Skema Tabel & Kebijakan RLS
│   ├── 05-RENCANA-INTEGRASI-AI.md                   # Rencana Penggunaan Model AI Publik (Gemini API)
│   ├── 06-ROADMAP-DAN-TEST-PLAN.md                  # Roadmap & Black Box Test Plan
│   └── 07-DESIGN-SYSTEM-DAN-UI-SPEC.md              # Standar Design System (SSOT)
├── supabase/
│   ├── migrations/                                  # 7 skrip SQL berurutan (tabel, storage, grants, fitur, tracking)
│   │   ├── 20261127000001_init_tirecraft.sql
│   │   ├── 20261127000002_storage_buckets.sql
│   │   ├── 20261127000003_grants.sql
│   │   ├── 20261127000004_service_role_grants.sql
│   │   ├── 20261127000005_etsy_features.sql
│   │   ├── 20261127000006_marketplace_overhaul.sql
│   │   └── 20261129000007_shipping_tracking.sql
│   └── functions/
│       └── ai-craft-assistant/index.ts              # Edge Function proxy Gemini API + Guardrail + Context Tarif
├── tirecraft_app/                                   # Source code Flutter (Modular GetX + SSOT)
│   ├── lib/app/
│   │   ├── core/                                    # Config Supabase, Theme SSOT, Utils, Widgets bersama
│   │   ├── data/                                    # 12 Models & 12 Repositories
│   │   ├── routes/                                  # AppRoutes & AppPages
│   │   └── modules/                                 # splash, auth, profile, chat, customer, artisan, admin
│   └── test/                                        # Unit & Widget QA Tests
```

---

## Panduan Setup & Menjalankan Proyek

### 1. Database & Storage Supabase
1. Buka **Supabase Dashboard → SQL Editor** pada project `ihfvvhcnypnsmumpkdfq` (atau project Supabase Anda sendiri).
2. Jalankan seluruh file SQL di `supabase/migrations/` secara berurutan dari `20261127000001` hingga `20261129000007`.
3. Untuk membuat akun **Admin**, buat user baru melalui **Authentication → Users → Add User**, lalu ubah rolenya lewat SQL Editor:
   ```sql
   UPDATE public.profiles SET role = 'admin' WHERE id = '<USER_UUID_ADMIN>';
   ```

### 2. Deploy Edge Function & Secret AI (Google Gemini)
> **Catatan Keamanan:** `GEMINI_API_KEY` **wajib** disimpan di **Supabase Edge Function Secrets**, bukan di file `.env` Flutter agar tidak ikut terbawa saat build APK.

```bash
npx supabase login
npx supabase link --project-ref ihfvvhcnypnsmumpkdfq
npx supabase secrets set GEMINI_API_KEY=your_gemini_api_key
npx supabase functions deploy ai-craft-assistant --no-verify-jwt
```
*(Opsi `--no-verify-jwt` digunakan bila project Supabase memakai kunci JWT ECC P-256 / publishable key `sb_publishable_...`.)*

### 3. Konfigurasi `.env` Flutter
Salin template [tirecraft_app/.env.example](./tirecraft_app/.env.example) menjadi `tirecraft_app/.env` (file `.env` otomatis masuk `.gitignore` dan hanya berisi kredensial publik client Supabase):
```dotenv
SUPABASE_URL=https://ihfvvhcnypnsmumpkdfq.supabase.co
SUPABASE_ANON_KEY=sb_publishable_...
```

### 4. Analisis, Pengujian, Jalankan & Build APK
```bash
cd tirecraft_app
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=.env
```

Untuk membangun APK rilis Android yang siap diuji di perangkat fisik:
```bash
cd tirecraft_app
flutter build apk --release --dart-define-from-file=.env
```
Hasil build berada di `tirecraft_app/build/app/outputs/flutter-apk/app-release.apk`.

---

## Indeks Dokumentasi Perancangan Sistem

- **Dokumen Lengkap Siap-Kumpul (Use Case + Arsitektur + Model AI Publik):** [docs/PERANCANGAN-SISTEM.md](./docs/PERANCANGAN-SISTEM.md)
- **Product Requirements Document (PRD):** [docs/01-PRD.md](./docs/01-PRD.md)
- **Use Case Diagram & User Flow:** [docs/02-USE-CASE-DAN-USER-FLOW.md](./docs/02-USE-CASE-DAN-USER-FLOW.md)
- **Arsitektur Sistem:** [docs/03-ARSITEKTUR-SISTEM.md](./docs/03-ARSITEKTUR-SISTEM.md)
- **Skema Database, ERD, & RLS:** [docs/04-DATABASE-SCHEMA-DAN-RLS.md](./docs/04-DATABASE-SCHEMA-DAN-RLS.md)
- **Rencana Penggunaan Model AI Publik:** [docs/05-RENCANA-INTEGRASI-AI.md](./docs/05-RENCANA-INTEGRASI-AI.md)
- **Roadmap & Black Box Test Plan:** [docs/06-ROADMAP-DAN-TEST-PLAN.md](./docs/06-ROADMAP-DAN-TEST-PLAN.md)
- **Design System & Spesifikasi UI (SSOT):** [docs/07-DESIGN-SYSTEM-DAN-UI-SPEC.md](./docs/07-DESIGN-SYSTEM-DAN-UI-SPEC.md)
