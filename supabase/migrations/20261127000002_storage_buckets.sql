-- Storage Buckets & Policies for TireCraft

INSERT INTO storage.buckets (id, name, public)
VALUES
  ('product-images', 'product-images', true),
  ('custom-references', 'custom-references', true),
  ('payment-proofs', 'payment-proofs', true),
  ('chat-attachments', 'chat-attachments', true)
ON CONFLICT (id) DO NOTHING;

-- Allow public read on TireCraft image buckets
DROP POLICY IF EXISTS "Public read TireCraft images" ON storage.objects;
CREATE POLICY "Public read TireCraft images"
  ON storage.objects FOR SELECT
  USING (bucket_id IN ('product-images', 'custom-references', 'payment-proofs', 'chat-attachments'));

-- Allow authenticated users to upload to TireCraft buckets
DROP POLICY IF EXISTS "Authenticated upload TireCraft images" ON storage.objects;
CREATE POLICY "Authenticated upload TireCraft images"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id IN ('product-images', 'custom-references', 'payment-proofs', 'chat-attachments'));

-- Allow owners to update/delete their own uploaded objects
DROP POLICY IF EXISTS "Owner update TireCraft images" ON storage.objects;
CREATE POLICY "Owner update TireCraft images"
  ON storage.objects FOR UPDATE TO authenticated
  USING (auth.uid() = owner);

DROP POLICY IF EXISTS "Owner delete TireCraft images" ON storage.objects;
CREATE POLICY "Owner delete TireCraft images"
  ON storage.objects FOR DELETE TO authenticated
  USING (auth.uid() = owner);
