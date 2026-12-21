-- P-3.3 - Yeni kullanıcı için otomatik profil oluşturma

BEGIN;

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    default_role_id INTEGER;
BEGIN
    SELECT id INTO STRICT default_role_id
    FROM public.roles
    WHERE name = 'user';

    INSERT INTO public.profiles (
        id,
        role_id,
        full_name,
        phone,
        city
    )
    VALUES (
        NEW.id,
        default_role_id,
        NEW.raw_user_meta_data ->> 'full_name',
        NEW.raw_user_meta_data ->> 'phone',
        NEW.raw_user_meta_data ->> 'city'
    );

    RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.handle_new_user()
FROM PUBLIC, anon, authenticated;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();

COMMIT;
-- P-3.3 - Barınak kapasitesi kontrolü

BEGIN;

CREATE OR REPLACE FUNCTION public.check_shelter_capacity()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    target_shelter_id UUID;
    shelter_capacity INTEGER;
    animal_count INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'animals' THEN
        IF NEW.status = 'adopted' THEN
            RETURN NEW;
        END IF;

        target_shelter_id := NEW.shelter_id;
    ELSE
        target_shelter_id := NEW.id;
    END IF;

    -- Eş zamanlı işlemler için barınak kaydını kilitle
    SELECT capacity INTO STRICT shelter_capacity
    FROM public.shelters
    WHERE id = target_shelter_id
    FOR NO KEY UPDATE;

    -- Barınakta bulunan hayvanları say
    SELECT COUNT(*) INTO animal_count
    FROM public.animals
    WHERE shelter_id = target_shelter_id
      AND status IN ('available', 'under_treatment');

    IF animal_count > shelter_capacity THEN
        RAISE EXCEPTION 'Barınak kapasitesi aşılamaz.';
    END IF;

    RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.check_shelter_capacity()
FROM PUBLIC, anon, authenticated;

-- Hayvan eklendiğinde veya durumu değiştiğinde kontrol et
CREATE TRIGGER check_animal_capacity
AFTER INSERT OR UPDATE OF shelter_id, status
ON public.animals
FOR EACH ROW
EXECUTE FUNCTION public.check_shelter_capacity();

-- Barınak kapasitesi azaltıldığında kontrol et
CREATE TRIGGER check_capacity_update
AFTER UPDATE OF capacity
ON public.shelters
FOR EACH ROW
EXECUTE FUNCTION public.check_shelter_capacity();

COMMIT;
-- P-3.3 - Sahiplendirme başvurusunu onaylama

BEGIN;

CREATE OR REPLACE FUNCTION public.approve_adoption(
    p_application_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_manager_id UUID;
    v_animal_id UUID;
    v_shelter_id UUID;
    v_user_id UUID;
    v_animal_name TEXT;
    v_animal_status TEXT;
    v_application_status TEXT;
BEGIN
    -- Giriş yapan kullanıcıyı al
    v_manager_id := auth.uid();

    IF v_manager_id IS NULL THEN
        RAISE EXCEPTION 'Giriş yapmanız gerekiyor.';
    END IF;

    -- Başvurunun ait olduğu hayvanı bul
    SELECT animal_id INTO v_animal_id
    FROM public.adoption_applications
    WHERE id = p_application_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Başvuru bulunamadı.';
    END IF;

    -- Eş zamanlı onay işlemlerini engelle
    SELECT shelter_id, name, status
    INTO v_shelter_id, v_animal_name, v_animal_status
    FROM public.animals
    WHERE id = v_animal_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hayvan bulunamadı.';
    END IF;

    -- Yönetici yetkisini kontrol et
    IF NOT EXISTS (
        SELECT 1
        FROM public.shelter_members sm
        JOIN public.profiles p ON p.id = sm.user_id
        JOIN public.roles r ON r.id = p.role_id
        WHERE sm.user_id = v_manager_id
          AND sm.shelter_id = v_shelter_id
          AND r.name = 'shelter_manager'
    ) THEN
        RAISE EXCEPTION 'Bu işlem için yetkiniz yok.';
    END IF;

    IF v_animal_status <> 'available' THEN
        RAISE EXCEPTION 'Hayvan sahiplendirmeye uygun değil.';
    END IF;

    -- Başvuruyu kontrol et
    SELECT user_id, status
    INTO v_user_id, v_application_status
    FROM public.adoption_applications
    WHERE id = p_application_id
      AND animal_id = v_animal_id
    FOR UPDATE;

    IF NOT FOUND OR v_application_status <> 'pending' THEN
        RAISE EXCEPTION 'Bekleyen başvuru bulunamadı.';
    END IF;

    IF v_user_id = v_manager_id THEN
        RAISE EXCEPTION 'Kendi başvurunuzu onaylayamazsınız.';
    END IF;

    -- Başvuruyu onayla
    UPDATE public.adoption_applications
    SET status = 'approved',
        reviewed_at = now(),
        reviewed_by = v_manager_id
    WHERE id = p_application_id;

    -- Hayvanın durumunu güncelle
    UPDATE public.animals
    SET status = 'adopted'
    WHERE id = v_animal_id;

    -- Sahiplendirme kaydı oluştur
    INSERT INTO public.adoptions (
        application_id,
        animal_id,
        adoption_date
    )
    VALUES (
        p_application_id,
        v_animal_id,
        CURRENT_DATE
    );

    -- Onaylanan kullanıcıya bildirim oluştur
    INSERT INTO public.notifications (
        user_id, title, message
    )
    VALUES (
        v_user_id,
        'Başvurunuz onaylandı',
        v_animal_name ||
        ' için sahiplendirme başvurunuz onaylandı.'
    );

    -- Diğer bekleyen başvuruları reddet
    -- ve ilgili kullanıcılara bildirim oluştur
    WITH rejected_applications AS (
        UPDATE public.adoption_applications
        SET status = 'rejected',
            reviewed_at = now(),
            reviewed_by = v_manager_id
        WHERE animal_id = v_animal_id
          AND status = 'pending'
          AND id <> p_application_id
        RETURNING user_id
    )
    INSERT INTO public.notifications (
        user_id, title, message
    )
    SELECT
        user_id,
        'Başvurunuz sonuçlandı',
        v_animal_name ||
        ' başka bir kullanıcıya sahiplendirildi.'
    FROM rejected_applications;

END;
$$;

REVOKE EXECUTE ON FUNCTION public.approve_adoption(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.approve_adoption(UUID)
TO authenticated;

COMMIT;
-- P-3.3 - Sahiplendirme başvurusu uygunluk kontrolü

BEGIN;

CREATE OR REPLACE FUNCTION public.check_adoption_application()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_animal_status TEXT;
BEGIN
    SELECT status INTO v_animal_status
    FROM public.animals
    WHERE id = NEW.animal_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hayvan bulunamadı.';
    END IF;

    IF v_animal_status <> 'available' THEN
        RAISE EXCEPTION
            'Bu hayvan için sahiplendirme başvurusu yapılamaz.';
    END IF;

    IF NEW.status <> 'pending'
       OR NEW.reviewed_at IS NOT NULL
       OR NEW.reviewed_by IS NOT NULL THEN
        RAISE EXCEPTION
            'Başvuru beklemede durumunda oluşturulmalıdır.';
    END IF;

    RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.check_adoption_application()
FROM PUBLIC, anon, authenticated;

CREATE TRIGGER check_adoption_application_trigger
BEFORE INSERT ON public.adoption_applications
FOR EACH ROW
EXECUTE FUNCTION public.check_adoption_application();

COMMIT;
-- P-3.3 - Sahiplendirme başvurusunu reddetme

BEGIN;

CREATE OR REPLACE FUNCTION public.reject_adoption(
    p_application_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_manager_id UUID;
    v_user_id UUID;
    v_animal_id UUID;
    v_shelter_id UUID;
    v_animal_name TEXT;
    v_application_status TEXT;
BEGIN
    v_manager_id := auth.uid();

    IF v_manager_id IS NULL THEN
        RAISE EXCEPTION 'Giriş yapmanız gerekiyor.';
    END IF;

    SELECT animal_id INTO v_animal_id
    FROM public.adoption_applications
    WHERE id = p_application_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Başvuru bulunamadı.';
    END IF;

    -- Hayvanın barınak bilgilerini al
    SELECT shelter_id, name
    INTO v_shelter_id, v_animal_name
    FROM public.animals
    WHERE id = v_animal_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hayvan bulunamadı.';
    END IF;

    -- Yönetici yetkisini kontrol et
    IF NOT EXISTS (
        SELECT 1
        FROM public.shelter_members sm
        JOIN public.profiles p ON p.id = sm.user_id
        JOIN public.roles r ON r.id = p.role_id
        WHERE sm.user_id = v_manager_id
          AND sm.shelter_id = v_shelter_id
          AND r.name = 'shelter_manager'
    ) THEN
        RAISE EXCEPTION 'Bu işlem için yetkiniz yok.';
    END IF;

    -- Başvuru bilgilerini al
    SELECT user_id, status
    INTO v_user_id, v_application_status
    FROM public.adoption_applications
    WHERE id = p_application_id
      AND animal_id = v_animal_id
    FOR UPDATE;

    IF NOT FOUND OR v_application_status <> 'pending' THEN
        RAISE EXCEPTION 'Bekleyen başvuru bulunamadı.';
    END IF;

    IF v_user_id = v_manager_id THEN
        RAISE EXCEPTION 'Kendi başvurunuzu değerlendiremezsiniz.';
    END IF;

    -- Başvuruyu reddet
    UPDATE public.adoption_applications
    SET status = 'rejected',
        reviewed_at = now(),
        reviewed_by = v_manager_id
    WHERE id = p_application_id;

    -- Kullanıcıya bildirim oluştur
    INSERT INTO public.notifications (
        user_id, title, message
    )
    VALUES (
        v_user_id,
        'Başvurunuz reddedildi',
        v_animal_name ||
        ' için yaptığınız sahiplendirme başvurusu reddedildi.'
    );

END;
$$;

REVOKE EXECUTE ON FUNCTION public.reject_adoption(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.reject_adoption(UUID)
TO authenticated;

COMMIT;
-- P-3.3 - Gönüllünün görev üstlenmesi

BEGIN;

CREATE OR REPLACE FUNCTION public.claim_task(
    p_task_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
BEGIN
    -- Giriş yapan kullanıcıyı al
    v_user_id := auth.uid();

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Giriş yapmanız gerekiyor.';
    END IF;

    -- Görevi uygun olan gönüllüye ata
    UPDATE public.tasks t
    SET assigned_to = v_user_id,
        status = 'assigned'
    WHERE t.id = p_task_id
      AND t.status = 'available'
      AND t.assigned_to IS NULL
      AND t.completed_at IS NULL
      AND EXISTS (
          SELECT 1
          FROM public.shelter_members sm
          JOIN public.profiles p ON p.id = sm.user_id
          JOIN public.roles r ON r.id = p.role_id
          WHERE sm.user_id = v_user_id
            AND sm.shelter_id = t.shelter_id
            AND r.name = 'volunteer'
      );

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Görev uygun değil veya yetkiniz yok.';
    END IF;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.claim_task(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.claim_task(UUID)
TO authenticated;

COMMIT;
-- P-3.3 - Gönüllünün görevi tamamlaması

BEGIN;

CREATE OR REPLACE FUNCTION public.complete_task(
    p_task_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
BEGIN
    v_user_id := auth.uid();

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Giriş yapmanız gerekiyor.';
    END IF;

    -- Gönüllünün kendi görevini tamamlaması
    UPDATE public.tasks t
    SET status = 'completed',
        completed_at = now()
    WHERE t.id = p_task_id
      AND t.assigned_to = v_user_id
      AND t.status = 'assigned'
      AND t.completed_at IS NULL
      AND EXISTS (
          SELECT 1
          FROM public.shelter_members sm
          JOIN public.profiles p ON p.id = sm.user_id
          JOIN public.roles r ON r.id = p.role_id
          WHERE sm.user_id = v_user_id
            AND sm.shelter_id = t.shelter_id
            AND r.name = 'volunteer'
      );

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Görev tamamlanamaz veya yetkiniz yok.';
    END IF;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.complete_task(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.complete_task(UUID)
TO authenticated;

COMMIT;