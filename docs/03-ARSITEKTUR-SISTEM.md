# Arsitektur Sistem

> Untuk dokumen lengkap bagian **Perancangan Sistem** siap-kumpul, lihat [PERANCANGAN-SISTEM.md](./PERANCANGAN-SISTEM.md).

Dokumen ini menjelaskan arsitektur tingkat tinggi (*High-Level Architecture*), struktur aplikasi mobile **Flutter + GetX (Modular + SSOT)**, serta strategi keamanan dan operasional menggunakan **Supabase**.

---

## 1. High-Level System Architecture

```mermaid
flowchart TB
    subgraph Client ["Mobile Client (Android - Flutter + GetX)"]
        View["Presentation Layer\n(Views, SSOT Theme & Widgets)"]
        Ctrl["Logic Layer\n(GetX Controllers, Bindings & ErrorMapper)"]
        Repo["Data Layer\n(12 Repositories & 12 Models)"]
        SDK["Supabase Flutter SDK"]
        View <--> Ctrl <--> Repo <--> SDK
    end

    subgraph Supabase ["Supabase Backend Platform (ihfvvhcnypnsmumpkdfq)"]
        Auth["Supabase Auth\n(JWT Authentication + ECC P-256)"]
        PostgREST["PostgREST API\n(Auto-generated REST)"]
        DB[("PostgreSQL Database\n(13 Tabel + Triggers + RLS Policies)")]
        RT["Supabase Realtime\n(WebSocket Postgres Changes)"]
        Storage["Supabase Storage\n(5 Buckets: product, custom, payment, chat, evidence)"]
        Edge["Supabase Edge Functions\n(Deno TypeScript - ai-craft-assistant)"]

        PostgREST <--> DB
        DB --> RT
        Edge -->|"Baca Tarif Aktif"| PostgREST
    end

    subgraph External ["External Public AI Service"]
        Gemini["Google Gemini API\n(gemini-3-flash-preview + gemini-3.1-flash-lite)"]
    end

    SDK <-->|"HTTPS / JWT"| Auth
    SDK <-->|"HTTPS / JSON"| PostgREST
    SDK <-->|"WebSocket (WSS)"| RT
    SDK <-->|"HTTPS Multipart"| Storage
    SDK -->|"HTTPS Invoke"| Edge
    Edge <-->|"HTTPS + Secret GEMINI_API_KEY"| Gemini
```

### Penjelasan Komponen:
1. **Mobile Client (Flutter + GetX):** Bertanggung jawab penuh atas antarmuka pengguna untuk 3 *role* (`customer`, `artisan`, `admin`) dalam satu aplikasi Android, lengkap dengan baseline responsif `360dp`.
2. **Supabase Auth:** Mengelola registrasi, login, dan sesi JWT. Trigger `handle_new_user()` otomatis membuat profil dan memblokir pendaftaran `admin` dari luar.
3. **PostgREST & PostgreSQL:** Menyediakan API CRUD otomatis di atas 13 tabel relasional PostgreSQL (`profiles`, `services`, `products`, `orders`, `custom_requests`, `chat_rooms`, `messages`, `favorites`, `shop_follows`, `cart_items`, `reviews`, `complaints`, `payment_records`) yang dilindungi **Row Level Security (RLS)**.
4. **Supabase Realtime:** Mendengarkan perubahan baris (`INSERT`/`UPDATE`) pada `messages` dan `orders` sehingga obrolan dan pembaruan status muncul seketika.
5. **Supabase Storage:** Menyimpan berkas gambar pada 5 bucket publik (`product-images`, `custom-references`, `payment-proofs`, `chat-attachments`, `evidence-images`).
6. **Supabase Edge Functions (`ai-craft-assistant`):** Berfungsi sebagai *backend proxy* untuk membaca konteks tarif layanan bengkel dan memanggil **Google Gemini API** secara aman tanpa mengekspos *API Key* di sisi aplikasi mobile.

---

## 2. Arsitektur Aplikasi Mobile (Flutter + GetX Modular)

Aplikasi menggunakan pola **Clean Modular GetX** serta **Single Source of Truth (SSOT)** untuk tema dan widget bersama:

```text
tirecraft_app/lib/
├── main.dart
└── app/
    ├── core/
    │   ├── config/
    │   │   └── supabase_config.dart         # Baca SUPABASE_URL & SUPABASE_ANON_KEY via --dart-define
    │   ├── theme/
    │   │   ├── app_colors.dart              # Palet warna terpusat
    │   │   ├── app_spacing.dart             # Jarak, radius & ukuran icon/logo (SSOT)
    │   │   ├── app_text_styles.dart         # Tipografi terpusat
    │   │   └── app_theme.dart               # ThemeData Material 3 (termasuk ChipTheme kontras)
    │   ├── utils/
    │   │   ├── app_formatters.dart          # Format Rupiah, tanggal, dimensi bersih
    │   │   ├── app_snackbar.dart            # Notifikasi error/sukses GetX
    │   │   └── error_mapper.dart            # Pemetaan error teknis ke Bahasa Indonesia
    │   └── widgets/                         # SSOT UI: AppLogo, AppImage, AppButton, AppTextField,
    │                                        # AppDialog, ProductCard, EmptyStateWidget, FloatingChatFab,
    │                                        # OrderStatusBadge, OrderStatusStepper
    ├── data/
    │   ├── models/                          # 12 model Dart murni (fromJson / toJson)
    │   └── repositories/                    # 12 repository abstraksi Supabase
    ├── routes/
    │   ├── app_routes.dart
    │   └── app_pages.dart
    └── modules/
        ├── splash/                          # Cek sesi login & redirect sesuai role
        ├── auth/                            # LoginView, RegisterView, AuthController
        ├── profile/                         # ProfileView, HelpTermsView, ProfileController
        ├── chat/                            # ChatRoomsView, ChatDetailView, ChatController
        ├── customer/
        │   ├── shell/                       # BottomNavigation (4 tab) + FloatingChatFab
        │   ├── catalog/                     # CatalogView, ProductDetailView, CheckoutView
        │   ├── shopfront/                   # ShopfrontView (Etalase Bengkel + Follow)
        │   ├── favorites/                   # FavoritesView
        │   ├── cart/                        # CartView (Multi-Shop per bengkel)
        │   ├── custom_order/                # CustomOrderView + Integrasi Asisten AI
        │   └── orders/                      # CustomerOrdersView, OrderDetailView (5-tahap stepper, resi, ulasan, komplain)
        ├── artisan/
        │   ├── shell/                       # BottomNavigation (4 tab) + FloatingChatFab
        │   ├── orders/                      # ArtisanOrdersView (KPI, harga, verifikasi bayar, progres, resi)
        │   ├── products/                    # ArtisanProductsView, ArtisanProductFormView
        │   ├── services/                    # ArtisanServicesView
        │   └── feedback/                    # ArtisanFeedbackView (Balas ulasan & komplain)
        └── admin/                           # AdminDashboardView (Ringkasan, Pengguna, Produk, Komplain)
```

### Standar Rekayasa Kode:
- **Pemisahan Tanggung Jawab:** `View` hanya merender UI dari state `.obs`; `Controller` mengelola state & memanggil `Repository`; `Repository` satu-satunya lapisan yang mengakses `SupabaseConfig.client`.
- **Lazy Loading:** Menggunakan `Get.lazyPut(..., fenix: true)` pada `Binding` untuk efisiensi memori.

---

## 3. Keamanan & Strategi Operasional

1. **Row Level Security (RLS):** Seluruh 13 tabel mengaktifkan RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY`).
2. **Proteksi Secret AI:** `GEMINI_API_KEY` disimpan sebagai *Supabase Edge Function Secret* (`supabase secrets set GEMINI_API_KEY=...`), tidak pernah dimasukkan ke `.env` Flutter maupun APK.
3. **Strategi Anti Auto-Pause (Supabase Free Tier):**
   - Workflow `.github/workflows/supabase-keepalive.yml` menjalankan `curl` HTTP `GET` setiap 3 hari ke `/rest/v1/products?select=id&limit=1` agar project Supabase Free Tier tetap aktif.
