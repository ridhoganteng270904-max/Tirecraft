-- Migration 05: Etsy + Fastwork + Sejasa inspired features (100% English DB schema)
-- Covers: shopfront metadata, product variations & fulfillment, favorites, follows,
-- multi-shop cart, contextual chat custom offers, progress proofing, reviews, complaints.

-- 1. Enhance profiles for Shopfront & Artisan verification
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS shop_description TEXT,
  ADD COLUMN IF NOT EXISTS shop_policies TEXT,
  ADD COLUMN IF NOT EXISTS is_verified BOOLEAN NOT NULL DEFAULT FALSE;

-- 2. Enhance products for Etsy-style fulfillment, customizability, and dynamic variations
ALTER TABLE public.products
  ADD COLUMN IF NOT EXISTS fulfillment_type TEXT NOT NULL DEFAULT 'ready_stock'
    CHECK (fulfillment_type IN ('ready_stock', 'made_to_order')),
  ADD COLUMN IF NOT EXISTS processing_days INT NOT NULL DEFAULT 3 CHECK (processing_days > 0),
  ADD COLUMN IF NOT EXISTS is_customizable BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS variations JSONB NOT NULL DEFAULT '[]'::jsonb;

-- 3. Enhance orders for selected variations, personalization, receipt code, and progress proofing
ALTER TABLE public.orders
  ADD COLUMN IF NOT EXISTS receipt_code TEXT,
  ADD COLUMN IF NOT EXISTS selected_variation TEXT,
  ADD COLUMN IF NOT EXISTS personalization_note TEXT,
  ADD COLUMN IF NOT EXISTS progress_photos JSONB NOT NULL DEFAULT '[]'::jsonb;

CREATE OR REPLACE FUNCTION public.assign_receipt_code()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.receipt_code IS NULL OR NEW.receipt_code = '' THEN
    NEW.receipt_code := 'TC-' || TO_CHAR(NOW(), 'YYMMDD') || '-' || UPPER(SUBSTRING(NEW.id::text, 1, 4));
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_orders_receipt_code ON public.orders;
CREATE TRIGGER trg_orders_receipt_code
  BEFORE INSERT ON public.orders
  FOR EACH ROW EXECUTE FUNCTION public.assign_receipt_code();

-- Backfill existing orders with receipt codes
UPDATE public.orders
SET receipt_code = 'TC-' || TO_CHAR(created_at, 'YYMMDD') || '-' || UPPER(SUBSTRING(id::text, 1, 4))
WHERE receipt_code IS NULL;

-- 4. Enhance messages for structured Custom Offer cards in Chat
ALTER TABLE public.messages
  ADD COLUMN IF NOT EXISTS message_type TEXT NOT NULL DEFAULT 'text'
    CHECK (message_type IN ('text', 'custom_offer', 'progress_photo')),
  ADD COLUMN IF NOT EXISTS offer_payload JSONB;

-- 5. Favorites (Wishlist Products)
CREATE TABLE IF NOT EXISTS public.favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, product_id)
);

-- 6. Shop Follows (Following Artisans)
CREATE TABLE IF NOT EXISTS public.shop_follows (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  follower_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (follower_id, artisan_id)
);

-- 7. Multi-Shop Cart Items
CREATE TABLE IF NOT EXISTS public.cart_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
  selected_variation TEXT,
  price_delta NUMERIC(12, 2) NOT NULL DEFAULT 0,
  personalization_note TEXT,
  order_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_cart_items_updated_at ON public.cart_items;
CREATE TRIGGER trg_cart_items_updated_at BEFORE UPDATE ON public.cart_items
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 8. Item & Shop Reviews with Artisan Reply
CREATE TABLE IF NOT EXISTS public.reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL UNIQUE REFERENCES public.orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
  customer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT NOT NULL,
  photo_url TEXT,
  artisan_reply TEXT,
  replied_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Two-Step Complaint / Dispute Resolution (Customer -> Artisan -> Admin)
CREATE TABLE IF NOT EXISTS public.complaints (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  reporter_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  reason TEXT NOT NULL,
  evidence_url TEXT,
  status TEXT NOT NULL DEFAULT 'reported_to_artisan'
    CHECK (status IN ('reported_to_artisan', 'escalated_to_admin', 'resolved')),
  artisan_note TEXT,
  admin_resolution TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_complaints_updated_at ON public.complaints;
CREATE TRIGGER trg_complaints_updated_at BEFORE UPDATE ON public.complaints
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Indexes
CREATE INDEX IF NOT EXISTS idx_favorites_user ON public.favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_shop_follows_follower ON public.shop_follows(follower_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_user ON public.cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_reviews_product ON public.reviews(product_id);
CREATE INDEX IF NOT EXISTS idx_reviews_artisan ON public.reviews(artisan_id);
CREATE INDEX IF NOT EXISTS idx_complaints_order ON public.complaints(order_id);

-- Storage bucket for review & complaint evidence photos
INSERT INTO storage.buckets (id, name, public)
VALUES ('evidence-images', 'evidence-images', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public read TireCraft images" ON storage.objects;
CREATE POLICY "Public read TireCraft images"
  ON storage.objects FOR SELECT
  USING (bucket_id IN ('product-images', 'custom-references', 'payment-proofs', 'chat-attachments', 'evidence-images'));

DROP POLICY IF EXISTS "Authenticated upload TireCraft images" ON storage.objects;
CREATE POLICY "Authenticated upload TireCraft images"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id IN ('product-images', 'custom-references', 'payment-proofs', 'chat-attachments', 'evidence-images'));

-- Enable RLS on new tables
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shop_follows ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.complaints ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users manage own favorites" ON public.favorites;
CREATE POLICY "Users manage own favorites" ON public.favorites
  FOR ALL TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "Users manage own follows" ON public.shop_follows;
CREATE POLICY "Users manage own follows" ON public.shop_follows
  FOR ALL TO authenticated
  USING (follower_id = auth.uid())
  WITH CHECK (follower_id = auth.uid());

DROP POLICY IF EXISTS "Users manage own cart" ON public.cart_items;
CREATE POLICY "Users manage own cart" ON public.cart_items
  FOR ALL TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "Reviews readable by all" ON public.reviews;
CREATE POLICY "Reviews readable by all" ON public.reviews
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Customers create own reviews" ON public.reviews;
CREATE POLICY "Customers create own reviews" ON public.reviews
  FOR INSERT TO authenticated
  WITH CHECK (customer_id = auth.uid());

DROP POLICY IF EXISTS "Artisans reply to own reviews" ON public.reviews;
CREATE POLICY "Artisans reply to own reviews" ON public.reviews
  FOR UPDATE TO authenticated
  USING (artisan_id = auth.uid() OR public.current_user_role() = 'admin');

DROP POLICY IF EXISTS "Complaints access" ON public.complaints;
CREATE POLICY "Complaints access" ON public.complaints
  FOR SELECT TO authenticated
  USING (reporter_id = auth.uid() OR artisan_id = auth.uid() OR public.current_user_role() = 'admin');

DROP POLICY IF EXISTS "Customers create complaints" ON public.complaints;
CREATE POLICY "Customers create complaints" ON public.complaints
  FOR INSERT TO authenticated
  WITH CHECK (reporter_id = auth.uid());

DROP POLICY IF EXISTS "Participants update complaints" ON public.complaints;
CREATE POLICY "Participants update complaints" ON public.complaints
  FOR UPDATE TO authenticated
  USING (reporter_id = auth.uid() OR artisan_id = auth.uid() OR public.current_user_role() = 'admin');

-- Grants for anon, authenticated, and service_role
GRANT SELECT ON public.reviews TO anon;

GRANT SELECT, INSERT, UPDATE, DELETE ON
  public.favorites,
  public.shop_follows,
  public.cart_items,
  public.reviews,
  public.complaints
TO authenticated;

GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
