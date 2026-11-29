# Use Case Diagram & User Flow

> Untuk versi dokumen gabungan siap-kumpul bagian **Perancangan Sistem** (Use Case Diagram + Arsitektur Sistem + Rencana Penggunaan Model AI Publik), lihat [PERANCANGAN-SISTEM.md](./PERANCANGAN-SISTEM.md).

Dokumen ini berisi rancangan **Use Case Diagram**, **Spesifikasi Use Case**, dan **Alur Pengguna (User Flow)** sesuai implementasi final aplikasi **TireCraft**.

---

## 1. Use Case Diagram

```mermaid
flowchart LR
    Pelanggan(["Pelanggan"])
    Pengrajin(["Pengrajin"])
    Admin(["Admin"])
    Gemini(["Google Gemini API\n(Model AI Publik)"])

    subgraph Sistem ["Aplikasi Penyedia Jasa & Penjualan Kerajinan Ban Bekas (TireCraft)"]
        UC01["UC-01: Registrasi Akun & Login Multi-Role"]
        UC02["UC-02: Kelola Profil & Alamat"]
        UC03["UC-03: Jelajah Katalog, Filter & Shopfront Bengkel"]
        UC04["UC-04: Favorit, Ikuti Bengkel & Keranjang Multi-Shop"]
        UC05["UC-05: Konsultasi Desain & Estimasi via Asisten AI"]
        UC06["UC-06: Checkout Produk Jadi & Ajukan Custom Order"]
        UC07["UC-07: Unggah Bukti Bayar, Lacak Pengiriman & Nota Struk"]
        UC08["UC-08: Beri Ulasan Produk & Ajukan Komplain 2-Langkah"]
        UC09["UC-09: Chat Realtime & Kartu Penawaran Custom Offer"]

        UC10["UC-10: Kelola Layanan Custom & Katalog Produk + Variasi"]
        UC11["UC-11: Tetapkan Harga Custom, Verifikasi Bayar & Input Resi"]
        UC12["UC-12: Unggah Foto Progres & Balas Ulasan/Komplain"]

        UC13["UC-13: Verifikasi Bengkel & Kelola Status Aktif Pengguna"]
        UC14["UC-14: Pantau Katalog, Pembayaran & Resolusi Komplain"]
    end

    %% Pelanggan
    Pelanggan --> UC01
    Pelanggan --> UC02
    Pelanggan --> UC03
    Pelanggan --> UC04
    Pelanggan --> UC05
    Pelanggan --> UC06
    Pelanggan --> UC07
    Pelanggan --> UC08
    Pelanggan --> UC09

    %% Pengrajin
    Pengrajin --> UC01
    Pengrajin --> UC02
    Pengrajin --> UC09
    Pengrajin --> UC10
    Pengrajin --> UC11
    Pengrajin --> UC12

    %% Admin
    Admin --> UC01
    Admin --> UC13
    Admin --> UC14

    %% AI Eksternal
    UC05 -.->|"Include: Proxy Edge Function"| Gemini
```

---

## 2. Spesifikasi Use Case Utama

### `UC-06`: Checkout Produk Jadi (Langsung & Keranjang Multi-Shop)
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pelanggan |
| **Pre-condition** | Pelanggan sudah login dan memilih produk berstatus tersedia dengan stok > 0. |
| **Main Flow** | 1. Pelanggan memilih variasi produk (jika ada), jumlah beli, dan catatan personalisasi.<br>2. Pelanggan dapat memasukkan ke **Keranjang Multi-Shop** (dikelompokkan per bengkel) atau langsung menekan *Beli Sekarang*.<br>3. Pada halaman `CheckoutView`, pelanggan mengisi alamat pengiriman dan metode bayar (`bank_transfer`, `e_wallet`, `cash_on_delivery`).<br>4. Sistem menyimpan order (`order_type = product`, status `waiting_payment`, kode struk otomatis `TC-YYMMDD-XXXX`) serta membuat baris awal di `payment_records`. |
| **Alternative Flow** | Jika jumlah melebihi stok atau alamat kosong, sistem memvalidasi formulir dan menampilkan peringatan melalui `AppSnackbar`. |
| **Post-condition** | Pesanan muncul di halaman pesanan Pelanggan (siap unggah bukti bayar) dan Pengrajin. |

### `UC-05` & `UC-06`: Konsultasi AI & Pengajuan Custom Order
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pelanggan, Google Gemini API |
| **Pre-condition** | Pelanggan berada pada tab *Ajukan Jasa Custom* (`CustomOrderView`) atau memilih ajukan custom dari *Shopfront* bengkel. |
| **Main Flow** | 1. Pelanggan memilih bengkel tujuan (tersedia pencarian nama bengkel, filter kota, dan urutkan *Rating Tertinggi* / *Jasa Termurah*).<br>2. Pelanggan mengisi nama barang, dimensi opsional (`Diameter`, `Panjang`, `Tinggi` dalam `cm`), catatan desain, alamat pengiriman, serta dapat melampirkan foto referensi.<br>3. *(Opsional)* Pelanggan menekan **Tanya Estimasi AI** untuk memanggil Edge Function `ai-craft-assistant` (`gemini-3-flash-preview` -> fallback `gemini-3.1-flash-lite`) guna memperoleh rekomendasi jenis ban, daftar bahan pendukung, rentang harga, estimasi hari, dan ringkasan brief.<br>4. Pelanggan menekan **Kirim Pengajuan Custom**; foto referensi diunggah ke bucket `custom-references` dan order disimpan dengan status `pending` beserta record `custom_requests`. |
| **Alternative Flow** | Jika layanan AI sibuk/error atau pertanyaan berada di luar domain kerajinan ban bekas, pelanggan tetap dapat mengirim pengajuan *custom order* secara manual. |
| **Post-condition** | Pengajuan *custom* masuk ke daftar Pengrajin dan siap dinegosiasikan melalui *Chat Realtime*. |

### `UC-09`: Chat Realtime & Kartu Penawaran (`Custom Offer`)
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pelanggan, Pengrajin |
| **Pre-condition** | Kedua pihak memiliki akun aktif dan membuka ruang chat (`chat_rooms`) dari produk, shopfront bengkel, atau detail pesanan. |
| **Main Flow** | 1. Pengguna mengirim pesan teks atau foto lampiran (`chat-attachments`).<br>2. Sistem menyimpan pesan ke tabel `messages`; Supabase Realtime mengirim pembaruan instan ke lawan bicara.<br>3. Pengrajin dapat mengirim **Kartu Penawaran Custom** (`message_type = custom_offer`) berisi nama barang, harga kesepakatan, estimasi hari, dan deskripsi.<br>4. Pelanggan dapat menyetujui penawaran langsung dari gelembung chat sehingga otomatis terbentuk pesanan `waiting_payment`. |
| **Post-condition** | Riwayat percakapan dan penawaran tercatat permanen di basis data. |

### `UC-11` & `UC-07`: Pengelolaan Pesanan, Progres & Pelacakan Pengiriman 5 Tahap
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pengrajin, Pelanggan |
| **Pre-condition** | Pesanan telah tercatat di sistem. |
| **Main Flow** | 1. *(Custom)* Pengrajin menetapkan harga kesepakatan (`negotiating` -> `waiting_payment`).<br>2. Pelanggan mengunggah foto bukti bayar ke bucket `payment-proofs`.<br>3. Pengrajin memverifikasi pembayaran (`confirmed`) dan status bergeser ke `in_progress`.<br>4. Pengrajin dapat mengunggah foto progres pengerjaan (`progress_photos`).<br>5. Setelah selesai diproduksi, Pengrajin menginput nama kurir (`courier_name`), nomor resi (`tracking_number`), dan catatan kirim (`shipping_notes`) untuk mengubah status ke `shipped`.<br>6. Pelanggan menekan **Konfirmasi Barang Diterima** sehingga status menjadi `completed` (`delivered_at` terisi) dan dapat mengulas produk maupun membuka Nota/Struk. |
| **Post-condition** | Status pesanan tersinkron pada Pelanggan, Pengrajin, dan Admin, serta statistik `sales_count` produk bertambah otomatis. |

---

## 3. End-to-End User Flow: Custom Order + AI + Chat + Pengiriman

```mermaid
sequenceDiagram
    actor P as Pelanggan (Flutter)
    participant S as Supabase (DB, Auth & Storage)
    participant E as Edge Function (ai-craft-assistant)
    actor G as Pengrajin (Flutter)

    P->>P: Pilih bengkel & isi form custom (Meja Ban, Diameter 70 cm, Tinggi 45 cm)
    P->>E: Klik "Tanya Estimasi AI" (teks + opsional foto referensi)
    E->>S: Baca referensi tarif layanan aktif
    E->>E: Panggil Google Gemini API (gemini-3-flash-preview / fallback)
    E-->>P: Kembalikan rekomendasi ban, bahan, estimasi harga & hari
    P->>S: Submit Custom Order (status: pending)
    S-->>G: Tampilkan pesanan custom baru
    P->>S: Buka Chat Room & kirim pesan negosiasi
    S-->>G: Realtime notifikasi pesan baru
    G->>S: Tetapkan harga final / kirim Custom Offer (status: waiting_payment)
    P->>S: Upload foto bukti bayar
    G->>S: Verifikasi bayar -> in_progress & upload foto progres
    G->>S: Input kurir & resi -> shipped
    P->>S: Konfirmasi barang diterima -> completed
```
