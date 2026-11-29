-- Explicit PostgreSQL role grants for Supabase anon & authenticated roles
-- (RLS policies still enforce row-level access control)

GRANT USAGE ON SCHEMA public TO anon, authenticated;

GRANT SELECT ON public.products TO anon;
GRANT SELECT ON public.services TO anon;

GRANT SELECT, INSERT, UPDATE, DELETE ON
  public.profiles,
  public.services,
  public.products,
  public.orders,
  public.custom_requests,
  public.chat_rooms,
  public.messages
TO authenticated;
