# Design System (SSOT) & UI Specification

Dokumen ini menjadi **Single Source of Truth (SSOT)** untuk seluruh tampilan antarmuka aplikasi **TireCraft** di Flutter. Tujuannya agar UI antar-halaman (Pelanggan, Pengrajin, Admin) konsisten, fungsional, memiliki karakter bengkel kerajinan daur ulang yang autentik, serta **bebas dari desain generik** (gradasi ungu generik, bayangan berlebihan, tata letak penuh emoji, atau warna/ukuran yang di-*hardcode*).

---

## 1. Prinsip Desain & Standar Konsistensi UI

| Aturan | Wajib Diterapkan | Dilarang |
| :--- | :--- | :--- |
| **Single Source of Truth** | Semua warna, tipografi, jarak, dan radius wajib memanggil `AppColors`, `AppTextStyles`, `AppSpacing`, dan `AppRadius`. | Menulis `Color(0xFF...)`, `Colors.blue`, atau `EdgeInsets.all(13)` secara langsung di dalam *View*. |
| **Karakter Visual** | Palet *Industrial Craft* (karet vulkanisir gelap, kanvas hangat, aksen *amber* bengkel) dengan *border* tipis `1px` yang bersih. | Gradasi ungu/biru neon generik, *glassmorphism* berlebihan, atau kartu mengambang dengan `elevation` tinggi. |
| **Kejelasan Data** | Angka harga (`Rp 350.000`) dan dimensi (`Ø 70 × T 45 cm`) memakai `tabularFigures` agar sejajar rapi. | Teks bertele-tele, *badge* warna-warni tanpa arti, atau ikon emoji di judul tombol. |
| **Status & Feedback** | Status pesanan (`pending`, `negotiating`, `waiting_payment`, `in_progress`, `completed`, `cancelled`) hanya dirender oleh **1 widget**: `OrderStatusBadge`. | Membuat logika `if/else` warna status berulang di setiap halaman. |
| **Empty & Error State** | Setiap daftar (katalog, pesanan, chat) wajib punya *Empty State* yang jelas dengan 1 tombol aksi (*CTA*). | Layar putih kosong atau spinner *loading* tanpa batas saat data kosong/error. |

---

## 1.1. Mobile-First Design Rules (Ergonomi Layar Kecil)
Seluruh tata letak dirancang mulai dari ukuran layar Android kompak (**360×640 dp**) sebelum beradaptasi ke layar lebih besar:

1. **Thumb-Zone & Bottom Navigation:** Navigasi utama dan aksi primer (*Pesan Sekarang*, *Kirim Pengajuan*, *Kirim Chat*) diletakkan di area bawah layar agar mudah dijangkau ibu jari satu tangan.
2. **Minimum Touch Target `48×48 dp`:** Seluruh tombol, ikon aksi, chip filter, dan item daftar wajib memiliki area sentuh minimal `48×48 dp` (Material Accessibility Standard).
3. **Single-Column & Anti-Overflow:** Form, detail pesanan, dan panel Admin menggunakan tata letak **1 kolom vertikal**; teks panjang memakai `maxLines` + `TextOverflow.ellipsis` dan baris fleksibel memakai `Expanded`/`Flexible` agar bebas *yellow-black overflow* di layar `360dp`.
4. **Keyboard-Aware & SafeArea:** Setiap halaman wajib dibungkus `SafeArea` dan form panjang (*Register*, *Custom Order*, *CRUD Produk*) wajib menggunakan `SingleChildScrollView` + `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` agar tombol submit tidak tertutup *soft keyboard*.
5. **Progressive Disclosure:** Kartu di daftar (katalog & pesanan) hanya menampilkan **3–4 informasi inti** (foto, judul, harga/status, 1 metadata); detail teknis (dimensi, catatan, hasil AI, bukti bayar) dibuka pada halaman detail agar layar tetap lega.

---

## 2. Design Tokens (Siap Terjemah ke `lib/app/core/theme/`)

### 2.1. Color Palette (`AppColors`)
Mengambil inspirasi dari material **ban bekas (charcoal rubber)**, **kertas/kanvas bengkel (warm off-white)**, dan **aksen pengrajin (workshop amber)**:

| Token | Hex | Penggunaan |
| :--- | :--- | :--- |
| `bgPrimary` | `#F7F6F2` | Latar belakang utama semua halaman (*Warm Off-White*) |
| `surface` | `#FFFFFF` | Permukaan *card*, *bottom sheet*, *input field* |
| `surfaceSubtle` | `#EFECE6` | Latar belakang sekunder (tag kategori, *chip* non-aktif) |
| `border` | `#E2DFD7` | Garis tepi `1px` pada *card* dan *input field* |
| `textPrimary` | `#1C1E21` | Judul, harga, teks utama (*Charcoal Rubber*) |
| `textSecondary` | `#5F6368` | Subjudul, label form, metadata tanggal |
| `textMuted` | `#9AA0A6` | *Placeholder* input, teks non-aktif |
| `primary` | `#1F2421` | Tombol utama (*Primary CTA*), AppBar teks/ikon |
| `accent` | `#C86D1F` | Aksen bengkel (*Workshop Amber*) untuk tombol *Custom Order* / *highlight* penting |
| `success` | `#2E6F40` | Status `completed` / stok tersedia |
| `warning` | `#B45309` | Status `pending` / `waiting_payment` |
| `info` | `#1D4ED8` | Status `negotiating` / `in_progress` |
| `danger` | `#B91C1C` | Status `cancelled` / tombol hapus / error validasi |

### 2.2. Typography (`AppTextStyles`)
Menggunakan font **`Plus Jakarta Sans`** (tersedia via `google_fonts`) agar bersih, modern, dan mudah dibaca di layar kecil:

| Token | Ukuran | Weight | Line Height | Penggunaan |
| :--- | :--- | :--- | :--- | :--- |
| `h1` | `22sp` | Bold (700) | `1.3` | Judul halaman utama |
| `h2` | `18sp` | SemiBold (600) | `1.35` | Judul section / nama produk di detail |
| `h3` | `15sp` | SemiBold (600) | `1.4` | Judul kartu produk / nama pengrajin |
| `body` | `14sp` | Regular (400) | `1.5` | Deskripsi produk, isi pesan chat |
| `caption` | `12sp` | Medium (500) | `1.4` | Label form, tanggal, badge status |
| `price` | `15sp` | Bold (700) | `1.2` | Nominal harga (dengan `FontFeature.tabularFigures()`) |

### 2.3. Spacing & Radius (`AppSpacing` & `AppRadius`)
Menggunakan skala kelipatan **4dp** (*4-point grid system*):
- `xs = 4.0`, `sm = 8.0`, `md = 12.0`, `lg = 16.0`, `xl = 24.0`, `xxl = 32.0`
- **Page Horizontal Padding:** selalu `16.0` (`AppSpacing.lg`)
- **Card Radius:** `12.0` (`AppRadius.md`)
- **Button & Input Radius:** `10.0` (`AppRadius.sm`)
- **Chip / Badge Radius:** `999.0` (`AppRadius.pill`)

---

## 3. Komponen UI Reusable (SSOT Widget Library)

Semua modul wajib menggunakan komponen bersama di `lib/app/core/widgets/`:

1. **`AppButton`**: Mendukung varian `primary`, `accent`, `outline`, dan `danger`, dengan properti `isLoading` bawaan (mengganti teks dengan indikator *loading* tanpa mengubah tinggi tombol).
2. **`AppTextField`**: Input standar dengan label di atas, *border* `1px`, dukungan `suffixText` (contoh: `"cm"` untuk input diameter/panjang/tinggi), dan pesan error terintegrasi.
3. **`ProductCard`**: Kartu produk seragam (rasio gambar `1:1` atau `4:3`, kategori chip, nama maksimal 2 baris, harga `tabularFigures`, dan info stok).
4. **`OrderStatusBadge`**: Satu-satunya widget pemetaan enum `OrderStatus` ke label Bahasa Indonesia + warna latar lembut (*tinted background* 12% opacity) + warna teks kontras.
5. **`EmptyStateWidget`**: Ikon garis sederhana + judul singkat + 1 kalimat penjelasan + tombol aksi opsional.

---

## 4. Inventaris Layar Lengkap & Pola Navigasi (24 Layar)

Untuk menjaga tata letak tetap bersih dan *mobile-first*, fitur **Chat** menggunakan pola **Floating Chat Action Button (FAB)** dan akses kontekstual dari Produk/Bengkel/Pesanan, sementara **Variasi & Personalisasi** pada Detail Produk dibuka melalui **Bottom Sheet** dari *Sticky Bottom Bar*.

### A. Autentikasi & Umum (3 Layar)
1. **Splash Screen:** Cek sesi JWT & redirect otomatis sesuai *role*.
2. **Login Screen:** Form email & kata sandi dengan `ErrorMapper` ramah pengguna awam.
3. **Register Screen:** Form nama, email, no. HP, alamat, kata sandi, dan *role selector* (`Pelanggan` / `Pengrajin`).

### B. Role Pelanggan (11 Layar + Floating Chat)
- **Bottom Navigation (4 Tab):** `Katalog` | `Custom` | `Pesanan` | `Profil` (+ **Floating Chat FAB** & Ikon **Keranjang** di AppBar)
4. **Katalog Beranda:** Search bar (pivot Produk/Bengkel), *Filter & Sort Bottom Sheet*, *carousel* **Bengkel Pilihan**, banner layanan custom, dan grid 2 kolom `ProductCard` (dengan tombol ♥ Favorit & badge `Siap Kirim`/`Pre-Order`).
5. **Halaman Bengkel (*Shopfront*):** Profil bengkel, tombol `Ikuti Bengkel`, Tentang & Kebijakan Bengkel, etalase produk, daftar layanan (*Mulai dari Rp ...*), dan tombol **`Tanya / Ajukan Custom`**.
6. **Detail Produk (PDP):** Galeri foto, badge ketersediaan, spesifikasi dimensi, profil bengkel (klik ke *Shopfront*), *carousel* **"Lainnya dari Bengkel Ini"** & **"Produk Serupa"**, ulasan pembeli + balasan pengrajin, serta *Sticky Bottom Bar* (`Chat`, `+ Keranjang`, `Beli`) yang membuka **Bottom Sheet Variasi & Personalisasi**.
7. **Keranjang Multi-Shop:** Pengelompokan item per bengkel, ubah qty, catatan per bengkel, dan checkout per bengkel.
8. **Checkout:** Ringkasan item/variasi, alamat pengiriman, catatan, tombol buat pesanan.
9. **Ajukan Jasa Custom + Asisten AI:** Pilih bengkel via kartu/halaman bengkel (atau pilih cepat), isi dimensi (`Ø/P/T cm`), unggah foto referensi, **Tanya Estimasi AI**, serta opsi **"Konsultasi via Chat Pengrajin"**.
10. **Daftar Pesanan Saya:** Filter status, daftar kartu pesanan ringkas.
11. **Detail Pesanan, Stepper, Nota, Ulasan & Komplain:** *Timeline stepper*, foto progres dari pengrajin, **Lihat Nota/Struk**, upload bukti bayar, form **Beri Ulasan** (saat `Selesai`), dan **Ajukan Komplain**.
12. **Favorit & Bengkel Diikuti:** Daftar produk yang disimpan (`♥`) dan bengkel yang diikuti.
13. **Profil Pelanggan:** Menu terstruktur (*Edit Profil*, *Favorit & Diikuti*, *Panduan Pemesanan*, *Syarat & Ketentuan*, *Keluar*).
14. **Panduan & Syarat Ketentuan:** Informasi alur order/custom, pembayaran, serta hak dan kewajiban pengguna.

### C. Role Pengrajin / Penyedia Jasa (6 Layar + Floating Chat)
- **Bottom Navigation (4 Tab):** `Pesanan` | `Produk` | `Layanan` | `Profil` (+ **Floating Chat FAB**)
15. **Pesanan Masuk & Command Center:** 3 kartu KPI (*Perlu Tindakan*, *Dikerjakan*, *Total Penjualan*), filter status, unggah **Foto Progres**, serta balas ulasan & tanggapi komplain.
16. **Kelola Katalog Produk (List):** Filter `Aktif / Habis`, edit cepat, hapus, dan tambah produk.
17. **Form Tambah / Edit Produk:** Upload foto, kategori, tipe (`Siap Kirim` / `Pre-Order`), hari proses, variasi harga, dan opsi custom.
18. **Kelola Layanan Jasa & Profil Bengkel:** Edit deskripsi/kebijakan bengkel serta daftar layanan *custom*.
19. **Ulasan & Komplain Masuk Pengrajin:** Lihat dan balas ulasan pembeli serta tanggapi laporan kendala pesanan.
20. **Profil Pengrajin:** Edit akun/bengkel, S&K, dan Keluar.

### D. Role Admin (2 Layar)
- **Bottom Navigation (4 Tab):** `Ringkasan` | `Pengguna` | `Produk` | `Komplain`
21. **Dashboard Admin & Pantau Transaksi:** Statistik ringkas + daftar seluruh transaksi.
22. **Kelola Pengguna, Verifikasi Bengkel, Produk, & Resolusi Komplain:** Aktif/nonaktif akun, toggle *Terverifikasi* pengrajin, pantau produk, serta selesaikan komplain yang dieskalasi.

### E. Modul Chat Kontekstual (Floating Access — 2 Layar)
23. **Chat Room List:** Daftar percakapan aktif antara Pelanggan dan Pengrajin.
24. **Chat Detail Room:** Konteks pesanan menempel di atas, **Quick Replies** pengrajin, balon pesan real-time, serta **Kartu Penawaran Custom** interaktif (*Pengrajin kirim penawaran → Pelanggan klik Setujui & Bayar*).
