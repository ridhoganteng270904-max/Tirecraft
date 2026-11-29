-- Migration 06: Marketplace UI/UX Overhaul, Multi-Media Products, & Payment Recording (100% English DB schema)
-- Aligned with thesis scope Section 1.3 (payment recording & confirmation, multi-device Android UI, product catalog & custom service).

-- 1. Extend public.products with discount pricing, multi-photo gallery, optional video, production origin, and cached stats
ALTER TABLE public.products
  ADD COLUMN IF NOT EXISTS original_price NUMERIC(12, 2) CHECK (original_price IS NULL OR original_price >= 0),
  ADD COLUMN IF NOT EXISTS media_urls JSONB NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS video_url TEXT,
  ADD COLUMN IF NOT EXISTS production_address TEXT,
  ADD COLUMN IF NOT EXISTS production_city TEXT,
  ADD COLUMN IF NOT EXISTS materials TEXT,
  ADD COLUMN IF NOT EXISTS style TEXT,
  ADD COLUMN IF NOT EXISTS rating_avg NUMERIC(3, 2) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS review_count INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS sales_count INT NOT NULL DEFAULT 0;

-- Backfill existing single image_url into media_urls when empty
UPDATE public.products
SET media_urls = jsonb_build_array(image_url)
WHERE image_url IS NOT NULL
  AND image_url <> ''
  AND (media_urls IS NULL OR jsonb_array_length(media_urls) = 0);

-- 2. Payment Records table (Thesis Section 1.3 Point 7: payment recording & confirmation)
CREATE TABLE IF NOT EXISTS public.payment_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL UNIQUE REFERENCES public.orders(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
  payment_method TEXT NOT NULL DEFAULT 'bank_transfer'
    CHECK (payment_method IN ('bank_transfer', 'e_wallet', 'cash_on_delivery')),
  proof_url TEXT,
  status TEXT NOT NULL DEFAULT 'pending_confirmation'
    CHECK (status IN ('pending_confirmation', 'confirmed', 'rejected')),
  confirmed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  confirmed_at TIMESTAMPTZ,
  rejection_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_payment_records_order ON public.payment_records(order_id);
CREATE INDEX IF NOT EXISTS idx_payment_records_artisan ON public.payment_records(artisan_id);
CREATE INDEX IF NOT EXISTS idx_payment_records_status ON public.payment_records(status);

DROP TRIGGER IF EXISTS trg_payment_records_updated_at ON public.payment_records;
CREATE TRIGGER trg_payment_records_updated_at BEFORE UPDATE ON public.payment_records
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 3. Triggers to keep product rating_avg, review_count, and sales_count synchronized
CREATE OR REPLACE FUNCTION public.sync_product_review_stats()
RETURNS TRIGGER AS $$
DECLARE
  target_product_id UUID;
BEGIN
  target_product_id := COALESCE(NEW.product_id, OLD.product_id);
  IF target_product_id IS NULL THEN
    RETURN NULL;
  END IF;

  UPDATE public.products p
  SET
    review_count = sub.cnt,
    rating_avg = sub.avg_rating
  FROM (
    SELECT
      COUNT(*)::INT AS cnt,
      COALESCE(ROUND(AVG(rating)::NUMERIC, 2), 0) AS avg_rating
    FROM public.reviews
    WHERE product_id = target_product_id
  ) sub
  WHERE p.id = target_product_id;

  RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_reviews_sync_product ON public.reviews;
CREATE TRIGGER trg_reviews_sync_product
  AFTER INSERT OR UPDATE OR DELETE ON public.reviews
  FOR EACH ROW EXECUTE FUNCTION public.sync_product_review_stats();

CREATE OR REPLACE FUNCTION public.sync_product_sales_stats()
RETURNS TRIGGER AS $$
DECLARE
  target_product_id UUID;
BEGIN
  target_product_id := COALESCE(NEW.product_id, OLD.product_id);
  IF target_product_id IS NULL THEN
    RETURN NULL;
  END IF;

  UPDATE public.products p
  SET sales_count = COALESCE(sub.total_qty, 0)
  FROM (
    SELECT COALESCE(SUM(quantity), 0)::INT AS total_qty
    FROM public.orders
    WHERE product_id = target_product_id
      AND status = 'completed'
  ) sub
  WHERE p.id = target_product_id;

  RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_orders_sync_product_sales ON public.orders;
CREATE TRIGGER trg_orders_sync_product_sales
  AFTER INSERT OR UPDATE OR DELETE ON public.orders
  FOR EACH ROW EXECUTE FUNCTION public.sync_product_sales_stats();

-- 4. Enable Realtime & RLS on payment_records
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'payment_records'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.payment_records;
  END IF;
END $$;

ALTER TABLE public.payment_records ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Payment records participant read" ON public.payment_records;
CREATE POLICY "Payment records participant read" ON public.payment_records
  FOR SELECT TO authenticated
  USING (
    customer_id = auth.uid()
    OR artisan_id = auth.uid()
    OR public.current_user_role() = 'admin'
  );

DROP POLICY IF EXISTS "Payment records participant insert" ON public.payment_records;
CREATE POLICY "Payment records participant insert" ON public.payment_records
  FOR INSERT TO authenticated
  WITH CHECK (
    customer_id = auth.uid()
    OR artisan_id = auth.uid()
    OR public.current_user_role() = 'admin'
  );

DROP POLICY IF EXISTS "Payment records participant update" ON public.payment_records;
CREATE POLICY "Payment records participant update" ON public.payment_records
  FOR UPDATE TO authenticated
  USING (
    customer_id = auth.uid()
    OR artisan_id = auth.uid()
    OR public.current_user_role() = 'admin'
  );

GRANT SELECT, INSERT, UPDATE ON public.payment_records TO authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
