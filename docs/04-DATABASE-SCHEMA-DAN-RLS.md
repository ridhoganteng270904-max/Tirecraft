# Skema Database, ERD, & Row Level Security (Supabase PostgreSQL)

Dokumen ini berisi **Entity Relationship Diagram (ERD)** untuk kebutuhan bab perancangan sistem serta skrip **SQL siap eksekusi** pada **Supabase SQL Editor**.

---

## 1. Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    profiles ||--o{ services : "menyediakan"
    profiles ||--o{ products : "menjual"
    profiles ||--o{ orders : "memesan (customer)"
    profiles ||--o{ orders : "mengerjakan (artisan)"
    products ||--o{ orders : "dipesan_dalam"
    orders ||--o| custom_requests : "memiliki_detail"
    profiles ||--o{ chat_rooms : "customer"
    profiles ||--o{ chat_rooms : "artisan"
    orders ||--o| chat_rooms : "terkait"
    chat_rooms ||--o{ messages : "berisi"
    profiles ||--o{ messages : "mengirim"

    profiles {
        uuid id PK
        text full_name
        text phone
        text address
        text role "pelanggan | pengrajin | admin"
        text avatar_url
        boolean is_active
        timestamptz created_at
    }

    services {
        uuid id PK
        uuid artisan_id FK
        text title
        text description
        numeric base_price
        int estimated_days
        boolean is_active
    }

    products {
        uuid id PK
        uuid artisan_id FK
        text name
        text category
        text description
        numeric price
        int stock
        text image_url
        boolean is_available
        timestamptz created_at
    }

    orders {
        uuid id PK
        uuid customer_id FK
        uuid artisan_id FK
        text order_type "product | custom"
        uuid product_id FK "nullable"
        int quantity
        numeric total_price
        text status "pending | negotiating | waiting_payment | in_progress | completed | cancelled"
        text payment_proof_url
        text shipping_address
        timestamptz created_at
    }

    custom_requests {
        uuid id PK
        uuid order_id FK
        text item_name
        numeric diameter_cm
        numeric length_cm
        numeric height_cm
        text notes
        text reference_image_url
        text ai_recommendation
    }

    chat_rooms {
        uuid id PK
        uuid customer_id FK
        uuid artisan_id FK
        uuid order_id FK "nullable"
        timestamptz updated_at
    }

    messages {
        uuid id PK
        uuid room_id FK
        uuid sender_id FK
        text message_text
        text attachment_url
        timestamptz created_at
    }
```

---

## 2. Skrip SQL Schema (Siap Jalankan di Supabase)

```sql
-- 1. Tabel Profiles (terhubung ke auth.users)
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  phone TEXT,
  address TEXT,
  role TEXT NOT NULL DEFAULT 'pelanggan' CHECK (role IN ('pelanggan', 'pengrajin', 'admin')),
  avatar_url TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Tabel Services (Informasi Layanan Jasa Pengrajin)
CREATE TABLE public.services (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  base_price NUMERIC(12, 2) NOT NULL DEFAULT 0,
  estimated_days INT NOT NULL DEFAULT 7,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Tabel Products (Katalog Produk Kerajinan Ban Bekas)
CREATE TABLE public.products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  description TEXT,
  price NUMERIC(12, 2) NOT NULL CHECK (price >= 0),
  stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
  image_url TEXT,
  is_available BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Tabel Orders (Transaksi Produk & Pengajuan Jasa Custom)
CREATE TABLE public.orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  order_type TEXT NOT NULL CHECK (order_type IN ('product', 'custom')),
  product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
  quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
  total_price NUMERIC(12, 2) NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('pending', 'negotiating', 'waiting_payment', 'in_progress', 'completed', 'cancelled')
  ),
  payment_proof_url TEXT,
  shipping_address TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Tabel Custom Requests (Spesifikasi Detail Custom Ban Bekas)
CREATE TABLE public.custom_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL UNIQUE REFERENCES public.orders(id) ON DELETE CASCADE,
  item_name TEXT NOT NULL,
  diameter_cm NUMERIC(8, 2),
  length_cm NUMERIC(8, 2),
  height_cm NUMERIC(8, 2),
  notes TEXT,
  reference_image_url TEXT,
  ai_recommendation TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Tabel Chat Rooms
CREATE TABLE public.chat_rooms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  order_id UUID REFERENCES public.orders(id) ON DELETE SET NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (customer_id, artisan_id, order_id)
);

-- 7. Tabel Messages (Realtime Chat)
CREATE TABLE public.messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id UUID NOT NULL REFERENCES public.chat_rooms(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  message_text TEXT NOT NULL,
  attachment_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Aktifkan Realtime pada tabel messages dan orders
ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
ALTER PUBLICATION supabase_realtime ADD TABLE public.orders;
```

---

## 3. Trigger Otomatis & Row Level Security (RLS)

```sql
-- Helper function untuk cek role user saat ini
CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS TEXT AS $$
  SELECT role FROM public.profiles WHERE id = auth.uid();
$$ LANGUAGE SQL STABLE SECURITY DEFINER;

-- Trigger otomatis buat baris di profiles saat user register
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, phone, address, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'Pengguna Baru'),
    NEW.raw_user_meta_data->>'phone',
    NEW.raw_user_meta_data->>'address',
    COALESCE(NEW.raw_user_meta_data->>'role', 'pelanggan')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Aktifkan RLS di semua tabel
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Kebijakan Ringkas RLS:
-- Profiles: semua user login bisa lihat profil dasar; user edit miliknya; admin kelola semua
CREATE POLICY "Profiles readable by authenticated" ON public.profiles FOR SELECT TO authenticated USING (true);
CREATE POLICY "Users update own profile" ON public.profiles FOR UPDATE TO authenticated USING (auth.uid() = id OR public.current_user_role() = 'admin');

-- Products & Services: publik/authenticated bisa baca; pengrajin kelola miliknya
CREATE POLICY "Products readable" ON public.products FOR SELECT USING (true);
CREATE POLICY "Artisan manage own products" ON public.products FOR ALL TO authenticated USING (artisan_id = auth.uid() OR public.current_user_role() = 'admin');

CREATE POLICY "Services readable" ON public.services FOR SELECT USING (true);
CREATE POLICY "Artisan manage own services" ON public.services FOR ALL TO authenticated USING (artisan_id = auth.uid() OR public.current_user_role() = 'admin');

-- Orders: hanya customer terkait, artisan terkait, atau admin
CREATE POLICY "Orders access" ON public.orders FOR SELECT TO authenticated
  USING (customer_id = auth.uid() OR artisan_id = auth.uid() OR public.current_user_role() = 'admin');
CREATE POLICY "Customer create order" ON public.orders FOR INSERT TO authenticated
  WITH CHECK (customer_id = auth.uid());
CREATE POLICY "Participant update order" ON public.orders FOR UPDATE TO authenticated
  USING (customer_id = auth.uid() OR artisan_id = auth.uid() OR public.current_user_role() = 'admin');

-- Custom Requests: ikut kepemilikan order
CREATE POLICY "Custom requests access" ON public.custom_requests FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id AND (o.customer_id = auth.uid() OR o.artisan_id = auth.uid() OR public.current_user_role() = 'admin')
    )
  );

-- Chat Rooms & Messages: hanya customer & artisan di room tersebut
CREATE POLICY "Chat rooms access" ON public.chat_rooms FOR ALL TO authenticated
  USING (customer_id = auth.uid() OR artisan_id = auth.uid());

CREATE POLICY "Messages access" ON public.messages FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.chat_rooms r
      WHERE r.id = room_id AND (r.customer_id = auth.uid() OR r.artisan_id = auth.uid())
    )
  );
```

---

## 4. Konfigurasi Storage Buckets (Supabase Storage)
Buat 4 *bucket* di Supabase Storage:
1. `product-images` (Public read; upload hanya oleh Pengrajin).
2. `custom-references` (Authenticated read/upload oleh Pelanggan).
3. `payment-proofs` (Authenticated read/upload oleh Pelanggan & Pengrajin terkait).
4. `chat-attachments` (Authenticated read/upload oleh peserta *chat*).
