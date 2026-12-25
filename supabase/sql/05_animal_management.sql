-- P-6.9 - Hayvan ekleme ve düzenleme işlemleri
-- Hayvan ve bakım bilgileri birlikte kaydedilir.

BEGIN;

-- 1. Hayvan ekleme

CREATE OR REPLACE FUNCTION public.create_animal_with_needs(
    p_shelter_id UUID,
    p_animal_type_id INTEGER,
    p_breed_id INTEGER,
    p_name TEXT,
    p_birth_date DATE,
    p_gender TEXT,
    p_description TEXT,
    p_apartment_friendly BOOLEAN,
    p_needs_garden BOOLEAN,
    p_child_friendly BOOLEAN,
    p_pet_friendly BOOLEAN,
    p_required_daily_minutes INTEGER,
    p_requires_experience BOOLEAN
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    v_animal_id UUID;
BEGIN
    -- Oturum kontrolü
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'Oturum açmanız gerekmektedir.'
            USING ERRCODE = '42501';
    END IF;

    -- Barınak yönetim yetkisi
    IF private.has_shelter_role(
        p_shelter_id,
        'shelter_manager'
    ) IS NOT TRUE THEN
        RAISE EXCEPTION 'Bu işlem için yetkiniz bulunmamaktadır.'
            USING ERRCODE = '42501';
    END IF;

    -- Hayvan adı kontrolü
    IF p_name IS NULL OR p_name !~ '[^[:space:]]' THEN
        RAISE EXCEPTION 'Hayvan adı zorunludur.'
            USING ERRCODE = '22023';
    END IF;

    -- Hayvan kaydı
    INSERT INTO public.animals (
        shelter_id,
        animal_type_id,
        breed_id,
        name,
        birth_date,
        gender,
        description
    )
    VALUES (
        p_shelter_id,
        p_animal_type_id,
        p_breed_id,
        BTRIM(p_name),
        p_birth_date,
        p_gender,
        NULLIF(BTRIM(p_description), '')
    )
    RETURNING id INTO v_animal_id;

    -- Bakım ihtiyaçları
    INSERT INTO public.animal_needs (
        animal_id,
        apartment_friendly,
        needs_garden,
        child_friendly,
        pet_friendly,
        required_daily_minutes,
        requires_experience
    )
    VALUES (
        v_animal_id,
        p_apartment_friendly,
        p_needs_garden,
        p_child_friendly,
        p_pet_friendly,
        p_required_daily_minutes,
        p_requires_experience
    );

    RETURN v_animal_id;
END;
$$;

-- 2. Hayvan düzenleme

CREATE OR REPLACE FUNCTION public.update_animal_with_needs(
    p_animal_id UUID,
    p_animal_type_id INTEGER,
    p_breed_id INTEGER,
    p_name TEXT,
    p_birth_date DATE,
    p_gender TEXT,
    p_description TEXT,
    p_apartment_friendly BOOLEAN,
    p_needs_garden BOOLEAN,
    p_child_friendly BOOLEAN,
    p_pet_friendly BOOLEAN,
    p_required_daily_minutes INTEGER,
    p_requires_experience BOOLEAN
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    v_shelter_id UUID;
BEGIN
    -- Oturum kontrolü
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'Oturum açmanız gerekmektedir.'
            USING ERRCODE = '42501';
    END IF;

    -- Hayvanın mevcut barınağını bul
    SELECT a.shelter_id
    INTO v_shelter_id
    FROM public.animals a
    WHERE a.id = p_animal_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hayvan kaydı bulunamadı.'
            USING ERRCODE = 'P0002';
    END IF;

    -- Barınak yönetim yetkisi
    IF private.has_shelter_role(
        v_shelter_id,
        'shelter_manager'
    ) IS NOT TRUE THEN
        RAISE EXCEPTION 'Bu işlem için yetkiniz bulunmamaktadır.'
            USING ERRCODE = '42501';
    END IF;

    -- Hayvan adı kontrolü
    IF p_name IS NULL OR p_name !~ '[^[:space:]]' THEN
        RAISE EXCEPTION 'Hayvan adı zorunludur.'
            USING ERRCODE = '22023';
    END IF;

    -- Düzenlenebilir hayvan bilgileri
    UPDATE public.animals
    SET
        animal_type_id = p_animal_type_id,
        breed_id = p_breed_id,
        name = BTRIM(p_name),
        birth_date = p_birth_date,
        gender = p_gender,
        description = NULLIF(BTRIM(p_description), '')
    WHERE id = p_animal_id
      AND shelter_id = v_shelter_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hayvan kaydı güncellenemedi.'
            USING ERRCODE = '42501';
    END IF;

    -- Bakım kaydı varsa güncelle, yoksa oluştur
    INSERT INTO public.animal_needs (
        animal_id,
        apartment_friendly,
        needs_garden,
        child_friendly,
        pet_friendly,
        required_daily_minutes,
        requires_experience
    )
    VALUES (
        p_animal_id,
        p_apartment_friendly,
        p_needs_garden,
        p_child_friendly,
        p_pet_friendly,
        p_required_daily_minutes,
        p_requires_experience
    )
    ON CONFLICT (animal_id)
    DO UPDATE SET
        apartment_friendly = EXCLUDED.apartment_friendly,
        needs_garden = EXCLUDED.needs_garden,
        child_friendly = EXCLUDED.child_friendly,
        pet_friendly = EXCLUDED.pet_friendly,
        required_daily_minutes = EXCLUDED.required_daily_minutes,
        requires_experience = EXCLUDED.requires_experience;

END;
$$;

-- 3. Fonksiyon erişim yetkileri

REVOKE ALL ON FUNCTION public.create_animal_with_needs(
    UUID, INTEGER, INTEGER, TEXT, DATE, TEXT, TEXT,
    BOOLEAN, BOOLEAN, BOOLEAN, BOOLEAN, INTEGER, BOOLEAN
) FROM PUBLIC, anon, service_role;

REVOKE ALL ON FUNCTION public.update_animal_with_needs(
    UUID, INTEGER, INTEGER, TEXT, DATE, TEXT, TEXT,
    BOOLEAN, BOOLEAN, BOOLEAN, BOOLEAN, INTEGER, BOOLEAN
) FROM PUBLIC, anon, service_role;

GRANT EXECUTE ON FUNCTION public.create_animal_with_needs(
    UUID, INTEGER, INTEGER, TEXT, DATE, TEXT, TEXT,
    BOOLEAN, BOOLEAN, BOOLEAN, BOOLEAN, INTEGER, BOOLEAN
) TO authenticated;

GRANT EXECUTE ON FUNCTION public.update_animal_with_needs(
    UUID, INTEGER, INTEGER, TEXT, DATE, TEXT, TEXT,
    BOOLEAN, BOOLEAN, BOOLEAN, BOOLEAN, INTEGER, BOOLEAN
) TO authenticated;

COMMIT;