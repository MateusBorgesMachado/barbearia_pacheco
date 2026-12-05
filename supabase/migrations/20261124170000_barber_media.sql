-- Barber avatar plus shop logo and background, stored in public buckets.

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS avatar_url text;

CREATE TABLE IF NOT EXISTS public.shop_settings (
  id integer PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  logo_url text,
  background_url text,
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.shop_settings (id)
VALUES (1)
ON CONFLICT (id) DO NOTHING;

ALTER TABLE public.shop_settings ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON public.shop_settings TO anon, authenticated;
GRANT UPDATE ON public.shop_settings TO authenticated;

DROP POLICY IF EXISTS "Qualquer pessoa ve a marca" ON public.shop_settings;
CREATE POLICY "Qualquer pessoa ve a marca"
ON public.shop_settings
FOR SELECT
TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Barbeiros atualizam a marca" ON public.shop_settings;
CREATE POLICY "Barbeiros atualizam a marca"
ON public.shop_settings
FOR UPDATE
TO authenticated
USING (private.current_user_role() = 'barber')
WITH CHECK (private.current_user_role() = 'barber');

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  (
    'avatars',
    'avatars',
    true,
    2097152,
    ARRAY['image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'branding',
    'branding',
    true,
    5242880,
    ARRAY['image/jpeg', 'image/png', 'image/webp']
  )
ON CONFLICT (id) DO UPDATE
SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "Leitura publica dos avatares" ON storage.objects;
CREATE POLICY "Leitura publica dos avatares"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (bucket_id = 'avatars');

DROP POLICY IF EXISTS "Barbeiro envia o proprio avatar" ON storage.objects;
CREATE POLICY "Barbeiro envia o proprio avatar"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'avatars'
  AND private.current_user_role() = 'barber'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
);

DROP POLICY IF EXISTS "Barbeiro atualiza o proprio avatar" ON storage.objects;
CREATE POLICY "Barbeiro atualiza o proprio avatar"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'avatars'
  AND private.current_user_role() = 'barber'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
)
WITH CHECK (
  bucket_id = 'avatars'
  AND private.current_user_role() = 'barber'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
);

DROP POLICY IF EXISTS "Barbeiro remove o proprio avatar" ON storage.objects;
CREATE POLICY "Barbeiro remove o proprio avatar"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'avatars'
  AND private.current_user_role() = 'barber'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
);

DROP POLICY IF EXISTS "Leitura publica da marca" ON storage.objects;
CREATE POLICY "Leitura publica da marca"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (bucket_id = 'branding');

DROP POLICY IF EXISTS "Barbeiro envia a marca" ON storage.objects;
CREATE POLICY "Barbeiro envia a marca"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'branding'
  AND private.current_user_role() = 'barber'
  AND name IN ('logo', 'background')
);

DROP POLICY IF EXISTS "Barbeiro atualiza a marca" ON storage.objects;
CREATE POLICY "Barbeiro atualiza a marca"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'branding'
  AND private.current_user_role() = 'barber'
  AND name IN ('logo', 'background')
)
WITH CHECK (
  bucket_id = 'branding'
  AND private.current_user_role() = 'barber'
  AND name IN ('logo', 'background')
);
