// P-6.10 - Hayvan fotoğrafı durum yönetimi testleri

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_photo.dart';
import 'package:patiyuva_mobile/providers/animal_photo_provider.dart';
import 'package:patiyuva_mobile/repositories/animal_photo_repository.dart';

class FakeAnimalPhotoRepository extends Fake implements AnimalPhotoRepository {
  List<AnimalPhoto> photos = [];

  bool failLoad = false;
  bool failUpload = false;
  bool failDelete = false;

  int uploadCount = 0;
  int deleteCount = 0;
  int primaryCount = 0;
  int urlCount = 0;

  Completer<String>? uploadCompleter;

  @override
  Future<List<AnimalPhoto>> getAnimalPhotos(String animalId) async {
    if (failLoad) {
      throw Exception('Fotoğraflar yüklenemedi.');
    }

    return List.of(photos);
  }

  @override
  Future<Map<String, String>> getPhotoUrls(Iterable<String> photoPaths) async {
    urlCount++;

    return {
      for (final path in photoPaths)
        path: 'https://example.com/$path?token=$urlCount',
    };
  }

  @override
  Future<String> uploadPhoto({
    required String shelterId,
    required String animalId,
    required Uint8List bytes,
  }) async {
    uploadCount++;

    if (failUpload) {
      throw Exception('Yükleme başarısız.');
    }

    if (uploadCompleter != null) {
      await uploadCompleter!.future;
    }

    final id = 'photo-$uploadCount';

    photos.add(
      AnimalPhoto(
        id: id,
        animalId: animalId,
        photoPath: '$shelterId/$animalId/$id.png',
        isPrimary: photos.isEmpty,
      ),
    );

    return id;
  }

  @override
  Future<void> setPrimaryPhoto({
    required String animalId,
    required String photoId,
  }) async {
    primaryCount++;

    photos = photos.map((photo) {
      return AnimalPhoto(
        id: photo.id,
        animalId: photo.animalId,
        photoPath: photo.photoPath,
        isPrimary: photo.id == photoId,
      );
    }).toList();
  }

  @override
  Future<void> deletePhoto({
    required String animalId,
    required String photoId,
  }) async {
    deleteCount++;

    if (failDelete) {
      throw Exception('Silme başarısız.');
    }

    photos.removeWhere((photo) => photo.id == photoId);

    if (photos.isNotEmpty && !photos.any((photo) => photo.isPrimary)) {
      final first = photos.first;

      photos[0] = AnimalPhoto(
        id: first.id,
        animalId: first.animalId,
        photoPath: first.photoPath,
        isPrimary: true,
      );
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAnimalPhotoRepository repository;
  late AnimalPhotoProvider provider;

  final validPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAAAAABX3VL4'
    'AAAADklEQVR42mNsYGBiYAAAApIAhOoU7S4AAAAASUVORK5CYII=',
  );

  const firstPhoto = AnimalPhoto(
    id: 'photo-1',
    animalId: 'animal-1',
    photoPath: 'shelter-1/animal-1/photo-1.png',
    isPrimary: true,
  );

  const secondPhoto = AnimalPhoto(
    id: 'photo-2',
    animalId: 'animal-1',
    photoPath: 'shelter-1/animal-1/photo-2.png',
    isPrimary: false,
  );

  setUp(() {
    repository = FakeAnimalPhotoRepository();

    provider = AnimalPhotoProvider(
      repository,
      animalId: 'animal-1',
      shelterId: 'shelter-1',
    );
  });

  tearDown(() {
    provider.dispose();
  });

  group('Hayvan fotoğrafı yönetimi', () {
    test('Fotoğraflar ve imzalı bağlantılar yüklenir', () async {
      repository.photos = [firstPhoto, secondPhoto];

      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.photos, hasLength(2));
      expect(provider.primaryPhoto?.id, 'photo-1');
      expect(provider.photoUrls, hasLength(2));
      expect(provider.getPhotoUrl(firstPhoto), isNotNull);
      expect(provider.hasChanges, isFalse);
      expect(provider.error, isNull);
    });

    test('Fotoğraf seçilir ve önizleme temizlenebilir', () async {
      await provider.initialize();

      final result = await provider.selectPhoto(validPng);

      expect(result, isTrue);
      expect(provider.hasSelectedPhoto, isTrue);
      expect(provider.canUpload, isTrue);

      provider.clearSelectedPhoto();

      expect(provider.hasSelectedPhoto, isFalse);
      expect(provider.canUpload, isFalse);
      expect(repository.uploadCount, 0);
    });

    test('Geçersiz fotoğraf seçimi engellenir', () async {
      await provider.initialize();

      final result = await provider.selectPhoto(
        Uint8List.fromList([1, 2, 3, 4]),
      );

      expect(result, isFalse);
      expect(provider.error, isNotNull);
      expect(provider.hasSelectedPhoto, isFalse);
      expect(provider.canUpload, isFalse);
      expect(repository.uploadCount, 0);
    });

    test('İlk fotoğraf yüklenir ve ana fotoğraf olur', () async {
      await provider.initialize();

      await provider.selectPhoto(validPng);

      final result = await provider.uploadPhoto();

      expect(result, isTrue);
      expect(repository.uploadCount, 1);
      expect(provider.photos, hasLength(1));
      expect(provider.primaryPhoto?.id, 'photo-1');
      expect(provider.hasSelectedPhoto, isFalse);
      expect(provider.hasChanges, isTrue);
      expect(provider.isUploading, isFalse);
    });

    test('Ana fotoğraf değiştirilebilir', () async {
      repository.photos = [firstPhoto, secondPhoto];

      await provider.initialize();

      final result = await provider.setPrimaryPhoto('photo-2');

      expect(result, isTrue);
      expect(repository.primaryCount, 1);
      expect(provider.primaryPhoto?.id, 'photo-2');

      expect(provider.photos.where((photo) => photo.isPrimary), hasLength(1));

      expect(provider.hasChanges, isTrue);
    });

    test('Ana fotoğraf ve son fotoğraf silinebilir', () async {
      repository.photos = [firstPhoto, secondPhoto];

      await provider.initialize();

      final firstResult = await provider.deletePhoto('photo-1');

      expect(firstResult, isTrue);
      expect(provider.photos, hasLength(1));
      expect(provider.primaryPhoto?.id, 'photo-2');

      final secondResult = await provider.deletePhoto('photo-2');

      expect(secondResult, isTrue);
      expect(provider.photos, isEmpty);
      expect(provider.primaryPhoto, isNull);
      expect(provider.photoUrls, isEmpty);
      expect(provider.hasPhotos, isFalse);
      expect(repository.deleteCount, 2);
    });

    test('Tekrarlanan yükleme isteği engellenir', () async {
      await provider.initialize();

      await provider.selectPhoto(validPng);

      final completer = Completer<String>();

      repository.uploadCompleter = completer;

      final firstUpload = provider.uploadPhoto();

      expect(provider.isUploading, isTrue);

      final secondUpload = await provider.uploadPhoto();

      expect(secondUpload, isFalse);
      expect(repository.uploadCount, 1);

      completer.complete('photo-1');

      expect(await firstUpload, isTrue);
      expect(provider.isUploading, isFalse);
    });

    test('Bağlantı hatasından sonra tekrar denenebilir', () async {
      repository.failLoad = true;

      await provider.initialize();

      expect(provider.error, isNotNull);
      expect(provider.isLoading, isFalse);

      repository.failLoad = false;

      repository.photos = [firstPhoto];

      await provider.initialize();

      expect(provider.error, isNull);
      expect(provider.hasPhotos, isTrue);

      final oldUrl = provider.getPhotoUrl(firstPhoto);

      await provider.refreshPhotoUrls();

      expect(provider.getPhotoUrl(firstPhoto), isNot(oldUrl));

      expect(repository.urlCount, 2);
    });
  });
}
