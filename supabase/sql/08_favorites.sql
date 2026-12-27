-- P-7.1 - Favoriler ve erişim politikaları

BEGIN;

-- 1. Kullanıcının ilgili hayvanı daha önce
-- favorilerine ekleyip eklemediğini kontrol eder.
-- RLS politikaları arasında döngü oluşmasını önler.

CREATE OR REPLACE FUNCTION private.is_own_favorite(
    p_animal_id UUID
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.favorites f
        WHERE f.animal_id = p_animal_id
          AND f.user_id = (SELECT auth.uid())
    );
$$;

REVOKE ALL ON FUNCTION
private.is_own_favorite(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION
private.is_own_favorite(UUID)
TO authenticated;

-- 2. Yalnızca yuva arayan hayvanlar
-- favorilere eklenebilir.

ALTER POLICY favorites_insert_own
ON public.favorites
WITH CHECK (
    user_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = favorites.animal_id
          AND a.status = 'available'
    )
);

-- 3. Hayvan görüntüleme yetkileri

ALTER POLICY animals_select
ON public.animals
USING (
    status = 'available'

    OR private.is_shelter_member(shelter_id)

    OR (
        status = 'adopted'
        AND private.is_own_favorite(id)
    )
);

COMMIT;
