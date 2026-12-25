-- P-6.11 - Hayvan silme ve veri bütünlüğü

BEGIN;

-- Yöneticiye sağlık kayıtlarının içeriğini göstermeden
-- ilişkili kayıtların varlığını kontrol eder.

CREATE OR REPLACE FUNCTION private.has_animal_history(
    p_animal_id UUID
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = p_animal_id
          AND private.has_shelter_role(
              a.shelter_id,
              'shelter_manager'
          )
    ) THEN
        RAISE EXCEPTION 'ANIMAL_DELETE_UNAUTHORIZED';
    END IF;

    RETURN
        EXISTS (
            SELECT 1
            FROM public.adoption_applications
            WHERE animal_id = p_animal_id
        )
        OR EXISTS (
            SELECT 1
            FROM public.adoptions
            WHERE animal_id = p_animal_id
        )
        OR EXISTS (
            SELECT 1
            FROM public.health_records
            WHERE animal_id = p_animal_id
        )
        OR EXISTS (
            SELECT 1
            FROM public.vaccination_records
            WHERE animal_id = p_animal_id
        )
        OR EXISTS (
            SELECT 1
            FROM public.tasks
            WHERE animal_id = p_animal_id
        );
END;
$$;

REVOKE ALL ON FUNCTION
private.has_animal_history(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION
private.has_animal_history(UUID)
TO authenticated;


-- Hayvan silme ön kontrolü

CREATE OR REPLACE FUNCTION public.check_animal_deletion(
    p_animal_id UUID
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    v_shelter_id UUID;
    v_status TEXT;
BEGIN
    IF auth.uid() IS NULL THEN
        RETURN 'unauthorized';
    END IF;

    SELECT a.shelter_id, a.status
    INTO v_shelter_id, v_status
    FROM public.animals a
    WHERE a.id = p_animal_id;

    IF NOT FOUND THEN
        RETURN 'not_found';
    END IF;

    IF private.has_shelter_role(
        v_shelter_id,
        'shelter_manager'
    ) IS NOT TRUE THEN
        RETURN 'unauthorized';
    END IF;

    IF v_status = 'adopted' THEN
        RETURN 'adopted';
    END IF;

    IF private.has_animal_history(p_animal_id) THEN
        RETURN 'has_history';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.animal_photos
        WHERE animal_id = p_animal_id
    ) THEN
        RETURN 'has_photos';
    END IF;

    RETURN 'allowed';
END;
$$;

REVOKE ALL ON FUNCTION
public.check_animal_deletion(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION
public.check_animal_deletion(UUID)
TO authenticated;


-- Hayvan silme yetkisi

GRANT DELETE ON public.animals
TO authenticated;

DROP POLICY IF EXISTS animals_delete_manager
ON public.animals;

CREATE POLICY animals_delete_manager
ON public.animals
FOR DELETE
TO authenticated
USING (
    private.has_shelter_role(
        shelter_id,
        'shelter_manager'
    )
);


-- Doğrudan silme işlemlerinde de kuralları korur.

CREATE OR REPLACE FUNCTION private.validate_animal_deletion()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
    IF auth.uid() IS NULL OR
       private.has_shelter_role(
           OLD.shelter_id,
           'shelter_manager'
       ) IS NOT TRUE THEN
        RAISE EXCEPTION 'ANIMAL_DELETE_UNAUTHORIZED';
    END IF;

    IF OLD.status = 'adopted' THEN
        RAISE EXCEPTION 'ANIMAL_ALREADY_ADOPTED';
    END IF;

    IF private.has_animal_history(OLD.id) THEN
        RAISE EXCEPTION 'ANIMAL_HAS_HISTORY';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.animal_photos
        WHERE animal_id = OLD.id
    ) THEN
        RAISE EXCEPTION 'ANIMAL_HAS_PHOTOS';
    END IF;

    RETURN OLD;
END;
$$;

REVOKE ALL ON FUNCTION
private.validate_animal_deletion()
FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_validate_animal_deletion
ON public.animals;

CREATE TRIGGER trg_validate_animal_deletion
BEFORE DELETE ON public.animals
FOR EACH ROW
EXECUTE FUNCTION private.validate_animal_deletion();


-- Hayvan silme işlemi

CREATE OR REPLACE FUNCTION public.delete_animal(
    p_animal_id UUID
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    v_result TEXT;
    v_deleted_count INTEGER;
BEGIN
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'ANIMAL_DELETE_UNAUTHORIZED';
    END IF;

    v_result := public.check_animal_deletion(p_animal_id);

    IF v_result = 'not_found' THEN
        RAISE EXCEPTION 'ANIMAL_NOT_FOUND';
    END IF;

    IF v_result = 'unauthorized' THEN
        RAISE EXCEPTION 'ANIMAL_DELETE_UNAUTHORIZED';
    END IF;

    -- Eş zamanlı değişikliklere karşı kaydı kilitle.

    PERFORM 1
    FROM public.animals
    WHERE id = p_animal_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'ANIMAL_NOT_FOUND';
    END IF;

    -- Kilit alındıktan sonra kontrolleri tekrarla.

    v_result := public.check_animal_deletion(p_animal_id);

    CASE v_result
        WHEN 'allowed' THEN
            NULL;

        WHEN 'adopted' THEN
            RAISE EXCEPTION 'ANIMAL_ALREADY_ADOPTED';

        WHEN 'has_history' THEN
            RAISE EXCEPTION 'ANIMAL_HAS_HISTORY';

        WHEN 'has_photos' THEN
            RAISE EXCEPTION 'ANIMAL_HAS_PHOTOS';

        WHEN 'not_found' THEN
            RAISE EXCEPTION 'ANIMAL_NOT_FOUND';

        ELSE
            RAISE EXCEPTION 'ANIMAL_DELETE_UNAUTHORIZED';
    END CASE;

    DELETE FROM public.animals
    WHERE id = p_animal_id;

    GET DIAGNOSTICS v_deleted_count = ROW_COUNT;

    IF v_deleted_count <> 1 THEN
        RAISE EXCEPTION 'ANIMAL_DELETE_FAILED';
    END IF;

    RETURN TRUE;

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'ANIMAL_HAS_HISTORY';
END;
$$;

REVOKE ALL ON FUNCTION
public.delete_animal(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION
public.delete_animal(UUID)
TO authenticated;

COMMIT;