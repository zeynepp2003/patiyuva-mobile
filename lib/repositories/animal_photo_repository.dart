// P-6.10 - Hayvan fotoğrafları ve Storage işlemleri

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/animal_photo.dart';
import 'animal_repository.dart';
import 'shelter_repository.dart';

// Storage ve veritabanı işlemlerinin kısmen başarısız olması

class AnimalPhotoCleanupException implements Exception {
  final String message;
  final String photoPath;

  const AnimalPhotoCleanupException({
    required this.message,
    required this.photoPath,
  });

  @override
  String toString() => message;
}

class AnimalPhotoRepository {
  final SupabaseClient _client;
  final AnimalRepository _animalRepository;

  static const String bucketName = 'animal-photos';

  static const int maxFileSize = 5 * 1024 * 1024;

  static const int signedUrlDuration = 3600;

  static const Uuid _uuid = Uuid();

  AnimalPhotoRepository(this._client, this._animalRepository);

  // Hayvana ait fotoğrafları getirir.
  Future<List<AnimalPhoto>> getAnimalPhotos(String animalId) async {
    return _animalRepository.getAnimalPhotos(animalId);
  }

  // Fotoğraf boyutunu ve gerçek biçimini doğrular.
  static Future<String> validatePhoto(Uint8List bytes) async {
    if (bytes.isEmpty) {
      throw const FormatException('Fotoğraf dosyası boş olamaz.');
    }

    if (bytes.length > maxFileSize) {
      throw const FormatException('Fotoğraf boyutu 5 MB değerini aşamaz.');
    }

    final isJpeg =
        bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;

    final isPng =
        bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A;

    if (!isJpeg && !isPng) {
      throw const FormatException(
        'Yalnızca JPEG ve PNG fotoğrafları yüklenebilir.',
      );
    }

    // Görselin gerçekten okunabildiğini kontrol eder.
    ui.Codec? codec;

    try {
      codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 128,
        allowUpscaling: false,
      );

      final frame = await codec.getNextFrame();

      frame.image.dispose();
    } catch (_) {
      throw const FormatException('Fotoğraf dosyası bozuk veya geçersiz.');
    } finally {
      codec?.dispose();
    }

    return isJpeg ? 'jpg' : 'png';
  }

  // Fotoğrafı Storage alanına yükler ve kaydını oluşturur.
  Future<String> uploadPhoto({
    required String shelterId,
    required String animalId,
    required Uint8List bytes,
  }) async {
    final extension = await validatePhoto(bytes);

    await ShelterRepository(_client).requireManagementAccess(shelterId);

    final fileName = '${_uuid.v4()}.$extension';

    final photoPath = '$shelterId/$animalId/$fileName';

    final contentType = extension == 'jpg' ? 'image/jpeg' : 'image/png';

    // Mevcut dosyaların üzerine yazılmaz.
    await _client.storage
        .from(bucketName)
        .uploadBinary(
          photoPath,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );

    try {
      final result = await _client.rpc(
        'add_animal_photo',
        params: {'p_animal_id': animalId, 'p_photo_path': photoPath},
      );

      if (result is! String || result.isEmpty) {
        throw StateError('Fotoğraf kaydı oluşturulamadı.');
      }

      return result;
    } catch (error) {
      // Bağlantı hatasında kayıt oluşmuş olabilir.
      // Dosyayı silmeden önce kayıt durumunu kontrol eder.
      List<AnimalPhoto> photos;

      try {
        photos = await getAnimalPhotos(animalId);
      } catch (_) {
        throw AnimalPhotoCleanupException(
          message:
              'Fotoğrafın kayıt durumu doğrulanamadı. '
              'Lütfen fotoğraf listesini yenileyiniz.',
          photoPath: photoPath,
        );
      }

      for (final photo in photos) {
        if (photo.photoPath == photoPath) {
          return photo.id;
        }
      }

      // Kesinleşmiş veritabanı hatasında dosyayı temizler.
      if (error is PostgrestException) {
        try {
          await _removeStorageFile(photoPath);
        } catch (_) {
          throw AnimalPhotoCleanupException(
            message:
                'Fotoğraf kaydedilemedi ve yüklenen '
                'dosya temizlenemedi.',
            photoPath: photoPath,
          );
        }

        rethrow;
      }

      throw AnimalPhotoCleanupException(
        message:
            'Fotoğrafın kayıt durumu belirsiz. '
            'Lütfen fotoğraf listesini yenileyiniz.',
        photoPath: photoPath,
      );
    }
  }

  // Tek fotoğraf için süreli erişim adresi oluşturur.
  Future<String> getPhotoUrl(String photoPath) async {
    if (photoPath.trim().isEmpty) {
      throw const FormatException('Fotoğraf yolu boş olamaz.');
    }

    return _client.storage
        .from(bucketName)
        .createSignedUrl(photoPath, signedUrlDuration);
  }

  // Birden fazla fotoğraf için toplu erişim adresi oluşturur.
  Future<Map<String, String>> getPhotoUrls(Iterable<String> photoPaths) async {
    final paths = photoPaths
        .where((path) => path.trim().isNotEmpty)
        .toSet()
        .toList();

    if (paths.isEmpty) {
      return {};
    }

    final results = await _client.storage
        .from(bucketName)
        .createSignedUrlsResult(paths, signedUrlDuration);

    final urls = <String, String>{};

    for (final result in results) {
      if (result is SignedUrlSuccess) {
        urls[result.path] = result.signedUrl;
      }
    }

    return urls;
  }

  // Ana fotoğrafı değiştirir.
  Future<void> setPrimaryPhoto({
    required String animalId,
    required String photoId,
  }) async {
    await _client.rpc(
      'set_primary_animal_photo',
      params: {'p_animal_id': animalId, 'p_photo_id': photoId},
    );
  }

  // Fotoğraf kaydını ve Storage dosyasını siler.
  Future<void> deletePhoto({
    required String animalId,
    required String photoId,
  }) async {
    final result = await _client.rpc(
      'delete_animal_photo',
      params: {'p_animal_id': animalId, 'p_photo_id': photoId},
    );

    if (result is! String || result.isEmpty) {
      throw StateError('Silinecek fotoğrafın yolu alınamadı.');
    }

    try {
      await _removeStorageFile(result);
    } catch (_) {
      throw AnimalPhotoCleanupException(
        message:
            'Fotoğraf kaydı silindi ancak dosya '
            'Storage alanından temizlenemedi.',
        photoPath: result,
      );
    }
  }

  // Storage silme işlemini en fazla iki kez dener.
  Future<void> _removeStorageFile(String photoPath) async {
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        final removed = await _client.storage.from(bucketName).remove([
          photoPath,
        ]);

        if (removed.isEmpty) {
          throw StateError('Dosyanın silindiği doğrulanamadı.');
        }

        return;
      } catch (_) {
        if (attempt == 1) rethrow;

        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
    }
  }
}
