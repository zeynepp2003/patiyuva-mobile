-- P-6.12 - Hayvan yönetimi yetkilendirme testleri
-- Yalnızca bağımsız test ortamında çalıştırılmalıdır.
-- Test sonunda değişiklikler geri alınır.

BEGIN;

-- Test hesaplarını ve barınakları belirle.

DO $$
DECLARE
    v_user UUID;
    v_manager UUID;
    v_volunteer UUID;
    v_veterinarian UUID;
    v_shelter UUID;
    v_other_animal UUID;
    v_animal UUID;
BEGIN
    SELECT p.id INTO v_user
    FROM public.profiles p
    JOIN public.roles r ON r.id = p.role_id
    WHERE r.name = 'user'
    LIMIT 1;

    SELECT p.id, sm.shelter_id
    INTO v_manager, v_shelter
    FROM public.profiles p
    JOIN public.roles r ON r.id = p.role_id
    JOIN public.shelter_members sm ON sm.user_id = p.id
    WHERE r.name = 'shelter_manager'
    LIMIT 1;

    SELECT p.id INTO v_volunteer
    FROM public.profiles p
    JOIN public.roles r ON r.id = p.role_id
    JOIN public.shelter_members sm ON sm.user_id = p.id
    WHERE r.name = 'volunteer'
      AND sm.shelter_id = v_shelter
    LIMIT 1;

    SELECT p.id INTO v_veterinarian
    FROM public.profiles p
    JOIN public.roles r ON r.id = p.role_id
    JOIN public.shelter_members sm ON sm.user_id = p.id
    WHERE r.name = 'veterinarian'
      AND sm.shelter_id = v_shelter
    LIMIT 1;

    SELECT a.id INTO v_animal
    FROM public.animals a
    WHERE a.shelter_id = v_shelter
      AND a.status = 'available'
    LIMIT 1;

    SELECT a.id INTO v_other_animal
    FROM public.animals a
    WHERE a.status = 'available'
      AND NOT EXISTS (
          SELECT 1
          FROM public.shelter_members sm
          WHERE sm.user_id = v_manager
            AND sm.shelter_id = a.shelter_id
      )
    LIMIT 1;

    IF v_user IS NULL
       OR v_manager IS NULL
       OR v_volunteer IS NULL
       OR v_veterinarian IS NULL
       OR v_shelter IS NULL
       OR v_animal IS NULL
       OR v_other_animal IS NULL THEN

        RAISE EXCEPTION
            'Test ortamında gerekli hesaplar veya kayıtlar eksik.';
    END IF;

    PERFORM set_config('test.user_id', v_user::TEXT, TRUE);
    PERFORM set_config('test.manager_id', v_manager::TEXT, TRUE);
    PERFORM set_config('test.volunteer_id', v_volunteer::TEXT, TRUE);
    PERFORM set_config('test.vet_id', v_veterinarian::TEXT, TRUE);
    PERFORM set_config('test.shelter_id', v_shelter::TEXT, TRUE);
    PERFORM set_config('test.animal_id', v_animal::TEXT, TRUE);
    PERFORM set_config(
        'test.other_animal_id',
        v_other_animal::TEXT,
        TRUE
    );
END;
$$;

-- Kullanıcı işlemlerini authenticated rolüyle gerçekleştir.

SET LOCAL ROLE authenticated;

-- TEST 1 - Standart kullanıcı hayvan ekleyemez.

DO $$
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub',
        current_setting('test.user_id'),
        TRUE
    );

    BEGIN
        PERFORM public.create_animal_with_needs(
            current_setting('test.shelter_id')::UUID,
            1,
            NULL,
            'Yetki Testi',
            NULL,
            'female',
            NULL,
            TRUE,
            FALSE,
            TRUE,
            TRUE,
            30,
            FALSE
        );

        RAISE EXCEPTION
            'BAŞARISIZ: Standart kullanıcı hayvan ekledi.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE
                'BAŞARILI: Standart kullanıcı ekleme işlemi engellendi.';
    END;
END;
$$;

-- TEST 2 - Gönüllü hayvan silemez.

DO $$
DECLARE
    v_count INTEGER;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub',
        current_setting('test.volunteer_id'),
        TRUE
    );

    DELETE FROM public.animals
    WHERE id = current_setting('test.animal_id')::UUID;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 0 THEN
        RAISE EXCEPTION
            'BAŞARISIZ: Gönüllü hayvan silebildi.';
    END IF;

    RAISE NOTICE
        'BAŞARILI: Gönüllü silme işlemi engellendi.';
END;
$$;

-- TEST 3 - Veteriner yönetici yetkisi kazanamaz.

DO $$
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub',
        current_setting('test.vet_id'),
        TRUE
    );

    IF private.has_shelter_role(
        current_setting('test.shelter_id')::UUID,
        'shelter_manager'
    ) THEN
        RAISE EXCEPTION
            'BAŞARISIZ: Veteriner yönetici yetkisi aldı.';
    END IF;

    RAISE NOTICE
        'BAŞARILI: Veteriner yönetici yetkisine sahip değil.';
END;
$$;

-- TEST 4 - Yönetici başka barınağın hayvanını değiştiremez.

DO $$
DECLARE
    v_count INTEGER;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub',
        current_setting('test.manager_id'),
        TRUE
    );

    UPDATE public.animals
    SET name = 'Yetkisiz Güncelleme'
    WHERE id = current_setting('test.other_animal_id')::UUID;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 0 THEN
        RAISE EXCEPTION
            'BAŞARISIZ: Başka barınağın kaydı değiştirildi.';
    END IF;

    RAISE NOTICE
        'BAŞARILI: Başka barınağın kaydı korundu.';
END;
$$;

-- TEST 5 - Standart kullanıcı fotoğraf kaydı ekleyemez.

DO $$
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub',
        current_setting('test.user_id'),
        TRUE
    );

    BEGIN
        INSERT INTO public.animal_photos (
            animal_id,
            photo_path,
            is_primary
        )
        VALUES (
            current_setting('test.animal_id')::UUID,
            'test/' || gen_random_uuid()::TEXT || '.jpg',
            FALSE
        );

        RAISE EXCEPTION
            'BAŞARISIZ: Yetkisiz fotoğraf kaydı oluşturuldu.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE
                'BAŞARILI: Yetkisiz fotoğraf kaydı engellendi.';
    END;
END;
$$;

-- TEST 6 - Yetkili yönetici kendi barınağını yönetebilir.

DO $$
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub',
        current_setting('test.manager_id'),
        TRUE
    );

    IF private.has_shelter_role(
        current_setting('test.shelter_id')::UUID,
        'shelter_manager'
    ) IS NOT TRUE THEN
        RAISE EXCEPTION
            'BAŞARISIZ: Yönetici kendi barınağına erişemedi.';
    END IF;

    RAISE NOTICE
        'BAŞARILI: Yönetici kendi barınağına yetkilidir.';
END;
$$;

-- Test değişikliklerini geri al.

ROLLBACK;