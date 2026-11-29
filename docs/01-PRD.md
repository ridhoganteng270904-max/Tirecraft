# Product Requirements Document (PRD)
**Nama Proyek:** Aplikasi Penyedia Jasa & Penjualan Kerajinan Berbahan Ban Bekas (TireCraft)  
**Versi Dokumen:** 1.0  
**Tanggal:** 26 November 2026  
**Target Platform:** Mobile Android (Flutter)  
**Backend & Infrastruktur:** Supabase (PostgreSQL, Auth, Storage, Realtime, Edge Functions) + Google Gemini API  
**Target Milestone:** Rabu, 2 Desember 2026  

---

## 1. Ringkasan Eksekutif & Latar Belakang
Berdasarkan proposal tugas akhir *"Rancang Bangun Aplikasi Penyedia Jasa dan Penjualan Kerajinan Berbahan Ban Bekas Berbasis Mobile Menggunakan Metode Waterfall"*, pengrajin kerajinan limbah ban bekas (seperti pot bunga, meja, kursi, tempat sampah, dan wadah air) masih menghadapi kendala pemasaran yang terbatas pada promosi dari mulut ke mulut dan pesan pribadi media sosial.

Di sisi lain, pelanggan kesulitan melihat katalog produk secara terpusat, mengetahui kisaran harga, serta mengajukan pesanan **custom** sesuai ukuran/kebutuhan spesifik (misalnya meja dari bahan ban dengan diameter dan tinggi tertentu) sambil berdiskusi langsung dengan pengrajin.

Aplikasi ini hadir sebagai platform mobile terpadu yang menggabungkan:
1. **Marketplace Produk Jadi (*Ready Stock*)** kerajinan berbahan ban bekas.
2. **Layanan Jasa & Pesanan Khusus (*Custom Order*)** dengan input dimensi spesifik dan foto referensi.
3. **Konsultasi Cerdas Berbasis AI Publik** untuk membantu pelanggan mengestimasi spesifikasi bahan, rentang biaya, dan waktu pengerjaan sebelum berdiskusi dengan pengrajin.
4. **Komunikasi *Real-time Chat*** antara Pelanggan dan Pengrajin.

---

## 2. Tujuan Produk & Metrik Keberhasilan
| Tujuan | Metrik Keberhasilan (MVP / Sidang) |
| :--- | :--- |
| Digitalisasi katalog kerajinan ban bekas | Pengrajin dapat mengelola produk (CRUD) dan pelanggan dapat mencari serta memesan produk dalam < 3 langkah. |
| Memfasilitasi pesanan jasa *custom* | Pelanggan dapat mengirim permintaan *custom* (nama item, diameter, panjang/tinggi, catatan, foto referensi). |
| Mempermudah konsultasi awal pelanggan | Asisten AI publik (Gemini API) memberikan rekomendasi bahan & estimasi harga dalam < 5 detik. |
| Komunikasi langsung terkait detail *custom* | Pesan *chat* terkirim dan tampil secara *real-time* (< 1 detik) serta tersimpan permanen di database. |
| Validasi fungsionalitas sistem | 100% skenario *Black Box Testing* pada 3 *role* (Pelanggan, Pengrajin, Admin) lulus tanpa *blocker*. |

---

## 3. User Personas & Role Matrix

Aplikasi menggunakan pendekatan **Single Mobile App (Multi-Role)** di mana antarmuka menyesuaikan *role* pengguna setelah login:

| Role | Deskripsi | Hak Akses Utama |
| :--- | :--- | :--- |
| **Pelanggan** | Pembeli produk jadi atau pemesan jasa pembuatan kerajinan *custom*. | Registrasi/Login, lihat & cari katalog, konsultasi AI, buat pesanan *ready stock* & *custom*, *chat* pengrajin, unggah bukti bayar, pantau status pesanan. |
| **Pengrajin (Penyedia Jasa)** | Pembuat kerajinan ban bekas yang mengelola produk dan menerima pesanan jasa. | Kelola profil & info layanan, CRUD katalog produk, terima/tolak & beri harga *custom order*, verifikasi pembayaran, update status pengerjaan, *chat* pelanggan. |
| **Admin** | Pengelola sistem yang mengawasi aktivitas pengguna dan transaksi. | Kelola data pengguna (aktifkan/nonaktifkan akun), pantau seluruh katalog produk, pantau seluruh transaksi & permintaan jasa. |

---

## 4. Functional Requirements (FR)

Prioritas: **P0** (Wajib ada untuk MVP/Rabu), **P1** (Penting, melengkapi UX), **P2** (Pengembangan lanjutan).

### 4.1. Modul Autentikasi & Profil (`AUTH`)
| ID | Requirement | Role | Prioritas | Acceptance Criteria |
| :--- | :--- | :--- | :--- | :--- |
| `FR-AUTH-01` | Registrasi akun baru | Pelanggan, Pengrajin | P0 | Pengguna mendaftar dengan nama, email, password, no. HP, alamat, dan pilihan role (default Pelanggan). Email duplikat ditolak dengan pesan jelas. |
| `FR-AUTH-02` | Login & sesi persisten | Semua Role | P0 | Login mengembalikan JWT Supabase dan mengarahkan ke *dashboard* sesuai role (`pelanggan`, `pengrajin`, `admin`). |
| `FR-AUTH-03` | Kelola profil & info layanan | Pelanggan, Pengrajin | P1 | Pengguna dapat memperbarui nama, no. HP, alamat, dan foto profil. Pengrajin dapat mengatur deskripsi layanan jasa *custom*. |

### 4.2. Modul Katalog & Produk (`CAT`)
| ID | Requirement | Role | Prioritas | Acceptance Criteria |
| :--- | :--- | :--- | :--- | :--- |
| `FR-CAT-01` | Lihat daftar, detail produk & rekomendasi | Pelanggan | P0 | Menampilkan katalog (`Siap Kirim`/`Pre-Order`), variasi harga dinamis, catatan personalisasi, serta rekomendasi *Lainnya dari Bengkel Ini* dan *Produk Serupa*. |
| `FR-CAT-02` | Pencarian, pivot bengkel, sort & filter | Pelanggan | P0 | Pencarian **Produk** atau **Bengkel**, filter kategori, kota, `Bisa Custom`, rentang harga, serta urutkan (*Terbaru, Termurah, Termahal*). |
| `FR-CAT-03` | Halaman Bengkel (*Shopfront*) & Favorit | Pelanggan | P0 | Menampilkan profil bengkel, cerita, kebijakan, produk, layanan (*Mulai dari Rp ...*), tombol *Ikuti Bengkel*, simpan *Favorit (♥)*, serta akses langsung ke *Tanya/Ajukan Custom*. |
| `FR-CAT-04` | CRUD Katalog Produk & Variasi | Pengrajin | P0 | Pengrajin dapat mengelola produk, foto, tipe pemenuhan (`ready_stock`/`made_to_order`), hari proses, opsi custom, dan variasi harga. |

### 4.3. Modul Keranjang, Pemesanan, Progres, & Ulasan (`ORD` & `CST`)
| ID | Requirement | Role | Prioritas | Acceptance Criteria |
| :--- | :--- | :--- | :--- | :--- |
| `FR-ORD-01` | Keranjang *Multi-Shop* & Checkout | Pelanggan | P0 | Pelanggan dapat menambah produk ke keranjang (dikelompokkan per bengkel), ubah jumlah, tulis catatan per bengkel, dan *checkout* per bengkel. |
| `FR-CST-01` | Pengajuan jasa / *custom order* & *Chat Offer* | Pelanggan, Pengrajin | P0 | Pelanggan dapat berkonsultasi via AI/Chat di halaman bengkel atau ajukan form custom. Pengrajin dapat mengirim **Kartu Penawaran Custom** di dalam *chat* yang langsung disetujui pelanggan menjadi pesanan. |
| `FR-ORD-02` | Penetapan harga, foto progres & update status | Pengrajin | P0 | Pengrajin melihat ringkasan KPI, menetapkan harga final, mengunggah **Foto Progres Pengerjaan**, dan memperbarui status hingga `completed`. |
| `FR-ORD-03` | Unggah bukti bayar, stepper & nota pesanan | Pelanggan | P0 | Pelanggan melihat *timeline stepper* pesanan, **Nota/Struk**, foto progres pengerjaan, dan unggah foto bukti transfer pada status `waiting_payment`. |
| `FR-ORD-04` | Ulasan pembeli & balasan pengrajin | Pelanggan, Pengrajin | P1 | Pada pesanan `completed`, pelanggan dapat memberi rating bintang, ulasan, dan foto; pengrajin dapat membalas ulasan tersebut. |
| `FR-ORD-05` | Komplain 2-Langkah (*Help with Order*) | Pelanggan, Pengrajin, Admin | P1 | Pelanggan dapat melaporkan kendala + foto bukti ke pengrajin, lalu mengeskalasi ke Admin jika membutuhkan penyelesaian. |

### 4.4. Modul Konsultasi AI Publik (`AI`)
| ID | Requirement | Role | Prioritas | Acceptance Criteria |
| :--- | :--- | :--- | :--- | :--- |
| `FR-AI-01` | Estimasi & rekomendasi *custom* | Pelanggan | P0 | Pelanggan memasukkan deskripsi kebutuhan (dan opsional foto referensi). Sistem memanggil Edge Function → Gemini API dan menampilkan rekomendasi bahan, estimasi rentang biaya, dan estimasi waktu pengerjaan. |
| `FR-AI-02` | Salin hasil AI ke form *custom* | Pelanggan | P1 | Hasil ringkasan AI dapat langsung ditempelkan ke kolom catatan pengajuan *custom order* atau dikirim ke *chat* pengrajin. |

### 4.5. Modul Real-time Chat (`CHAT`)
| ID | Requirement | Role | Prioritas | Acceptance Criteria |
| :--- | :--- | :--- | :--- | :--- |
| `FR-CHAT-01` | Daftar ruang percakapan | Pelanggan, Pengrajin | P0 | Menampilkan daftar *chat room* aktif beserta pesan terakhir dan konteks pesanan/pengrajin terkait. |
| `FR-CHAT-02` | Kirim & terima pesan *real-time* | Pelanggan, Pengrajin | P0 | Pesan teks (dan opsional lampiran gambar) langsung muncul di layar lawan bicara via Supabase Realtime tanpa perlu *refresh* manual. |

### 4.6. Modul Administrasi (`ADM`)
| ID | Requirement | Role | Prioritas | Acceptance Criteria |
| :--- | :--- | :--- | :--- | :--- |
| `FR-ADM-01` | Kelola data pengguna | Admin | P0 | Admin melihat daftar Pelanggan dan Pengrajin serta dapat mengubah status aktif/nonaktif akun. |
| `FR-ADM-02` | Pemantauan produk & transaksi | Admin | P0 | Admin melihat ringkasan statistik (jumlah user, produk, total pesanan) serta daftar seluruh produk dan transaksi yang berjalan. |

---

## 5. Non-Functional Requirements (NFR)
1. **Performa:** Waktu muat daftar katalog dan halaman detail < 2 detik pada koneksi 4G standar; pengiriman pesan *chat* < 1 detik.
2. **Keamanan:**
   - Seluruh tabel dilindungi **Row Level Security (RLS)** PostgreSQL.
   - `GEMINI_API_KEY` hanya disimpan di *environment secret* **Supabase Edge Functions**, dilarang keras ditanam di kode client Flutter.
3. **Reliabilitas:** Penanganan *error* jaringan yang informatif (snackbar/retry state) dan mekanisme *Keep-Alive* agar project Supabase Free Tier tidak mengalami *auto-pause*.
4. **Kompatibilitas:** Mendukung Android minimal API Level 23 (Android 6.0) ke atas dengan antarmuka responsif (Material 3).

---

## 6. Batasan Masalah (Out of Scope)
Mengacu pada Bab 1.3 proposal skripsi:
1. Aplikasi difokuskan pada sistem operasi **Android**.
2. Pembayaran dibatasi pada **pencatatan informasi dan unggah bukti konfirmasi pembayaran** (tidak mengintegrasikan *payment gateway* otomatis seperti Midtrans/Xendit).
3. Tidak membahas proses teknis produksi fisik kerajinan ban bekas, uji kelayakan material ban secara laboratorium, maupun perhitungan dampak lingkungan kuantitatif.
