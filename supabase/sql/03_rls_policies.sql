-- P-3.4 - Kullanıcı ve rol yetkilendirmeleri

BEGIN;

-- Mevcut tablo izinlerini kaldır
REVOKE ALL ON public.roles
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.profiles
FROM PUBLIC, anon, authenticated;

-- Giriş yapan kullanıcılar rolleri okuyabilir
GRANT SELECT ON public.roles TO authenticated;

CREATE POLICY roles_select
ON public.roles
FOR SELECT
TO authenticated
USING (true);

-- Kullanıcı kendi profilini görüntüleyebilir
GRANT SELECT ON public.profiles TO authenticated;

CREATE POLICY profiles_select_own
ON public.profiles
FOR SELECT
TO authenticated
USING (id = (SELECT auth.uid()));

-- Kullanıcı yalnızca belirli bilgilerini güncelleyebilir
GRANT UPDATE (
    full_name,
    phone,
    city,
    avatar_url
)
ON public.profiles TO authenticated;

CREATE POLICY profiles_update_own
ON public.profiles
FOR UPDATE
TO authenticated
USING (id = (SELECT auth.uid()))
WITH CHECK (id = (SELECT auth.uid()));

COMMIT;
-- P-3.4 - Yetki kontrolü yardımcı fonksiyonları

BEGIN;

CREATE SCHEMA IF NOT EXISTS private;

REVOKE ALL ON SCHEMA private FROM PUBLIC;
GRANT USAGE ON SCHEMA private TO authenticated;

-- Kullanıcının ilgili barınağa üyeliğini kontrol et
CREATE OR REPLACE FUNCTION private.is_shelter_member(
    p_shelter_id UUID
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.shelter_members sm
        WHERE sm.shelter_id = p_shelter_id
          AND sm.user_id = auth.uid()
    );
$$;

-- Kullanıcının ilgili barınaktaki rolünü kontrol et
CREATE OR REPLACE FUNCTION private.has_shelter_role(
    p_shelter_id UUID,
    p_role_name TEXT
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.shelter_members sm
        JOIN public.profiles p ON p.id = sm.user_id
        JOIN public.roles r ON r.id = p.role_id
        WHERE sm.shelter_id = p_shelter_id
          AND sm.user_id = auth.uid()
          AND r.name = p_role_name
    );
$$;

REVOKE EXECUTE ON FUNCTION
private.is_shelter_member(UUID)
FROM PUBLIC, anon;

REVOKE EXECUTE ON FUNCTION
private.has_shelter_role(UUID, TEXT)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION
private.is_shelter_member(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION
private.has_shelter_role(UUID, TEXT)
TO authenticated;

COMMIT;
-- P-3.4 - Barınak yetkilendirmeleri

BEGIN;

REVOKE ALL ON public.shelters
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.shelter_members
FROM PUBLIC, anon, authenticated;

-- Giriş yapan kullanıcılar barınakları görebilir
GRANT SELECT ON public.shelters TO authenticated;

CREATE POLICY shelters_select
ON public.shelters
FOR SELECT
TO authenticated
USING (true);

-- Yönetici kendi barınağını güncelleyebilir
GRANT UPDATE (
    name,
    city,
    address,
    phone,
    capacity
)
ON public.shelters TO authenticated;

CREATE POLICY shelters_update_manager
ON public.shelters
FOR UPDATE
TO authenticated
USING (
    private.has_shelter_role(id, 'shelter_manager')
)
WITH CHECK (
    private.has_shelter_role(id, 'shelter_manager')
);

-- Barınak üyelerini görüntüleme
GRANT SELECT ON public.shelter_members
TO authenticated;

CREATE POLICY shelter_members_select
ON public.shelter_members
FOR SELECT
TO authenticated
USING (
    user_id = (SELECT auth.uid())
    OR private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
);

COMMIT;
-- P-3.4 - Hayvan yönetimi yetkilendirmeleri

BEGIN;

REVOKE ALL ON public.animal_types
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.breeds
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.animals
FROM PUBLIC, anon, authenticated;

-- Hayvan türlerini görüntüleme
GRANT SELECT ON public.animal_types
TO authenticated;

CREATE POLICY animal_types_select
ON public.animal_types
FOR SELECT
TO authenticated
USING (true);

-- Hayvan ırklarını görüntüleme
GRANT SELECT ON public.breeds
TO authenticated;

CREATE POLICY breeds_select
ON public.breeds
FOR SELECT
TO authenticated
USING (true);

-- Hayvanları görüntüleme
GRANT SELECT ON public.animals
TO authenticated;

CREATE POLICY animals_select
ON public.animals
FOR SELECT
TO authenticated
USING (
    status = 'available'
    OR private.is_shelter_member(shelter_id)
);

-- Barınak yöneticisinin hayvan eklemesi
GRANT INSERT (
    shelter_id,
    animal_type_id,
    breed_id,
    name,
    birth_date,
    gender,
    description
)
ON public.animals TO authenticated;

CREATE POLICY animals_insert_manager
ON public.animals
FOR INSERT
TO authenticated
WITH CHECK (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
    AND status = 'available'
);

-- Barınak yöneticisinin hayvan bilgilerini güncellemesi
GRANT UPDATE (
    animal_type_id,
    breed_id,
    name,
    birth_date,
    gender,
    description
)
ON public.animals TO authenticated;

CREATE POLICY animals_update_manager
ON public.animals
FOR UPDATE
TO authenticated
USING (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
)
WITH CHECK (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
);

COMMIT;
-- P-3.4 - Hayvan fotoğrafları ve favoriler

BEGIN;

REVOKE ALL ON public.animal_photos
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.favorites
FROM PUBLIC, anon, authenticated;

-- Hayvan fotoğraflarını görüntüleme
GRANT SELECT ON public.animal_photos
TO authenticated;

CREATE POLICY animal_photos_select
ON public.animal_photos
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = animal_photos.animal_id
    )
);

-- Fotoğraf ekleme
GRANT INSERT (animal_id, photo_path, is_primary)
ON public.animal_photos TO authenticated;

CREATE POLICY animal_photos_insert_manager
ON public.animal_photos
FOR INSERT
TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = animal_photos.animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'shelter_manager'
          )
    )
);

-- Fotoğraf bilgilerini güncelleme
GRANT UPDATE (photo_path, is_primary)
ON public.animal_photos TO authenticated;

CREATE POLICY animal_photos_update_manager
ON public.animal_photos
FOR UPDATE
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = animal_photos.animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'shelter_manager'
          )
    )
);

-- Fotoğraf kaydını silme
GRANT DELETE ON public.animal_photos
TO authenticated;

CREATE POLICY animal_photos_delete_manager
ON public.animal_photos
FOR DELETE
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = animal_photos.animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'shelter_manager'
          )
    )
);

-- Kullanıcının kendi favorilerini görüntülemesi
GRANT SELECT ON public.favorites
TO authenticated;

CREATE POLICY favorites_select_own
ON public.favorites
FOR SELECT
TO authenticated
USING (user_id = (SELECT auth.uid()));

-- Favorilere hayvan ekleme
GRANT INSERT (user_id, animal_id)
ON public.favorites TO authenticated;

CREATE POLICY favorites_insert_own
ON public.favorites
FOR INSERT
TO authenticated
WITH CHECK (
    user_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = favorites.animal_id
    )
);

-- Favorilerden hayvan çıkarma
GRANT DELETE ON public.favorites
TO authenticated;

CREATE POLICY favorites_delete_own
ON public.favorites
FOR DELETE
TO authenticated
USING (user_id = (SELECT auth.uid()));

COMMIT;
-- P-3.4 - Sahiplendirme yetkilendirmeleri

BEGIN;

REVOKE ALL ON public.adoption_applications
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.adoptions
FROM PUBLIC, anon, authenticated;

-- Başvuruları görüntüleme
GRANT SELECT ON public.adoption_applications
TO authenticated;

CREATE POLICY applications_select
ON public.adoption_applications
FOR SELECT
TO authenticated
USING (
    user_id = (SELECT auth.uid())
    OR EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = adoption_applications.animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'shelter_manager'
          )
    )
);

-- Kullanıcının kendi adına başvuru oluşturması
GRANT INSERT (
    user_id,
    animal_id,
    application_note
)
ON public.adoption_applications
TO authenticated;

CREATE POLICY applications_insert_own
ON public.adoption_applications
FOR INSERT
TO authenticated
WITH CHECK (
    user_id = (SELECT auth.uid())
    AND status = 'pending'
    AND reviewed_at IS NULL
    AND reviewed_by IS NULL
);

-- Sahiplendirme kayıtlarını görüntüleme
GRANT SELECT ON public.adoptions
TO authenticated;

CREATE POLICY adoptions_select
ON public.adoptions
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.adoption_applications aa
        WHERE aa.id = adoptions.application_id
          AND aa.user_id = (SELECT auth.uid())
    )
    OR EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = adoptions.animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'shelter_manager'
          )
    )
);

COMMIT;
-- P-3.4 - Uyumluluk profilleri ve hayvan ihtiyaçları

BEGIN;

REVOKE ALL ON public.compatibility_profiles
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.animal_needs
FROM PUBLIC, anon, authenticated;

-- Uyumluluk profili izinleri
GRANT SELECT, DELETE
ON public.compatibility_profiles
TO authenticated;

GRANT INSERT (
    user_id,
    housing_type,
    has_garden,
    has_children,
    has_other_pets,
    daily_available_minutes,
    has_experience
)
ON public.compatibility_profiles
TO authenticated;

GRANT UPDATE (
    housing_type,
    has_garden,
    has_children,
    has_other_pets,
    daily_available_minutes,
    has_experience
)
ON public.compatibility_profiles
TO authenticated;

-- Kullanıcı yalnızca kendi profilini yönetebilir
CREATE POLICY compatibility_profiles_own
ON public.compatibility_profiles
FOR ALL
TO authenticated
USING (
    user_id = (SELECT auth.uid())
)
WITH CHECK (
    user_id = (SELECT auth.uid())
);

-- Güncelleme zamanını otomatik kaydet
CREATE OR REPLACE FUNCTION private.update_profile_time()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION private.update_profile_time()
FROM PUBLIC, anon, authenticated;

CREATE TRIGGER update_compatibility_profile_time
BEFORE INSERT OR UPDATE
ON public.compatibility_profiles
FOR EACH ROW
EXECUTE FUNCTION private.update_profile_time();

-- Hayvan ihtiyaçlarını görüntüleme
GRANT SELECT ON public.animal_needs
TO authenticated;

CREATE POLICY animal_needs_select
ON public.animal_needs
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = animal_needs.animal_id
    )
);

-- Hayvan ihtiyaçlarını ekleme
GRANT INSERT (
    animal_id,
    apartment_friendly,
    needs_garden,
    child_friendly,
    pet_friendly,
    required_daily_minutes,
    requires_experience
)
ON public.animal_needs
TO authenticated;

-- Hayvan ihtiyaçlarını güncelleme
GRANT UPDATE (
    apartment_friendly,
    needs_garden,
    child_friendly,
    pet_friendly,
    required_daily_minutes,
    requires_experience
)
ON public.animal_needs
TO authenticated;

GRANT DELETE ON public.animal_needs
TO authenticated;

-- Yönetici kendi barınağındaki ihtiyaçları yönetebilir
CREATE POLICY animal_needs_manager
ON public.animal_needs
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = animal_needs.animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'shelter_manager'
          )
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.animals a
        WHERE a.id = animal_needs.animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'shelter_manager'
          )
    )
);

COMMIT;
-- P-3.4 - Gönüllü görevleri yetkilendirmeleri

BEGIN;

REVOKE ALL ON public.tasks
FROM PUBLIC, anon, authenticated;

-- Görevleri görüntüleme
GRANT SELECT ON public.tasks
TO authenticated;

CREATE POLICY tasks_select
ON public.tasks
FOR SELECT
TO authenticated
USING (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
    OR (
        private.has_shelter_role(
            shelter_id, 'volunteer'
        )
        AND (
            status = 'available'
            OR assigned_to = (SELECT auth.uid())
        )
    )
);

-- Yönetici görev oluşturabilir
GRANT INSERT (
    shelter_id,
    animal_id,
    created_by,
    title,
    description,
    task_date
)
ON public.tasks TO authenticated;

CREATE POLICY tasks_insert_manager
ON public.tasks
FOR INSERT
TO authenticated
WITH CHECK (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
    AND created_by = (SELECT auth.uid())
    AND status = 'available'
    AND assigned_to IS NULL
    AND completed_at IS NULL
);

-- Yönetici müsait görevleri düzenleyebilir
GRANT UPDATE (
    animal_id,
    title,
    description,
    task_date
)
ON public.tasks TO authenticated;

CREATE POLICY tasks_update_manager
ON public.tasks
FOR UPDATE
TO authenticated
USING (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
    AND status = 'available'
    AND assigned_to IS NULL
)
WITH CHECK (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
    AND status = 'available'
    AND assigned_to IS NULL
);

-- Yönetici müsait görevleri silebilir
GRANT DELETE ON public.tasks
TO authenticated;

CREATE POLICY tasks_delete_manager
ON public.tasks
FOR DELETE
TO authenticated
USING (
    private.has_shelter_role(
        shelter_id, 'shelter_manager'
    )
    AND status = 'available'
    AND assigned_to IS NULL
);

COMMIT;
-- P-3.4 - Sağlık ve aşı kayıtları yetkilendirmeleri

BEGIN;

REVOKE ALL ON public.health_records
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.vaccines
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON public.vaccination_records
FROM PUBLIC, anon, authenticated;

-- Hayvanın bulunduğu barınakta veteriner kontrolü
CREATE OR REPLACE FUNCTION private.is_animal_vet(
    p_animal_id UUID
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
        WHERE a.id = p_animal_id
          AND private.has_shelter_role(
              a.shelter_id, 'veterinarian'
          )
    );
$$;

REVOKE EXECUTE ON FUNCTION private.is_animal_vet(UUID)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION private.is_animal_vet(UUID)
TO authenticated;

-- Sağlık kayıtlarını görüntüleme
GRANT SELECT ON public.health_records
TO authenticated;

CREATE POLICY health_records_select
ON public.health_records
FOR SELECT
TO authenticated
USING (
    private.is_animal_vet(animal_id)
);

-- Sağlık kaydı oluşturma
GRANT INSERT (
    animal_id,
    veterinarian_id,
    diagnosis,
    treatment,
    notes,
    examination_date
)
ON public.health_records
TO authenticated;

CREATE POLICY health_records_insert
ON public.health_records
FOR INSERT
TO authenticated
WITH CHECK (
    veterinarian_id = (SELECT auth.uid())
    AND private.is_animal_vet(animal_id)
);

-- Sağlık kaydını güncelleme
GRANT UPDATE (
    diagnosis,
    treatment,
    notes,
    examination_date
)
ON public.health_records
TO authenticated;

CREATE POLICY health_records_update
ON public.health_records
FOR UPDATE
TO authenticated
USING (
    veterinarian_id = (SELECT auth.uid())
    AND private.is_animal_vet(animal_id)
)
WITH CHECK (
    veterinarian_id = (SELECT auth.uid())
    AND private.is_animal_vet(animal_id)
);

-- Aşı türlerini görüntüleme
GRANT SELECT ON public.vaccines
TO authenticated;

CREATE POLICY vaccines_select
ON public.vaccines
FOR SELECT
TO authenticated
USING (true);

-- Aşı kayıtlarını görüntüleme
GRANT SELECT ON public.vaccination_records
TO authenticated;

CREATE POLICY vaccination_records_select
ON public.vaccination_records
FOR SELECT
TO authenticated
USING (
    private.is_animal_vet(animal_id)
);

-- Aşı kaydı oluşturma
GRANT INSERT (
    animal_id,
    vaccine_id,
    veterinarian_id,
    vaccination_date,
    next_vaccination_date,
    notes
)
ON public.vaccination_records
TO authenticated;

CREATE POLICY vaccination_records_insert
ON public.vaccination_records
FOR INSERT
TO authenticated
WITH CHECK (
    veterinarian_id = (SELECT auth.uid())
    AND private.is_animal_vet(animal_id)
);

-- Aşı kaydını güncelleme
GRANT UPDATE (
    vaccine_id,
    vaccination_date,
    next_vaccination_date,
    notes
)
ON public.vaccination_records
TO authenticated;

CREATE POLICY vaccination_records_update
ON public.vaccination_records
FOR UPDATE
TO authenticated
USING (
    veterinarian_id = (SELECT auth.uid())
    AND private.is_animal_vet(animal_id)
)
WITH CHECK (
    veterinarian_id = (SELECT auth.uid())
    AND private.is_animal_vet(animal_id)
);

COMMIT;
-- P-3.4 - Bildirim yetkilendirmeleri

BEGIN;

REVOKE ALL ON public.notifications
FROM PUBLIC, anon, authenticated;

-- Kullanıcı kendi bildirimlerini görüntüleyebilir
GRANT SELECT ON public.notifications
TO authenticated;

CREATE POLICY notifications_select_own
ON public.notifications
FOR SELECT
TO authenticated
USING (
    user_id = (SELECT auth.uid())
);

-- Kullanıcı bildirimini okundu olarak işaretleyebilir
GRANT UPDATE (is_read)
ON public.notifications
TO authenticated;

CREATE POLICY notifications_update_own
ON public.notifications
FOR UPDATE
TO authenticated
USING (
    user_id = (SELECT auth.uid())
)
WITH CHECK (
    user_id = (SELECT auth.uid())
    AND is_read = true
);

COMMIT;