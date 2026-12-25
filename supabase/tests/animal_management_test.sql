-- P-6.12 - Hayvan yönetimi veritabanı kontrolleri
-- Salt okunur yapılandırma doğrulaması

SELECT
    'Hayvan tablosu RLS' AS kontrol,
    EXISTS (
        SELECT 1 FROM pg_tables
        WHERE schemaname = 'public'
          AND tablename = 'animals'
          AND rowsecurity = TRUE
    ) AS sonuc

UNION ALL

SELECT
    'Fotoğraf tablosu RLS',
    EXISTS (
        SELECT 1 FROM pg_tables
        WHERE schemaname = 'public'
          AND tablename = 'animal_photos'
          AND rowsecurity = TRUE
    )

UNION ALL

SELECT
    'Hayvan ekleme fonksiyonu',
    EXISTS (
        SELECT 1 FROM pg_proc
        WHERE proname = 'create_animal_with_needs'
          AND pronamespace = 'public'::regnamespace
    )

UNION ALL

SELECT
    'Hayvan güncelleme fonksiyonu',
    EXISTS (
        SELECT 1 FROM pg_proc
        WHERE proname = 'update_animal_with_needs'
          AND pronamespace = 'public'::regnamespace
    )

UNION ALL

SELECT
    'Hayvan silme fonksiyonu',
    EXISTS (
        SELECT 1 FROM pg_proc
        WHERE proname = 'delete_animal'
          AND pronamespace = 'public'::regnamespace
    )

UNION ALL

SELECT
    'Silme ön kontrol fonksiyonu',
    EXISTS (
        SELECT 1 FROM pg_proc
        WHERE proname = 'check_animal_deletion'
          AND pronamespace = 'public'::regnamespace
    )

UNION ALL

SELECT
    'Hayvan kapasite kontrolü',
    EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname = 'check_animal_capacity'
          AND tgrelid = 'public.animals'::regclass
          AND tgenabled IN ('O', 'A')
    )

UNION ALL

SELECT
    'Barınak kapasite güncelleme kontrolü',
    EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname = 'check_capacity_update'
          AND tgrelid = 'public.shelters'::regclass
          AND tgenabled IN ('O', 'A')
    )

UNION ALL

SELECT
    'Hayvan silme koruması',
    EXISTS (
        SELECT 1 FROM pg_trigger
        WHERE tgname = 'trg_validate_animal_deletion'
          AND tgrelid = 'public.animals'::regclass
          AND tgenabled IN ('O', 'A')
    )

UNION ALL

SELECT
    'Tek ana fotoğraf indeksi',
    EXISTS (
        SELECT 1 FROM pg_indexes
        WHERE schemaname = 'public'
          AND tablename = 'animal_photos'
          AND indexname = 'unique_primary_photo'
          AND indexdef ILIKE '%UNIQUE%'
    )

UNION ALL

SELECT
    'Fotoğraf ekleme fonksiyonu',
    EXISTS (
        SELECT 1 FROM pg_proc
        WHERE proname = 'add_animal_photo'
          AND pronamespace = 'public'::regnamespace
    )

UNION ALL

SELECT
    'Ana fotoğraf değiştirme fonksiyonu',
    EXISTS (
        SELECT 1 FROM pg_proc
        WHERE proname = 'set_primary_animal_photo'
          AND pronamespace = 'public'::regnamespace
    )

UNION ALL

SELECT
    'Fotoğraf silme fonksiyonu',
    EXISTS (
        SELECT 1 FROM pg_proc
        WHERE proname = 'delete_animal_photo'
          AND pronamespace = 'public'::regnamespace
    )

UNION ALL

SELECT
    'Yönetici silme politikası',
    EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'animals'
          AND policyname = 'animals_delete_manager'
          AND cmd = 'DELETE'
    )

UNION ALL

SELECT
    'Hayvan fotoğrafı Storage politikaları',
    (
        SELECT COUNT(*) = 4
        FROM pg_policies
        WHERE schemaname = 'storage'
          AND tablename = 'objects'
          AND policyname IN (
              'animal_storage_select',
              'animal_storage_insert_manager',
              'animal_storage_select_for_delete',
              'animal_storage_delete_manager'
          )
    )

UNION ALL

SELECT
    'Hayvan fotoğrafı bucket gizliliği',
    EXISTS (
        SELECT 1 FROM storage.buckets
        WHERE id = 'animal-photos'
          AND public = FALSE
    );
-- Mevcut hayvan kayıtlarının veri bütünlüğü

SELECT
    'Barınak kapasitesi aşılmamış' AS kontrol,
    NOT EXISTS (
        SELECT 1
        FROM public.shelters s
        JOIN public.animals a
            ON a.shelter_id = s.id
        WHERE a.status IN ('available', 'under_treatment')
        GROUP BY s.id, s.capacity
        HAVING COUNT(*) > s.capacity
    ) AS sonuc

UNION ALL

SELECT
    'Gelecekte doğum tarihi bulunmuyor',
    NOT EXISTS (
        SELECT 1
        FROM public.animals
        WHERE birth_date > CURRENT_DATE
    )

UNION ALL

SELECT
    'Hayvan türü ve ırkı uyumlu',
    NOT EXISTS (
        SELECT 1
        FROM public.animals a
        JOIN public.breeds b
            ON a.breed_id = b.id
        WHERE a.animal_type_id <> b.animal_type_id
    )

UNION ALL

SELECT
    'Birden fazla ana fotoğraf bulunmuyor',
    NOT EXISTS (
        SELECT 1
        FROM public.animal_photos
        WHERE is_primary = TRUE
        GROUP BY animal_id
        HAVING COUNT(*) > 1
    )

UNION ALL

SELECT
    'Fotoğraflı hayvanların ana fotoğrafı mevcut',
    NOT EXISTS (
        SELECT 1
        FROM public.animal_photos
        GROUP BY animal_id
        HAVING COUNT(*) FILTER (
            WHERE is_primary = TRUE
        ) = 0
    )

UNION ALL

SELECT
    'Bakım süreleri geçerli',
    NOT EXISTS (
        SELECT 1
        FROM public.animal_needs
        WHERE required_daily_minutes < 0
           OR required_daily_minutes > 1440
    )

UNION ALL

SELECT
    'Geçersiz hayvan durumu bulunmuyor',
    NOT EXISTS (
        SELECT 1
        FROM public.animals
        WHERE status NOT IN (
            'available',
            'under_treatment',
            'adopted'
        )
    )

UNION ALL

SELECT
    'Barınağı bulunmayan hayvan yok',
    NOT EXISTS (
        SELECT 1
        FROM public.animals a
        LEFT JOIN public.shelters s
            ON a.shelter_id = s.id
        WHERE s.id IS NULL
    );
