-- P-6.10 - Hayvan fotoğrafları erişim politikaları

-- Storage yapılandırması
-- Bucket adı: animal-photos
-- Erişim: Private
-- Maksimum dosya boyutu: 5 MB
-- İzin verilen MIME türleri: image/jpeg, image/png
--
-- Supabase Storage üzerinden yukarıdaki ayarlarla
-- animal-photos bucket'ı oluşturulmalıdır.
--
-- Dosya yolu:
-- shelterId/animalId/benzersizDosyaAdi.jpg

BEGIN;

-- 1. Dosya yolu ve yönetici yetkisi kontrolü

CREATE OR REPLACE FUNCTION private.can_manage_animal_photo(
    p_path TEXT
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE auth.uid() IS NOT NULL

          AND array_length(
              storage.foldername(p_path), 1
          ) = 2

          AND (storage.foldername(p_path))[1]
              = a.shelter_id::TEXT

          AND (storage.foldername(p_path))[2]
              = a.id::TEXT

          AND storage.filename(p_path) ~
              '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|jpeg|png)$'

          AND private.has_shelter_role(
              a.shelter_id,
              'shelter_manager'
          )
    );
$$;

REVOKE ALL ON FUNCTION
private.can_manage_animal_photo(TEXT)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION
private.can_manage_animal_photo(TEXT)
TO authenticated;


-- 2. Kayıtlı hayvan fotoğraflarını görüntüleme

CREATE POLICY animal_storage_select
ON storage.objects
FOR SELECT
TO authenticated
USING (
    bucket_id = 'animal-photos'

    AND EXISTS (
        SELECT 1
        FROM public.animal_photos ap
        JOIN public.animals a
            ON a.id = ap.animal_id

        WHERE ap.photo_path = storage.objects.name

          AND array_length(
              storage.foldername(storage.objects.name), 1
          ) = 2

          AND (
              storage.foldername(storage.objects.name)
          )[1] = a.shelter_id::TEXT

          AND (
              storage.foldername(storage.objects.name)
          )[2] = a.id::TEXT
    )
);


-- 3. Barınak yöneticisinin fotoğraf yüklemesi

CREATE POLICY animal_storage_insert_manager
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'animal-photos'

    AND private.can_manage_animal_photo(name)

    AND LOWER(storage.extension(name))
        IN ('jpg', 'jpeg', 'png')
);


-- 4. Silme işlemi için gerekli okuma izni
-- Veritabanına kaydedilemeyen dosyaların
-- Storage üzerinden temizlenmesini de destekler.

CREATE POLICY animal_storage_select_for_delete
ON storage.objects
FOR SELECT
TO authenticated
USING (
    bucket_id = 'animal-photos'

    AND storage.allow_only_operation(
        'storage.object.delete_many'
    )

    AND private.can_manage_animal_photo(name)
);


-- 5. Barınak yöneticisinin fotoğraf silmesi

CREATE POLICY animal_storage_delete_manager
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'animal-photos'

    AND private.can_manage_animal_photo(name)
);

COMMIT;
-- P-6.10 - Hayvan fotoğrafı yönetim fonksiyonları

BEGIN;

-- 6. Fotoğraf kaydı oluşturma

CREATE OR REPLACE FUNCTION public.add_animal_photo(
    p_animal_id UUID,
    p_photo_path TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    v_shelter_id UUID;
    v_photo_id UUID;
    v_is_primary BOOLEAN;
BEGIN
    SELECT a.shelter_id
    INTO v_shelter_id
    FROM public.animals a
    WHERE a.id = p_animal_id
      AND private.has_shelter_role(
          a.shelter_id,
          'shelter_manager'
      )
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Bu işlem için yetkiniz bulunmamaktadır.'
            USING ERRCODE = '42501';
    END IF;

    -- Dosya yolu ve hayvan eşleşmesi
    IF private.can_manage_animal_photo(
        p_photo_path
    ) IS NOT TRUE
    OR (storage.foldername(p_photo_path))[1]
        IS DISTINCT FROM v_shelter_id::TEXT
    OR (storage.foldername(p_photo_path))[2]
        IS DISTINCT FROM p_animal_id::TEXT
    THEN
        RAISE EXCEPTION 'Geçersiz fotoğraf yolu.'
            USING ERRCODE = '22023';
    END IF;

    -- Ana fotoğraf yoksa yeni fotoğrafı seç
    SELECT NOT EXISTS (
        SELECT 1
        FROM public.animal_photos
        WHERE animal_id = p_animal_id
          AND is_primary = TRUE
    )
    INTO v_is_primary;

    INSERT INTO public.animal_photos (
        animal_id,
        photo_path,
        is_primary
    )
    VALUES (
        p_animal_id,
        p_photo_path,
        v_is_primary
    )
    RETURNING id INTO v_photo_id;

    RETURN v_photo_id;
END;
$$;


-- 7. Ana fotoğraf değiştirme

CREATE OR REPLACE FUNCTION public.set_primary_animal_photo(
    p_animal_id UUID,
    p_photo_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
    -- Aynı hayvandaki eş zamanlı işlemleri sıraya al
    PERFORM 1
    FROM public.animals a
    WHERE a.id = p_animal_id
      AND private.has_shelter_role(
          a.shelter_id,
          'shelter_manager'
      )
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Bu işlem için yetkiniz bulunmamaktadır.'
            USING ERRCODE = '42501';
    END IF;

    -- Fotoğrafın ilgili hayvana ait olduğunu doğrula
    PERFORM 1
    FROM public.animal_photos
    WHERE id = p_photo_id
      AND animal_id = p_animal_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Fotoğraf bulunamadı.'
            USING ERRCODE = 'P0002';
    END IF;

    -- Önceki ana fotoğrafı kaldır
    UPDATE public.animal_photos
    SET is_primary = FALSE
    WHERE animal_id = p_animal_id
      AND is_primary = TRUE
      AND id <> p_photo_id;

    -- Yeni ana fotoğrafı belirle
    UPDATE public.animal_photos
    SET is_primary = TRUE
    WHERE id = p_photo_id
      AND animal_id = p_animal_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Ana fotoğraf güncellenemedi.';
    END IF;
END;
$$;


-- 8. Fotoğraf kaydını silme

CREATE OR REPLACE FUNCTION public.delete_animal_photo(
    p_animal_id UUID,
    p_photo_id UUID
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    v_photo_path TEXT;
    v_was_primary BOOLEAN;
    v_next_photo_id UUID;
    v_shelter_id UUID;
BEGIN
    SELECT a.shelter_id
    INTO v_shelter_id
    FROM public.animals a
    WHERE a.id = p_animal_id
      AND private.has_shelter_role(
          a.shelter_id,
          'shelter_manager'
      )
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Bu işlem için yetkiniz bulunmamaktadır.'
            USING ERRCODE = '42501';
    END IF;

    -- Silinecek fotoğrafı getir
    SELECT photo_path, is_primary
    INTO v_photo_path, v_was_primary
    FROM public.animal_photos
    WHERE id = p_photo_id
      AND animal_id = p_animal_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Fotoğraf bulunamadı.'
            USING ERRCODE = 'P0002';
    END IF;

    -- Dosyanın doğru hayvana ait olduğunu kontrol et
    IF private.can_manage_animal_photo(
        v_photo_path
    ) IS NOT TRUE
    OR (storage.foldername(v_photo_path))[1]
        IS DISTINCT FROM v_shelter_id::TEXT
    OR (storage.foldername(v_photo_path))[2]
        IS DISTINCT FROM p_animal_id::TEXT
    THEN
        RAISE EXCEPTION 'Geçersiz fotoğraf yolu.'
            USING ERRCODE = '22023';
    END IF;

    DELETE FROM public.animal_photos
    WHERE id = p_photo_id
      AND animal_id = p_animal_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Fotoğraf silinemedi.';
    END IF;

    -- Ana fotoğraf silindiyse yenisini belirle
    IF v_was_primary THEN

        SELECT id
        INTO v_next_photo_id
        FROM public.animal_photos
        WHERE animal_id = p_animal_id
        ORDER BY id
        LIMIT 1
        FOR UPDATE;

        IF v_next_photo_id IS NOT NULL THEN

            UPDATE public.animal_photos
            SET is_primary = TRUE
            WHERE id = v_next_photo_id
              AND animal_id = p_animal_id;

            IF NOT FOUND THEN
                RAISE EXCEPTION
                    'Yeni ana fotoğraf belirlenemedi.';
            END IF;

        END IF;

    END IF;

    -- Storage üzerinden silinecek dosyanın yolu
    RETURN v_photo_path;
END;
$$;


-- 9. Fonksiyon yetkilendirmeleri

REVOKE ALL ON FUNCTION
public.add_animal_photo(UUID, TEXT)
FROM PUBLIC, anon, service_role;

REVOKE ALL ON FUNCTION
public.set_primary_animal_photo(UUID, UUID)
FROM PUBLIC, anon, service_role;

REVOKE ALL ON FUNCTION
public.delete_animal_photo(UUID, UUID)
FROM PUBLIC, anon, service_role;


GRANT EXECUTE ON FUNCTION
public.add_animal_photo(UUID, TEXT)
TO authenticated;

GRANT EXECUTE ON FUNCTION
public.set_primary_animal_photo(UUID, UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION
public.delete_animal_photo(UUID, UUID)
TO authenticated;

COMMIT;