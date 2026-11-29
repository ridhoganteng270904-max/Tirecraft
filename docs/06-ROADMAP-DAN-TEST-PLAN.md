# Roadmap Eksekusi & Rencana Pengujian (Black Box Testing)

Dokumen ini mengatur jadwal pengerjaan menuju deadline **Rabu, 2 Desember 2026** serta tabel skenario pengujian fungsional (*Black Box Testing*) sesuai metode pada proposal skripsi.

---

## 1. Timeline Eksekusi (26 November – 2 Desember 2026)

| Hari / Tanggal | Target Modul | Checklist Pekerjaan |
| :--- | :--- | :--- |
| **Kamis, 26 Nov** | **Perancangan & Setup Awal** | - Finalisasi PRD, Use Case, Arsitektur, & Rencana AI.<br>- Buat project Supabase & jalankan skrip SQL tabel + RLS + Storage buckets.<br>- Setup GitHub Actions/cron *Keep-Alive* Supabase. |
| **Jum'at, 27 Nov** | **Fondasi Flutter & Auth** | - Inisialisasi project Flutter + GetX modular.<br>- Implementasi `Login`, `Register`, `Splash` (auto-redirect sesuai role: Pelanggan, Pengrajin, Admin).<br>- Implementasi manajemen profil pengguna. |
| **Sabtu, 28 Nov** | **Katalog & Order Produk** | - Halaman Katalog, Search, Filter Kategori, & Detail Produk.<br>- Panel Pengrajin: CRUD Produk + Upload Foto ke Storage.<br>- Alur Pemesanan Produk *Ready Stock* + Upload Bukti Bayar. |
| **Minggu, 29 Nov** | **Custom Order & AI Gemini** | - Deploy Supabase Edge Function `ai-craft-assistant` (Gemini API).<br>- Halaman Form *Custom Order* (dimensi + foto referensi + tombol Tanya AI).<br>- Panel Pengrajin: Terima *Custom Order*, set harga final, update status. |
| **Senin, 30 Nov** | **Realtime Chat & Admin** | - Implementasi `ChatRoomList` & `ChatDetail` dengan Supabase Realtime.<br>- Panel Admin: Kelola status aktif user, pantau katalog produk, & pantau semua transaksi. |
| **Selasa, 1 Des** | **Testing & Build APK** | - Eksekusi *Black Box Testing* seluruh skenario di bawah.<br>- Perbaikan bug UI/validasi.<br>- Build `app-release.apk` & siapkan akun demo (1 Pelanggan, 1 Pengrajin, 1 Admin). |
| **Rabu, 2 Des** | **Finalisasi & Demo** | - Finalisasi dokumentasi perancangan sistem & pengujian akhir demo aplikasi. |

---

## 2. Rencana Pengujian Fungsional (*Black Box Testing*)

Sesuai Bab 1.3 proposal skripsi, pengujian dilakukan menggunakan metode **Black Box Testing** untuk memverifikasi kesesuaian input dan output pada setiap fitur utama:

| Kode Uji | Fitur yang Diuji | Skenario Pengujian | Hasil yang Diharapkan | Status |
| :--- | :--- | :--- | :--- | :--- |
| `BB-01` | Registrasi & Login | Masukkan email & password valid pada form login. | Sistem mengautentikasi via Supabase Auth dan mengarahkan ke dashboard sesuai role (`pelanggan` / `pengrajin` / `admin`). | `[ ]` |
| `BB-02` | Pencarian Katalog | Ketik kata kunci *"pot"* pada kolom pencarian katalog. | Sistem hanya menampilkan produk kerajinan yang mengandung kata *"pot"*. | `[ ]` |
| `BB-03` | CRUD Produk (Pengrajin) | Tambah produk baru lengkap dengan foto, harga, dan stok. | Foto terunggah ke Storage, data tersimpan di tabel `products`, dan tampil di katalog Pelanggan. | `[ ]` |
| `BB-04` | Order Produk Jadi | Pelanggan memesan produk dengan jumlah valid & alamat lengkap. | Pesanan tersimpan dengan status `waiting_payment` dan muncul di daftar pesanan Pengrajin. | `[ ]` |
| `BB-05` | Konsultasi AI Custom | Pelanggan mengisi spesifikasi meja ban (Ø 70 cm, T 45 cm) lalu menekan *Tanya Estimasi AI*. | Edge Function mengembalikan rekomendasi jenis ban, bahan pendukung, kisaran harga, dan lama pengerjaan. | `[ ]` |
| `BB-06` | Pengajuan Custom Order | Pelanggan mengirim form *custom order* beserta foto referensi. | Data tersimpan di `orders` (`custom`) dan `custom_requests`, serta dapat dilihat Pengrajin. | `[ ]` |
| `BB-07` | Realtime Chat | Pelanggan mengirim pesan teks ke Pengrajin di ruang *chat*. | Pesan langsung tampil di perangkat Pengrajin tanpa *reload* dan tersimpan di database. | `[ ]` |
| `BB-08` | Upload Bukti & Verifikasi | Pelanggan unggah bukti transfer; Pengrajin ubah status ke `in_progress`. | Gambar bukti tersimpan, status pesanan berubah di layar Pelanggan secara langsung. | `[ ]` |
| `BB-09` | Monitoring Admin | Admin membuka tab Pengguna dan Transaksi. | Admin dapat melihat daftar pengguna, menonaktifkan akun, dan memantau seluruh transaksi. | `[ ]` |
