-- P-5.9 - Profil fotoğrafı erişim politikaları

-- Storage yapılandırması
-- Bucket adı: avatars
-- Erişim: Private
-- Maksimum dosya boyutu: 5 MB
-- İzin verilen MIME türleri: image/jpeg, image/png

BEGIN;

-- Kullanıcı kendi profil fotoğraflarını görüntüleyebilir.

CREATE POLICY avatars_select_own
ON storage.objects
FOR SELECT
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

-- Kullanıcı kendi klasörüne fotoğraf yükleyebilir.

CREATE POLICY avatars_insert_own
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
    AND LOWER(storage.extension(name))
        IN ('jpg', 'jpeg', 'png')
);

-- Kullanıcı kendi profil fotoğraflarını güncelleyebilir.

CREATE POLICY avatars_update_own
ON storage.objects
FOR UPDATE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
    AND LOWER(storage.extension(name))
        IN ('jpg', 'jpeg', 'png')
);

-- Kullanıcı kendi profil fotoğraflarını silebilir.

CREATE POLICY avatars_delete_own
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

COMMIT;