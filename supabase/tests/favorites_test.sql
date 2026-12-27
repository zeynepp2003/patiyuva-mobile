-- P-7.6 - Favoriler veritabanı ve yetkilendirme testleri
-- Yalnızca bağımsız test ortamında çalıştırılmalıdır.
-- Test verileri işlem sonunda geri alınır.

BEGIN;

-- Test verilerinin hazırlanması

DO $$
DECLARE
    v_user1 UUID := gen_random_uuid();
    v_user2 UUID := gen_random_uuid();
    v_manager UUID := gen_random_uuid();
    v_shelter UUID := gen_random_uuid();
    v_animal UUID := gen_random_uuid();
    v_adopted UUID := gen_random_uuid();
    v_treatment UUID := gen_random_uuid();
    v_type INTEGER;
BEGIN
    SELECT id INTO STRICT v_type
    FROM public.animal_types
    WHERE name = 'Kedi';

    INSERT INTO auth.users (
        id,
        raw_user_meta_data
    )
    VALUES
    (
        v_user1,
        '{"full_name":"Test Kullanıcı 1",
          "phone":"05000000001",
          "city":"Gaziantep"}'::JSONB
    ),
    (
        v_user2,
        '{"full_name":"Test Kullanıcı 2",
          "phone":"05000000002",
          "city":"Gaziantep"}'::JSONB
    ),
    (
        v_manager,
        '{"full_name":"Test Yönetici",
          "phone":"05000000003",
          "city":"Gaziantep"}'::JSONB
    );

    UPDATE public.profiles
    SET role_id = (
        SELECT id
        FROM public.roles
        WHERE name = 'shelter_manager'
    )
    WHERE id = v_manager;

    INSERT INTO public.shelters (
        id, name, city, address, phone, capacity
    )
    VALUES (
        v_shelter,
        'Favoriler Test Barınağı',
        'Gaziantep',
        'Test adresi',
        '03420000000',
        100
    );

    INSERT INTO public.shelter_members (
        shelter_id, user_id
    )
    VALUES (v_shelter, v_manager);

    INSERT INTO public.animals (
        id, shelter_id, animal_type_id,
        name, gender, status
    )
    VALUES
        (v_animal, v_shelter, v_type,
         'Pamuk', 'female', 'available'),

        (v_adopted, v_shelter, v_type,
         'Luna', 'female', 'adopted'),

        (v_treatment, v_shelter, v_type,
         'Boncuk', 'male', 'under_treatment');

    PERFORM set_config('test.user1', v_user1::TEXT, TRUE);
    PERFORM set_config('test.user2', v_user2::TEXT, TRUE);
    PERFORM set_config('test.manager', v_manager::TEXT, TRUE);
    PERFORM set_config('test.animal', v_animal::TEXT, TRUE);
    PERFORM set_config('test.adopted', v_adopted::TEXT, TRUE);
    PERFORM set_config('test.treatment', v_treatment::TEXT, TRUE);

    RAISE NOTICE 'Test verileri hazırlandı.';
END;
$$;

-- Standart kullanıcı yetkileri

SET LOCAL ROLE authenticated;

-- TEST 1 - Geçerli favori ekleme
-- TEST 2 - Kendi favorilerini listeleme
-- TEST 3 - Tekrarlanan favori kaydı

DO $$
DECLARE
    v_user UUID := current_setting('test.user1')::UUID;
    v_animal UUID := current_setting('test.animal')::UUID;
    v_count INTEGER;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub', v_user::TEXT, TRUE
    );

    IF auth.uid() IS DISTINCT FROM v_user THEN
        RAISE EXCEPTION 'Test kullanıcı kimliği doğrulanamadı.';
    END IF;

    INSERT INTO public.favorites (user_id, animal_id)
    VALUES (v_user, v_animal);

    RAISE NOTICE 'TEST 1 BAŞARILI - Favori eklendi.';

    SELECT COUNT(*) INTO v_count
    FROM public.favorites
    WHERE user_id = v_user
      AND animal_id = v_animal;

    IF v_count <> 1 THEN
        RAISE EXCEPTION 'TEST 2 BAŞARISIZ';
    END IF;

    RAISE NOTICE 'TEST 2 BAŞARILI - Favori listelendi.';

    BEGIN
        INSERT INTO public.favorites (user_id, animal_id)
        VALUES (v_user, v_animal);

        RAISE EXCEPTION 'TEST 3 BAŞARISIZ';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE
                'TEST 3 BAŞARILI - Tekrarlanan kayıt engellendi.';
    END;
END;
$$;

-- TEST 4 - Başka kullanıcının favorisini okuyamama
-- TEST 5 - Başka kullanıcının favorisini silememe
-- TEST 6 - İki kullanıcının aynı hayvanı ekleyebilmesi

DO $$
DECLARE
    v_user1 UUID := current_setting('test.user1')::UUID;
    v_user2 UUID := current_setting('test.user2')::UUID;
    v_animal UUID := current_setting('test.animal')::UUID;
    v_count INTEGER;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub', v_user2::TEXT, TRUE
    );

    SELECT COUNT(*) INTO v_count
    FROM public.favorites
    WHERE user_id = v_user1;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'TEST 4 BAŞARISIZ';
    END IF;

    RAISE NOTICE
        'TEST 4 BAŞARILI - Başkasının favorisi okunamadı.';

    DELETE FROM public.favorites
    WHERE user_id = v_user1
      AND animal_id = v_animal;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'TEST 5 BAŞARISIZ';
    END IF;

    RAISE NOTICE
        'TEST 5 BAŞARILI - Yetkisiz silme engellendi.';

    INSERT INTO public.favorites (user_id, animal_id)
    VALUES (v_user2, v_animal);

    IF NOT EXISTS (
        SELECT 1 FROM public.favorites
        WHERE user_id = v_user2
          AND animal_id = v_animal
    ) THEN
        RAISE EXCEPTION 'TEST 6 BAŞARISIZ';
    END IF;

    RAISE NOTICE
        'TEST 6 BAŞARILI - İkinci kullanıcı favori ekledi.';
END;
$$;

-- TEST 7 - Favorilerden çıkarma
-- TEST 8 - Başka kullanıcı adına favori ekleyememe

DO $$
DECLARE
    v_user1 UUID := current_setting('test.user1')::UUID;
    v_user2 UUID := current_setting('test.user2')::UUID;
    v_animal UUID := current_setting('test.animal')::UUID;
    v_count INTEGER;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub', v_user2::TEXT, TRUE
    );

    DELETE FROM public.favorites
    WHERE user_id = v_user2
      AND animal_id = v_animal;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 1 THEN
        RAISE EXCEPTION 'TEST 7 BAŞARISIZ';
    END IF;

    RAISE NOTICE 'TEST 7 BAŞARILI - Favori kaldırıldı.';

    PERFORM set_config(
        'request.jwt.claim.sub', v_user1::TEXT, TRUE
    );

    BEGIN
        INSERT INTO public.favorites (user_id, animal_id)
        VALUES (v_user2, v_animal);

        RAISE EXCEPTION 'TEST 8 BAŞARISIZ';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE
                'TEST 8 BAŞARILI - Yetkisiz ekleme engellendi.';
    END;
END;
$$;

-- TEST 9 - Sahiplendirilmiş hayvan eklenemez
-- TEST 10 - Tedavi altındaki hayvan eklenemez

DO $$
DECLARE
    v_user UUID := current_setting('test.user1')::UUID;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub', v_user::TEXT, TRUE
    );

    BEGIN
        INSERT INTO public.favorites (user_id, animal_id)
        VALUES (
            v_user,
            current_setting('test.adopted')::UUID
        );

        RAISE EXCEPTION 'TEST 9 BAŞARISIZ';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE
                'TEST 9 BAŞARILI - Sahiplendirilmiş hayvan engellendi.';
    END;

    BEGIN
        INSERT INTO public.favorites (user_id, animal_id)
        VALUES (
            v_user,
            current_setting('test.treatment')::UUID
        );

        RAISE EXCEPTION 'TEST 10 BAŞARISIZ';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE
                'TEST 10 BAŞARILI - Tedavideki hayvan engellendi.';
    END;
END;
$$;

-- Hayvanın sonradan sahiplendirilmesini simüle et.

RESET ROLE;

UPDATE public.animals
SET status = 'adopted'
WHERE id = current_setting('test.animal')::UUID;

SET LOCAL ROLE authenticated;

-- TEST 11 - Önceden eklenen favori korunur
-- TEST 12 - Favorisinde olmayan kullanıcı hayvanı göremez

DO $$
DECLARE
    v_user1 UUID := current_setting('test.user1')::UUID;
    v_user2 UUID := current_setting('test.user2')::UUID;
    v_animal UUID := current_setting('test.animal')::UUID;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub', v_user1::TEXT, TRUE
    );

    IF NOT EXISTS (
        SELECT 1
        FROM public.favorites f
        JOIN public.animals a ON a.id = f.animal_id
        WHERE f.user_id = v_user1
          AND a.id = v_animal
          AND a.status = 'adopted'
    ) THEN
        RAISE EXCEPTION 'TEST 11 BAŞARISIZ';
    END IF;

    RAISE NOTICE
        'TEST 11 BAŞARILI - Sahiplendirilen favori korundu.';

    PERFORM set_config(
        'request.jwt.claim.sub', v_user2::TEXT, TRUE
    );

    IF EXISTS (
        SELECT 1 FROM public.animals
        WHERE id = v_animal
    ) THEN
        RAISE EXCEPTION 'TEST 12 BAŞARISIZ';
    END IF;

    RAISE NOTICE
        'TEST 12 BAŞARILI - Hayvan erişimi sınırlandırıldı.';
END;
$$;

-- TEST 13 - Oturumsuz kullanıcı favorileri okuyamaz.

RESET ROLE;

SET LOCAL ROLE anon;

DO $$
BEGIN
    PERFORM set_config('request.jwt.claim.sub', '', TRUE);

    BEGIN
        IF EXISTS (
            SELECT 1 FROM public.favorites
        ) THEN
            RAISE EXCEPTION 'TEST 13 BAŞARISIZ';
        END IF;

        RAISE NOTICE
            'TEST 13 BAŞARILI - Oturumsuz erişim engellendi.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE
                'TEST 13 BAŞARILI - Oturumsuz erişim engellendi.';
    END;
END;
$$;

-- TEST 14 - Hayvan silindiğinde ilişkili favori kaldırılır.

RESET ROLE;

UPDATE public.animals
SET status = 'available'
WHERE id = current_setting('test.animal')::UUID;

SET LOCAL ROLE authenticated;

DO $$
DECLARE
    v_manager UUID := current_setting('test.manager')::UUID;
    v_animal UUID := current_setting('test.animal')::UUID;
BEGIN
    PERFORM set_config(
        'request.jwt.claim.sub', v_manager::TEXT, TRUE
    );

    IF public.delete_animal(v_animal) IS DISTINCT FROM TRUE THEN
        RAISE EXCEPTION 'TEST 14 BAŞARISIZ - Hayvan silinemedi.';
    END IF;
END;
$$;

RESET ROLE;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM public.animals
        WHERE id = current_setting('test.animal')::UUID
    ) OR EXISTS (
        SELECT 1 FROM public.favorites
        WHERE animal_id = current_setting('test.animal')::UUID
    ) THEN
        RAISE EXCEPTION 'TEST 14 BAŞARISIZ';
    END IF;

    RAISE NOTICE
        'TEST 14 BAŞARILI - İlişkili favori silindi.';
END;
$$;

-- Test verilerinin tamamını geri al.

ROLLBACK;
