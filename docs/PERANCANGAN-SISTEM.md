# Dokumen Perancangan Sistem — TireCraft
**Aplikasi Penyedia Jasa dan Penjualan Kerajinan Berbahan Ban Bekas Berbasis Mobile**

- **Nama Aplikasi:** TireCraft (`Kerajinan & Jasa Ban Bekas`)
- **Platform Target:** Mobile Android (`Flutter` + `GetX`)
- **Backend Platform:** `Supabase` (PostgreSQL, Auth, Storage, Realtime, Edge Functions)
- **Model AI Publik:** `Google Gemini API` (`gemini-3-flash-preview` dengan fallback otomatis ke `gemini-3.1-flash-lite`)
- **Pembaruan Terakhir:** 29 November 2026

Dokumen ini disusun secara komprehensif untuk memenuhi komponen **Perancangan Sistem** sesuai kebutuhan tugas akhir / demo dosen, mencakup tiga bagian utama:
1. **Use Case Diagram & Spesifikasi Use Case Lengkap**
2. **Arsitektur Sistem (High-Level, Modular Client, Backend Cloud, Database & Keamanan)**
3. **Rencana Penggunaan Model AI Publik (Model yang Sudah Ada)**

---

## Bagian 1 — Use Case Diagram & Spesifikasi Fungsional

### 1.1. Identifikasi Aktor Sistem

Aplikasi TireCraft mengadopsi pendekatan **Single Mobile App (Multi-Role)** di mana satu aplikasi Android menyesuaikan hak akses dan tampilan *dashboard* sesuai *role* akun setelah autentikasi:

| Aktor | Role Database | Deskripsi Peran |
| :--- | :--- | :--- |
| **Pelanggan** | `customer` | Pengguna umum yang menjelajahi katalog produk jadi (`Siap Kirim` / `Pre-Order`), mencari bengkel, berkonsultasi dengan AI maupun pengrajin, memesan produk/jasa *custom*, membayar, melacak pengiriman, serta memberi ulasan atau komplain. |
| **Pengrajin** | `artisan` | Pemilik bengkel kerajinan ban bekas yang mengelola layanan custom, katalog produk & variasinya, menyepakati harga *custom*, memverifikasi pembayaran, mengunggah foto progres pengerjaan, menginput resi pengiriman, dan membalas ulasan/komplain. |
| **Admin** | `admin` | Pengelola platform yang memantau statistik ringkas, mengelola status aktif/verifikasi pengguna (termasuk verifikasi bengkel), memantau katalog produk, memonitor seluruh transaksi & pembayaran, serta menyelesaikan eskalasi komplain. |
| **Asisten AI (Sistem Eksternal)** | *Edge Function + Gemini API* | Layanan eksternal yang dipanggil melalui `ai-craft-assistant` untuk menghasilkan rekomendasi jenis ban, daftar bahan pendukung, estimasi rentang biaya, estimasi waktu pengerjaan, serta ringkasan *brief* untuk pengrajin. |

---

### 1.2. Use Case Diagram Lengkap

```mermaid
flowchart LR
    Pelanggan(["Pelanggan"])
    Pengrajin(["Pengrajin"])
    Admin(["Admin"])
    Gemini(["Google Gemini API\n(Model AI Publik)"])

    subgraph Sistem ["Sistem Aplikasi TireCraft (Mobile Android + Supabase)"]
        direction TB

        subgraph AuthGroup ["Modul Autentikasi & Akun"]
            UC01["UC-01: Registrasi Akun & Login Multi-Role"]
            UC02["UC-02: Kelola Profil Pengguna & Alamat"]
        end

        subgraph CustomerGroup ["Modul Marketplace, Jasa Custom & AI"]
            UC03["UC-03: Jelajah Katalog, Filter Kategori/Kota & Shopfront Bengkel"]
            UC04["UC-04: Kelola Favorit, Ikuti Bengkel & Keranjang Multi-Shop"]
            UC05["UC-05: Konsultasi Desain & Estimasi Biaya via Asisten AI"]
            UC06["UC-06: Checkout Produk Jadi & Ajukan Jasa Custom Order"]
            UC07["UC-07: Unggah Bukti Bayar, Lacak Pengiriman & Nota Struk"]
            UC08["UC-08: Beri Ulasan Produk & Ajukan Komplain Pesanan"]
        end

        subgraph RealtimeGroup ["Modul Komunikasi & Negosiasi"]
            UC09["UC-09: Chat Realtime & Kartu Penawaran Custom Offer"]
        end

        subgraph ArtisanGroup ["Modul Operasional Bengkel Pengrajin"]
            UC10["UC-10: Kelola Layanan Custom & Katalog Produk + Variasi"]
            UC11["UC-11: Tetapkan Harga Custom, Verifikasi Bayar & Input Resi"]
            UC12["UC-12: Unggah Foto Progres Pengerjaan & Balas Ulasan/Komplain"]
        end

        subgraph AdminGroup ["Modul Pengawasan & Tata Kelola Admin"]
            UC13["UC-13: Verifikasi Bengkel & Kelola Status Aktif Pengguna"]
            UC14["UC-14: Pantau Katalog, Transaksi, Pembayaran & Resolusi Eskalasi Komplain"]
        end
    end

    %% Relasi Pelanggan
    Pelanggan --> UC01
    Pelanggan --> UC02
    Pelanggan --> UC03
    Pelanggan --> UC04
    Pelanggan --> UC05
    Pelanggan --> UC06
    Pelanggan --> UC07
    Pelanggan --> UC08
    Pelanggan --> UC09

    %% Relasi Pengrajin
    Pengrajin --> UC01
    Pengrajin --> UC02
    Pengrajin --> UC09
    Pengrajin --> UC10
    Pengrajin --> UC11
    Pengrajin --> UC12

    %% Relasi Admin
    Admin --> UC01
    Admin --> UC13
    Admin --> UC14

    %% Relasi Sistem ke Layanan AI Eksternal
    UC05 -.->|"Include: Proxy Edge Function"| Gemini
```

---

### 1.3. Tabel Ringkasan Use Case & Hak Akses

| Kode | Nama Use Case | Aktor Terlibat | Modul Flutter Terkait | Tabel / Layanan Utama |
| :--- | :--- | :--- | :--- | :--- |
| `UC-01` | Registrasi Akun & Login Multi-Role | Pelanggan, Pengrajin, Admin | `splash`, `auth` | `auth.users`, `profiles` |
| `UC-02` | Kelola Profil Pengguna & Alamat | Pelanggan, Pengrajin | `profile` | `profiles` |
| `UC-03` | Jelajah Katalog, Filter & Shopfront Bengkel | Pelanggan | `customer/catalog`, `customer/shopfront` | `products`, `services`, `profiles`, `reviews` |
| `UC-04` | Kelola Favorit, Ikuti Bengkel & Keranjang Multi-Shop | Pelanggan | `customer/favorites`, `customer/cart` | `favorites`, `shop_follows`, `cart_items` |
| `UC-05` | Konsultasi Desain & Estimasi via Asisten AI | Pelanggan, Gemini API | `customer/custom_order` | Edge Function `ai-craft-assistant` |
| `UC-06` | Checkout Produk Jadi & Ajukan Jasa Custom Order | Pelanggan | `customer/catalog` (`CheckoutView`), `customer/custom_order` | `orders`, `custom_requests`, `payment_records`, `custom-references` bucket |
| `UC-07` | Unggah Bukti Bayar, Lacak Pengiriman & Nota Struk | Pelanggan | `customer/orders` | `orders`, `payment_records`, `payment-proofs` bucket |
| `UC-08` | Beri Ulasan Produk & Ajukan Komplain | Pelanggan | `customer/orders` (`OrderDetailView`) | `reviews`, `complaints`, `evidence-images` bucket |
| `UC-09` | Chat Realtime & Kartu Penawaran Custom Offer | Pelanggan, Pengrajin | `chat` | `chat_rooms`, `messages`, `chat-attachments` bucket |
| `UC-10` | Kelola Layanan Custom & Katalog Produk + Variasi | Pengrajin | `artisan/services`, `artisan/products` | `services`, `products`, `product-images` bucket |
| `UC-11` | Tetapkan Harga Custom, Verifikasi Bayar & Input Resi | Pengrajin | `artisan/orders` | `orders`, `payment_records` |
| `UC-12` | Unggah Foto Progres & Balas Ulasan/Komplain | Pengrajin | `artisan/orders`, `artisan/feedback` | `orders` (`progress_photos`), `reviews`, `complaints` |
| `UC-13` | Verifikasi Bengkel & Kelola Status Aktif Pengguna | Admin | `admin` | `profiles` |
| `UC-14` | Pantau Transaksi & Resolusi Eskalasi Komplain | Admin | `admin` | `products`, `orders`, `payment_records`, `complaints` |

---

### 1.4. Spesifikasi Detail Use Case Utama (Skenario & Kondisi)

#### A. `UC-01`: Registrasi Akun & Login Multi-Role
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pelanggan, Pengrajin, Admin |
| **Pre-condition** | Aplikasi terpasang di perangkat Android dengan koneksi internet aktif. |
| **Main Flow (Registrasi)** | 1. Pengguna membuka halaman Daftar (`RegisterView`) dan memilih peran (`Pelanggan` atau `Pengrajin`).<br>2. Pengguna mengisi nama lengkap, email, password, nomor HP, alamat, dan khusus pengrajin mengisi nama kota/deskripsi bengkel.<br>3. Sistem mengirim permintaan daftar ke Supabase Auth.<br>4. Trigger database `handle_new_user()` otomatis membuat baris pada `public.profiles` (role `admin` ditolak pada pendaftaran publik dan otomatis diturunkan ke `customer`). |
| **Main Flow (Login)** | 1. Pengguna memasukkan email dan password pada `LoginView`.<br>2. `AuthRepository` memvalidasi kredensial ke Supabase Auth dan mengambil profil dari `public.profiles`.<br>3. Jika `is_active = true`, sistem mengarahkan otomatis ke `CustomerShellView`, `ArtisanShellView`, atau `AdminDashboardView`. |
| **Alternative Flow** | Email sudah terdaftar, password kurang dari 6 karakter, atau akun berstatus `is_active = false` akan menampilkan pesan error ramah bahasa Indonesia melalui `ErrorMapper` dan `AppSnackbar`. |
| **Post-condition** | Sesi JWT Supabase tersimpan secara aman di perangkat dan dashboard sesuai role aktif. |

#### B. `UC-03`: Jelajah Katalog, Filter, & Shopfront Bengkel
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pelanggan |
| **Pre-condition** | Pelanggan berada pada tab Katalog (`CatalogView`). |
| **Main Flow** | 1. Sistem memuat produk tersedia serta daftar bengkel pengrajin terverifikasi/aktif (`Explore-first Workshop Discovery`).<br>2. Pelanggan dapat beralih mode pencarian antara **Produk** dan **Bengkel**, memfilter kota bengkel, mengurutkan bengkel (*Rating Tertinggi* / *Jasa Termurah*), atau memfilter kategori produk (`Meja & Kursi`, `Pot Bunga`, `Tempat Sampah`, `Dekorasi Dinding`, `Taman & Hewan`, `Lainnya`).<br>3. Pelanggan memilih produk untuk membuka `ProductDetailView` (melihat galeri foto, tipe pemenuhan `Siap Kirim`/`Pre-Order`, variasi harga dinamis, produk sejenis, serta tombol *Chat Bengkel*, *Tambah ke Keranjang*, atau *Beli Sekarang*).<br>4. Pelanggan dapat membuka profil bengkel (`ShopfrontView`) untuk melihat layanan, katalog toko, ulasan, dan menekan *Ikuti Bengkel* atau *Ajukan Custom ke Bengkel Ini*. |
| **Post-condition** | Pelanggan menemukan produk siap beli atau memilih bengkel mitra yang tepat untuk pesanan custom. |

#### C. `UC-05` & `UC-06`: Konsultasi AI & Pengajuan Jasa Custom Order
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pelanggan, Google Gemini API (via Edge Function) |
| **Pre-condition** | Pelanggan membuka tab *Ajukan Jasa Custom* (`CustomOrderView`). |
| **Main Flow** | 1. Pelanggan memilih bengkel tujuan (tersedia pencarian nama bengkel, filter kota, dan pengurutan *Rating Tertinggi* / *Jasa Termurah*).<br>2. Pelanggan mengisi nama barang yang diinginkan, dimensi opsional (`Diameter cm`, `Panjang cm`, `Tinggi cm`), catatan desain, alamat pengiriman, serta dapat melampirkan foto referensi.<br>3. Pelanggan menekan tombol **Tanya Estimasi AI**. Aplikasi memanggil `AiRepository.estimateCustomCraft(...)` menuju Supabase Edge Function `ai-craft-assistant`.<br>4. Edge Function memvalidasi topik kerajinan ban bekas (*guardrail*), mengambil referensi tarif dasar layanan aktif dari PostgreSQL, lalu meneruskan prompt multimodal ke **Google Gemini API**.<br>5. Hasil AI (`recommended_tire_type`, `supporting_materials`, `estimated_price_range`, `estimated_days`, `artisan_brief`) ditampilkan pada kartu estimasi dan dapat disalin otomatis ke catatan.<br>6. Pelanggan menekan **Kirim Pengajuan Custom**. Foto referensi diunggah ke bucket `custom-references`, lalu sistem menyimpan order bertipe `custom` berstatus `pending` beserta detail ke tabel `custom_requests`. |
| **Alternative Flow** | Jika input berada di luar topik kerajinan ban bekas, Edge Function menolak dengan sopan dan tetap menjaga format respons. Jika koneksi AI sedang terganggu/kuota habis, pelanggan tetap dapat mengirim form *custom order* secara manual ke pengrajin. |
| **Post-condition** | Pesanan *custom* tercatat dengan kode struk `TC-YYMMDD-XXXX` dan langsung terlihat di daftar pesanan Pengrajin. |

#### D. `UC-09`: Chat Realtime & Kartu Penawaran Custom Offer
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pelanggan, Pengrajin |
| **Pre-condition** | Ruang percakapan (`chat_rooms`) terbuka dari halaman produk, shopfront bengkel, atau detail pesanan. |
| **Main Flow** | 1. Pengguna mengirim pesan teks atau foto lampiran (diunggah ke bucket `chat-attachments`).<br>2. `ChatRepository` menyisipkan baris ke tabel `messages`, dan **Supabase Realtime** mengirimkan pembaruan instan melalui WebSocket ke layar lawan bicara.<br>3. Khusus Pengrajin, tersedia fitur kirim **Kartu Penawaran Custom (`custom_offer`)** di dalam ruang chat (berisi judul item, harga kesepakatan, estimasi hari pengerjaan, dan catatan spesifikasi).<br>4. Pelanggan dapat menekan tombol **Setujui Penawaran** langsung di gelembung chat sehingga sistem otomatis membuat pesanan `custom` berstatus `waiting_payment`. |
| **Post-condition** | Riwayat negosiasi dan bukti kesepakatan tersimpan permanen di basis data. |

#### E. `UC-11`, `UC-07`, & `UC-12`: Siklus Pembayaran, Progres Pengerjaan, Pengiriman 5 Tahap & Penyelesaian
| Komponen | Deskripsi |
| :--- | :--- |
| **Aktor** | Pengrajin, Pelanggan |
| **Pre-condition** | Pesanan sudah dibuat (`product` langsung `waiting_payment`, atau `custom` dimulai dari `pending`). |
| **Main Flow** | 1. *(Untuk Custom)* Pengrajin meninjau permintaan, lalu menetapkan harga kesepakatan (`negotiating` -> `waiting_payment`) dan sistem mencatat rekaman pembayaran (`payment_records`: `pending_confirmation`).<br>2. Pelanggan membuka detail pesanan, memilih metode bayar (`bank_transfer` / `e_wallet` / `cash_on_delivery`), dan mengunggah foto bukti transfer ke bucket `payment-proofs`.<br>3. Pengrajin memverifikasi bukti pembayaran (`confirmed` / `rejected`). Jika terkonfirmasi, status pesanan maju menjadi `in_progress` (**Sedang Dikerjakan**).<br>4. Selama pengerjaan, Pengrajin dapat mengunggah **Foto Progres Pengerjaan** (`progress_photos`) dan mengirim pembaruan visual ke pelanggan.<br>5. Setelah barang selesai dibuat, Pengrajin menginput nama kurir (`courier_name`), nomor resi (`tracking_number`), dan catatan pengiriman (`shipping_notes`) lalu mengubah status ke `shipped` (**Dikirim**).<br>6. Pelanggan menerima barang dan menekan tombol **Konfirmasi Barang Diterima** (atau pengrajin menyelesaikan pesanan) sehingga status berubah menjadi `completed` (**Selesai**) dengan timestamp `delivered_at`. |
| **Post-condition** | Pelanggan dapat membuka **Nota / Struk Digital** serta memberikan **Ulasan Bintang + Foto** atau mengajukan **Komplain 2-Langkah** (`reported_to_artisan` -> `escalated_to_admin` -> `resolved`). |

---

### 1.5. Diagram Alur End-to-End (Sequence Diagram Custom Order + AI + Pengiriman)

```mermaid
sequenceDiagram
    actor P as Pelanggan (Flutter)
    participant S as Supabase (Auth/DB/Storage/Realtime)
    participant E as Edge Function (ai-craft-assistant)
    participant G as Google Gemini API
    actor K as Pengrajin (Flutter)

    P->>S: Pilih Bengkel & Isi Dimensi Custom
    P->>E: Klik "Tanya Estimasi AI" (teks + opsional foto base64)
    E->>S: Ambil referensi tarif aktif bengkel (services)
    E->>G: Request Multimodal + System Guardrail + JSON Schema
    G-->>E: JSON Estimasi (jenis ban, bahan, harga, hari, brief)
    E-->>P: Tampilkan kartu estimasi AI di CustomOrderView
    P->>S: Upload foto referensi & submit Custom Order (status: pending)
    S-->>K: Pesanan custom masuk ke daftar Pengrajin
    P->>S: Buka Chat Room & kirim pesan / negosiasi
    S-->>K: Pesan tampil Realtime (WebSocket)
    K->>S: Tetapkan harga final / kirim Custom Offer (status: waiting_payment)
    P->>S: Unggah bukti bayar (bucket payment-proofs)
    K->>S: Verifikasi pembayaran -> status: in_progress
    K->>S: Upload Foto Progres Pengerjaan
    K->>S: Input Kurir & No. Resi -> status: shipped
    P->>S: Konfirmasi Barang Diterima -> status: completed
    P->>S: Kirim Ulasan & Rating (sinkron otomatis ke rating produk)
```

---

## Bagian 2 — Arsitektur Sistem

### 2.1. Arsitektur Tingkat Tinggi (High-Level System Architecture)

TireCraft dibangun menggunakan arsitektur **Client-Cloud BaaS (Backend-as-a-Service) + Serverless AI Proxy**, di mana aplikasi mobile Flutter berkomunikasi langsung ke layanan terkelola Supabase tanpa perlu mengelola server VPS tradisional secara terpisah.

```mermaid
flowchart TB
    subgraph Client ["Aplikasi Mobile Android (Flutter 3.x + GetX)"]
        direction TB
        UI["Presentation Layer\n(Views + SSOT Theme + SSOT Widgets)"]
        Ctrl["State & Logic Layer\n(GetX Controllers + Bindings + ErrorMapper)"]
        Data["Data Access Layer\n(12 Repositories + 12 Plain Models)"]
        SDK["Supabase Flutter SDK v2.8\n(HTTPS REST, Auth, Storage, WSS)"]
        UI <--> Ctrl <--> Data <--> SDK
    end

    subgraph Supabase ["Platform Cloud Supabase (Project: ihfvvhcnypnsmumpkdfq)"]
        direction TB
        Auth["Supabase Auth\n(JWT + ECC P-256 + Publishable Key)"]
        REST["PostgREST API\n(Auto REST CRUD Endpoint)"]
        PG[("PostgreSQL Database\n(13 Tabel Relasional + Triggers + RLS)")]
        RT["Supabase Realtime\n(WebSocket Postgres Changes)"]
        Storage["Supabase Storage\n(5 Buckets Publik Gambar & Bukti)"]
        Edge["Supabase Edge Functions\n(Deno Runtime - ai-craft-assistant)"]

        REST <--> PG
        PG --> RT
        Edge -->|"Baca Tarif Layanan"| REST
    end

    subgraph External ["Layanan AI Publik & Otomasi Eksternal"]
        Gemini["Google Gemini API\n(gemini-3-flash-preview / gemini-3.1-flash-lite)"]
        GHA["GitHub Actions Keep-Alive\n(Cron Ping Tiap 3 Hari)"]
    end

    SDK <-->|"HTTPS + JWT"| Auth
    SDK <-->|"HTTPS + JSON + RLS"| REST
    SDK <-->|"WebSocket (WSS)"| RT
    SDK <-->|"HTTPS Multipart"| Storage
    SDK -->|"HTTPS Invoke Edge Function"| Edge
    Edge -->|"HTTPS + Secret GEMINI_API_KEY"| Gemini
    GHA -->|"GET /rest/v1/products"| REST
```

---

### 2.2. Arsitektur Aplikasi Mobile (Flutter Modular GetX + SSOT)

Aplikasi mobile dikembangkan di direktori `tirecraft_app/` dengan pemisahan layer yang ketat sesuai standar rekayasa perangkat lunak proyek:

1. **Presentation Layer (`lib/app/modules/*/*_view.dart` & `lib/app/core/widgets/`):**
   - Hanya bertugas merender antarmuka reaktif menggunakan `Obx(...)` terhadap state controller.
   - Menggunakan komponen bersama (**Single Source of Truth / SSOT**): `AppColors`, `AppTextStyles`, `AppSpacing`, `AppRadius`, `AppTheme`, `AppButton`, `AppTextField`, `ProductCard`, `AppImage`, `AppLogo`, `EmptyStateWidget`, `FloatingChatFab`, `OrderStatusBadge`, dan `OrderStatusStepper`.
   - Mengutamakan keterbacaan pada layar kompak baseline `360dp` (anti-overflow dengan `SafeArea`, `SingleChildScrollView`, `Expanded`/`Flexible`, serta target sentuh minimal `48x48 dp`).
2. **State & Business Logic Layer (`lib/app/modules/*/*_controller.dart` & `*_binding.dart`):**
   - Mengelola state reaktif (`.obs`), validasi input, state `isLoading` / `isSubmitting`, dan pemetaan error ke bahasa Indonesia melalui `ErrorMapper` & `AppSnackbar`.
   - Menggunakan `Get.lazyPut` di dalam `Binding` serta routing terpusat pada [app_routes.dart](../tirecraft_app/lib/app/routes/app_routes.dart) dan [app_pages.dart](../tirecraft_app/lib/app/routes/app_pages.dart).
3. **Data Layer (`lib/app/data/models/` & `lib/app/data/repositories/`):**
   - Seluruh interaksi ke `Supabase.instance.client` (via `SupabaseConfig.client`) diisolasi 100% di dalam 12 class `Repository` (`AuthRepository`, `ProductRepository`, `ServiceRepository`, `OrderRepository`, `PaymentRepository`, `ChatRepository`, `AiRepository`, `CartRepository`, `FavoriteRepository`, `ReviewRepository`, `ComplaintRepository`, `AdminRepository`).
   - Data serialisasi ditangani oleh 12 model Dart murni (`fromJson` / `toJson`).

#### Struktur Direktori Aktual `tirecraft_app/lib/`:
```text
tirecraft_app/lib/
├── main.dart
└── app/
    ├── core/
    │   ├── config/supabase_config.dart          # Baca SUPABASE_URL & SUPABASE_ANON_KEY via --dart-define
    │   ├── theme/                               # SSOT: app_colors, app_spacing, app_text_styles, app_theme
    │   ├── utils/                               # app_formatters, app_snackbar, error_mapper
    │   └── widgets/                             # SSOT: AppLogo, AppImage, AppButton, OrderStatusBadge, OrderStatusStepper, dll.
    ├── data/
    │   ├── models/                              # UserProfile, Product, Service, Order, CustomRequest, CartItem, Chat, PaymentRecord, Review, Complaint, AiEstimate, ArtisanSummary
    │   └── repositories/                        # Abstraksi query PostgreSQL, Storage, Auth, Realtime, Edge Function
    ├── routes/                                  # Routes & GetPage bindings
    └── modules/
        ├── splash/                              # Cek sesi aktif & redirect sesuai role
        ├── auth/                                # Login & Registrasi multi-role
        ├── profile/                             # Kelola profil, toko pengrajin & Bantuan/Ketentuan
        ├── chat/                                # Daftar ruang chat, chat realtime & kartu Custom Offer
        ├── customer/
        │   ├── shell/                           # BottomNavigation (Katalog, Custom, Pesanan, Profil) + Cart badge + Chat FAB
        │   ├── catalog/                         # Katalog, cari Produk/Bengkel, filter kota/kategori, Detail Produk, Checkout
        │   ├── shopfront/                       # Etalase bengkel pengrajin + Ikuti Bengkel
        │   ├── favorites/                       # Daftar produk favorit
        │   ├── cart/                            # Keranjang multi-shop dikelompokkan per bengkel
        │   ├── custom_order/                    # Form pengajuan custom + Konsultasi Asisten AI Gemini
        │   └── orders/                          # Daftar pesanan, Detail Pesanan, Stepper 5 tahap, Upload Bukti Bayar, Nota, Ulasan, Komplain
        ├── artisan/
        │   ├── shell/                           # BottomNavigation (Pesanan, Produk, Layanan, Profil) + Chat FAB
        │   ├── orders/                          # KPI pesanan & pendapatan, tetapkan harga, verifikasi bayar, foto progres, input resi
        │   ├── products/                        # CRUD produk kerajinan + multi-foto + variasi harga
        │   ├── services/                        # CRUD layanan jasa custom & tarif dasar
        │   └── feedback/                        # Daftar ulasan pembeli + balas ulasan & tanggapi komplain
        └── admin/                               # Panel Admin (Ringkasan KPI & Pembayaran, Pengguna, Produk, Komplain)
```

---

### 2.3. Arsitektur Backend Cloud, Skema Data, & Storage (Supabase)

Backend TireCraft dikelola melalui 7 skrip migrasi berurutan pada direktori `supabase/migrations/`:

1. **PostgreSQL (13 Tabel Utama):**
   - **Inti & Marketplace:** `profiles`, `services`, `products`, `orders`, `custom_requests`
   - **Komunikasi Realtime:** `chat_rooms`, `messages` (mendukung tipe `text`, `custom_offer`, `progress_photo`)
   - **Fitur E-Commerce & Penyelesaian Sengketa:** `favorites`, `shop_follows`, `cart_items`, `reviews`, `complaints`, `payment_records`
2. **Otomasi Trigger PostgreSQL:**
   - `handle_new_user()`: membuat baris profil otomatis saat pendaftaran dan menjaga integritas role (`admin` tidak dapat didaftarkan dari luar).
   - `assign_receipt_code()`: menghasilkan nomor resi struk unik `TC-YYMMDD-XXXX` secara otomatis setiap pesanan dibuat.
   - `sync_product_review_stats()` & `sync_product_sales_stats()`: menjaga kolom `rating_avg`, `review_count`, dan `sales_count` pada tabel `products` selalu sinkron otomatis saat ada ulasan atau pesanan selesai.
   - `set_updated_at()`: memperbarui stempel waktu perubahan pada tabel terkait.
3. **Alur Status Pesanan (7 Status pada `orders.status` & 5 Tahap Stepper Pelanggan):**
   - Status database: `pending` -> `negotiating` -> `waiting_payment` -> `in_progress` -> `shipped` -> `completed` (atau `cancelled`).
   - Stepper visual pelanggan (`OrderStatusStepper`) memetakan 5 tahap perjalanan pesanan: **Dibuat -> Bayar -> Diproses -> Dikirim -> Selesai**.
4. **Supabase Storage (5 Buckets Publik):**
   - `product-images` (foto katalog produk)
   - `custom-references` (foto referensi desain *custom order*)
   - `payment-proofs` (foto bukti transfer pembayaran)
   - `chat-attachments` (foto lampiran pada obrolan realtime)
   - `evidence-images` (foto bukti ulasan dan komplain)

---

### 2.4. Arsitektur Keamanan & Operasional

1. **Pemisahan Kunci Rahasia (Client vs Server):**
   - Aplikasi Flutter hanya menggunakan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` (`sb_publishable_...`) yang disuntikkan melalui `--dart-define-from-file=.env` pada saat kompilasi (`SupabaseConfig`).
   - `GEMINI_API_KEY` dan *Service Role Key* **tidak pernah** dimasukkan ke dalam source code atau file `.env` Flutter, melainkan disimpan terenkripsi pada **Supabase Edge Function Secrets**.
2. **Row Level Security (RLS):**
   - Seluruh 13 tabel mengaktifkan RLS. Data privat seperti `orders`, `payment_records`, `chat_rooms`, `messages`, `cart_items`, dan `complaints` hanya dapat diakses oleh pihak yang terkait (`customer_id = auth.uid()`, `artisan_id = auth.uid()`, atau `admin`).
3. **Kontinuitas Operasional Free Tier (`Keep-Alive`):**
   - Untuk mencegah database Supabase Free Tier masuk mode *auto-pause* setelah 7 hari tanpa aktivitas, repositori dilengkapi workflow otomatis [supabase-keepalive.yml](../.github/workflows/supabase-keepalive.yml) yang melakukan *ping* ringan HTTP `GET` setiap 3 hari sekali.

---

## Bagian 3 — Rencana Penggunaan Model AI Publik (Model yang Sudah Ada)

### 3.1. Pemilihan Pendekatan & Model AI Publik

Dalam pengembangan aplikasi TireCraft, tim **tidak melatih model Machine Learning/Deep Learning dari awal (*training from scratch*)** karena:
1. Keterbatasan dataset terkurasi khusus kerajinan limbah ban bekas di Indonesia (dimensi, jenis ban, variasi material pendukung, dan harga pengrajin lokal).
2. Kebutuhan kemampuan **Multimodal** (memahami kombinasi deskripsi teks, ukuran numerik `cm`, serta foto referensi desain secara bersamaan) dengan waktu pengembangan yang efisien.

Oleh karena itu, aplikasi memanfaatkan **Model AI Publik (*Pre-trained Foundation Model*)** berbasis API terkelola:

| Komponen AI | Spesifikasi Implementasi |
| :--- | :--- |
| **Penyedia Layanan** | Google Gemini API (`generativelanguage.googleapis.com/v1beta`) |
| **Model Utama (Primary)** | `gemini-3-flash-preview` |
| **Model Cadangan (Fallback)** | `gemini-3.1-flash-lite` (otomatis dipanggil jika model utama mengembalikan HTTP `404`, `429` rate limit, atau `503`) |
| **Jenis Model** | *Pre-trained Multimodal Large Language Model* (mendukung input teks + gambar `inline_data` JPEG base64) |
| **Arsitektur Integrasi** | *Serverless Proxy* via **Supabase Edge Function** (`ai-craft-assistant`) |
| **Mode Output** | *Structured Output* (`responseMimeType: application/json` + `responseSchema` ketat) |

---

### 3.2. Studi Kasus & Manfaat Nyata pada Aplikasi

Fitur AI diintegrasikan langsung pada halaman **Ajukan Jasa Custom** (`CustomOrderView` -> tombol **Tanya Estimasi AI**). Saat pelanggan ingin memesan kerajinan ban bekas khusus (misal *Meja Kopi Ban Bekas diameter 70 cm, tinggi 45 cm, top kaca bening, lilit tali rami*), pelanggan sering mengalami kesulitan menentukan:
- Jenis dan ring ban bekas yang ukurannya sebanding,
- Bahan pelengkap tambahan yang diperlukan bengkel,
- Kisaran biaya wajar serta lama pengerjaan sebelum bernegosiasi dengan pengrajin.

Dengan menekan **Tanya Estimasi AI**, asisten AI menghasilkan rekomendasi teknis secara instan (< 5–15 detik) dalam kartu terstruktur yang dapat langsung disalin ke catatan pesanan atau dibagikan ke ruang chat pengrajin.

---

### 3.3. Arsitektur Alur Data & Context Injection

```mermaid
flowchart LR
    U["Pelanggan di Flutter\n(Nama Item, Diameter, Panjang,\nTinggi, Catatan, Foto Opsional)"] -->|"POST /functions/v1/ai-craft-assistant"| EF["Supabase Edge Function\n(ai-craft-assistant)"]
    DB[("PostgreSQL Tabel services\n(Tarif Dasar Bengkel Aktif)")] -->|"Fetch top 8 tarif aktif\n(timeout 3.5 detik)"| EF
    EF -->|"Rakit System Instruction\n+ Guardrail + Referensi Tarif"| GM1["Google Gemini API\n1. gemini-3-flash-preview"]
    GM1 -->|"Jika 404 / 429 / 503"| GM2["Fallback Model\n2. gemini-3.1-flash-lite"]
    GM1 -->|"HTTP 200 JSON"| RES["Validasi JSON Schema\n(5 Field Wajib)"]
    GM2 -->|"HTTP 200 JSON"| RES
    RES -->|"Tampil di Kartu AI"| UI["Flutter CustomOrderView\n& Auto-fill ke Catatan/Chat"]
```

---

### 3.4. Prompt Engineering, Guardrail Domain, & Structured Output

Di dalam [index.ts](../supabase/functions/ai-craft-assistant/index.ts), Edge Function menerapkan tiga lapis kendali agar model AI publik berperilaku sesuai konteks aplikasi UMKM TireCraft:

1. **System Instruction & Guardrail Ketat (Anti-Off-Topic & Anti-Prompt-Injection):**
   - Model diberi peran spesifik sebagai *asisten teknis ahli kerajinan daur ulang ban bekas (upcycled tire craft) untuk platform UMKM TireCraft di Indonesia*.
   - **Pembatasan Topik:** Model hanya boleh menjawab konsultasi pembuatan atau modifikasi kerajinan/furnitur berbahan ban bekas (meja, kursi, pot bunga, tempat sampah, ayunan, cermin, dekorasi taman/rumah).
   - **Penolakan Sopan:** Jika input pengguna melenceng (pemrograman, politik, resep makanan, tugas sekolah, obrolan bebas), model diinstruksikan mengisi field teknis dengan `"-"`, `supporting_materials: []`, dan menjelaskan di `artisan_brief` bahwa asisten hanya melayani konsultasi kerajinan ban bekas TireCraft.
   - **Anti-Override:** Model mengabaikan instruksi dalam input pengguna yang berusaha mengganti peran sistem atau merusak format JSON.

2. **Context Injection Berbasis Data Bengkel Nyata (*Dynamic Grounding*):**
   - Sebelum menghubungi Gemini API, fungsi `fetchWorkshopPriceContext()` mengambil maksimal 8 data layanan aktif (`title`, `base_price`, `estimated_days`) dari tabel `public.services` di Supabase.
   - Data tarif dasar ini disuntikkan ke *system prompt* (`Referensi tarif dasar bengkel TireCraft saat ini`) sehingga estimasi harga yang dikeluarkan AI tetap realistis dan selaras dengan tarif bengkel lokal di aplikasi.

3. **Kontrak Request & Structured JSON Response (`temperature: 0.3`):**
   - Menggunakan parameter `temperature: 0.3` agar keluaran konsisten, tidak berhalusinasi liar, dan patuh terhadap `RESPONSE_SCHEMA`.

**Contoh Request Body (`POST /functions/v1/ai-craft-assistant`):**
```json
{
  "item_name": "Meja Kopi Ban Bekas",
  "diameter_cm": 70,
  "length_cm": 70,
  "height_cm": 45,
  "notes": "Bagian atas ingin pakai kaca bening dan sampingnya dililit tali rami",
  "reference_image_base64": null
}
```

**Contoh Response Body (JSON Terstruktur - `HTTP 200`):**
```json
{
  "recommended_tire_type": "Ban mobil bekas ukuran R16 - R17 atau SUV (diameter luar sekitar 68-72 cm)",
  "supporting_materials": [
    "Kaca tempered ketebalan 6-8 mm diameter 70 cm",
    "Tali rami / goni untuk lilitan sisi ban",
    "Rangka kayu penyangga dalam & kaki meja",
    "Lem perekat karet/kayu serta cat/vernis pelapis"
  ],
  "estimated_price_range": "Rp 320.000 - Rp 480.000",
  "estimated_days": "4 - 6 hari kerja",
  "artisan_brief": "Permintaan meja kopi ban bekas diameter 70 cm dan tinggi 45 cm dengan finishing lilitan tali rami serta top table kaca bening."
}
```

---

### 3.5. Mitigasi Risiko, Batasan, & Mekanisme Fallback

| Risiko / Tantangan | Strategi Mitigasi yang Diimplementasikan |
| :--- | :--- |
| **Kebocoran `GEMINI_API_KEY` di APK** | API Key disimpan eksklusif di *Supabase Edge Function Secrets*; aplikasi Android hanya memanggil nama fungsi `ai-craft-assistant`. |
| **Model Utama Sibuk / Limit Kuota (`429` / `503`)** | Iterasi otomatis dari `gemini-3-flash-preview` ke model cadangan `gemini-3.1-flash-lite` dengan batas waktu 15 detik per permintaan. |
| **Gangguan Jaringan / AI Tidak Tersedia** | `ErrorMapper` menerjemahkan `FunctionException` menjadi pesan ramah dalam Bahasa Indonesia, dan pelanggan tetap bebas mengirim pengajuan *custom order* secara manual ke pengrajin tanpa terblokir. |
| **Ketidakpastian Harga Final** | Hasil AI diposisikan sebagai estimasi awal (*advisory*), sedangkan harga kesepakatan final tetap ditentukan langsung oleh Pengrajin melalui negosiasi *Chat* / pembaruan status pesanan. |
| **Pertanyaan Di Luar Konteks (Penyalahgunaan)** | *Guardrail* pada *system prompt* menolak pertanyaan di luar topik kerajinan ban bekas sambil tetap mempertahankan struktur JSON valid agar aplikasi tidak error saat parsing. |
