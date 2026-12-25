// P-6.7 - Hayvan detay durum yönetimi birim testleri

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal.dart';
import 'package:patiyuva_mobile/models/animal_need.dart';
import 'package:patiyuva_mobile/models/animal_photo.dart';
import 'package:patiyuva_mobile/models/animal_type.dart';
import 'package:patiyuva_mobile/models/breed.dart';
import 'package:patiyuva_mobile/models/shelter.dart';
import 'package:patiyuva_mobile/providers/animal_detail_provider.dart';
import 'package:patiyuva_mobile/repositories/animal_repository.dart';

// Örnek hayvan kaydı

Animal createDetailAnimal({
  String id = 'animal-1',
  String name = 'Pamuk',
  int animalTypeId = 1,
  int? breedId = 10,
  String status = 'available',
}) {
  return Animal(
    id: id,
    shelterId: 'shelter-1',
    animalTypeId: animalTypeId,
    breedId: breedId,
    name: name,
    birthDate: DateTime(2024, 5, 10),
    gender: 'female',
    description: 'Oyuncu ve sevecen bir dost.',
    status: status,
    createdAt: DateTime(2026, 1, 1),
  );
}

// Gerçek Supabase bağlantısı gerektirmeyen repository

class FakeAnimalDetailRepository extends Fake implements AnimalRepository {
  Animal? animal = createDetailAnimal();

  List<AnimalType> types = const [
    AnimalType(id: 1, name: 'Kedi'),
    AnimalType(id: 2, name: 'Köpek'),
  ];

  List<Breed> breeds = const [Breed(id: 10, animalTypeId: 1, name: 'Tekir')];

  List<AnimalPhoto> photos = const [
    AnimalPhoto(
      id: 'photo-1',
      animalId: 'animal-1',
      photoPath: 'animal-1/photo1.jpg',
      isPrimary: false,
    ),
    AnimalPhoto(
      id: 'photo-2',
      animalId: 'animal-1',
      photoPath: 'animal-1/photo2.jpg',
      isPrimary: true,
    ),
    AnimalPhoto(
      id: 'photo-3',
      animalId: 'animal-1',
      photoPath: 'animal-1/photo3.jpg',
      isPrimary: false,
    ),
  ];

  AnimalNeed? needs = const AnimalNeed(
    id: 'need-1',
    animalId: 'animal-1',
    apartmentFriendly: true,
    needsGarden: false,
    childFriendly: true,
    petFriendly: true,
    requiredDailyMinutes: 30,
    requiresExperience: false,
  );

  Shelter? shelter = Shelter(
    id: 'shelter-1',
    name: 'PatiYuva Barınağı',
    city: 'Gaziantep',
    address: 'Şahinbey',
    phone: '05551234567',
    capacity: 100,
    createdAt: DateTime(2026, 1, 1),
  );

  int animalCallCount = 0;
  int typeCallCount = 0;
  int breedCallCount = 0;
  int photoCallCount = 0;
  int needCallCount = 0;
  int shelterCallCount = 0;

  String? lastAnimalId;
  String? lastShelterId;
  int? lastBreedTypeId;

  bool failAnimal = false;
  bool failTypes = false;
  bool failBreeds = false;
  bool failPhotos = false;
  bool failNeeds = false;
  bool failShelter = false;

  Future<Animal?> Function(String)? customAnimalHandler;

  Completer<void>? detailGate;

  @override
  Future<Animal?> getAnimalById(String animalId) async {
    animalCallCount++;

    lastAnimalId = animalId;

    if (failAnimal) {
      throw Exception('Hayvan yüklenemedi.');
    }

    if (customAnimalHandler != null) {
      return customAnimalHandler!(animalId);
    }

    return animal;
  }

  @override
  Future<List<AnimalType>> getAnimalTypes() async {
    typeCallCount++;

    if (detailGate != null) {
      await detailGate!.future;
    }

    if (failTypes) {
      throw Exception('Türler yüklenemedi.');
    }

    return types;
  }

  @override
  Future<List<Breed>> getBreedsByType(int animalTypeId) async {
    breedCallCount++;

    lastBreedTypeId = animalTypeId;

    if (detailGate != null) {
      await detailGate!.future;
    }

    if (failBreeds) {
      throw Exception('Irklar yüklenemedi.');
    }

    return breeds;
  }

  @override
  Future<List<AnimalPhoto>> getAnimalPhotos(String animalId) async {
    photoCallCount++;

    if (detailGate != null) {
      await detailGate!.future;
    }

    if (failPhotos) {
      throw Exception('Fotoğraflar yüklenemedi.');
    }

    return photos;
  }

  @override
  Future<AnimalNeed?> getAnimalNeeds(String animalId) async {
    needCallCount++;

    if (detailGate != null) {
      await detailGate!.future;
    }

    if (failNeeds) {
      throw Exception('Bakım bilgileri yüklenemedi.');
    }

    return needs;
  }

  @override
  Future<Shelter?> getShelterById(String shelterId) async {
    shelterCallCount++;

    lastShelterId = shelterId;

    if (detailGate != null) {
      await detailGate!.future;
    }

    if (failShelter) {
      throw Exception('Barınak yüklenemedi.');
    }

    return shelter;
  }
}

void main() {
  late FakeAnimalDetailRepository repository;
  late AnimalDetailProvider provider;

  setUp(() {
    repository = FakeAnimalDetailRepository();

    provider = AnimalDetailProvider(repository);
  });

  tearDown(() {
    provider.dispose();
  });

  Future<void> load() async {
    await provider.loadAnimalDetail('animal-1');
  }

  // Başlangıç durumları

  group('Başlangıç durumları', () {
    test('Başlangıçta hayvan bilgisi bulunmaz', () {
      expect(provider.animal, isNull);
      expect(provider.hasAnimal, isFalse);
      expect(provider.currentAnimalId, isNull);
    });

    test('Başlangıçta yüklenme durumu kapalıdır', () {
      expect(provider.isLoading, isFalse);
      expect(provider.isRefreshing, isFalse);
    });

    test('Başlangıçta hata bulunmaz', () {
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.isNotFound, isFalse);
    });

    test('Başlangıçta fotoğraf listesi boştur', () {
      expect(provider.photos, isEmpty);
      expect(provider.hasPhotos, isFalse);
      expect(provider.primaryPhoto, isNull);
    });

    test('Başlangıçta ilişkili kayıtlar bulunmaz', () {
      expect(provider.animalType, isNull);
      expect(provider.breed, isNull);
      expect(provider.shelter, isNull);
      expect(provider.animalNeeds, isNull);
    });

    test('Başlangıçta sahiplendirme durumu bulunmaz', () {
      expect(provider.isAvailable, isFalse);
      expect(provider.isAdopted, isFalse);
      expect(provider.isUnderTreatment, isFalse);
    });

    test('Başlangıçta repository sorgusu gönderilmez', () {
      expect(repository.animalCallCount, 0);
      expect(repository.typeCallCount, 0);
      expect(repository.photoCallCount, 0);
    });
  });

  // Hayvan detay bilgilerinin yüklenmesi

  group('Hayvan detay bilgilerinin yüklenmesi', () {
    test('Hayvan kaydı başarıyla yüklenir', () async {
      await load();

      expect(provider.hasAnimal, isTrue);
      expect(provider.animal?.name, 'Pamuk');
      expect(provider.animal?.id, 'animal-1');
    });

    test('Hayvan kimliği repository katmanına aktarılır', () async {
      await load();

      expect(repository.lastAnimalId, 'animal-1');
      expect(provider.currentAnimalId, 'animal-1');
    });

    test('Kimlik değerinin çevresindeki boşluklar temizlenir', () async {
      await provider.loadAnimalDetail('  animal-1  ');

      expect(repository.lastAnimalId, 'animal-1');
    });

    test('Hayvan türü doğru belirlenir', () async {
      await load();

      expect(provider.animalType?.id, 1);
      expect(provider.typeName, 'Kedi');
    });

    test('Hayvan ırkı doğru belirlenir', () async {
      await load();

      expect(provider.hasBreed, isTrue);
      expect(provider.breedName, 'Tekir');
      expect(provider.breed?.id, 10);
    });

    test('Irk sorgusu doğru tür kimliğini kullanır', () async {
      await load();

      expect(repository.lastBreedTypeId, 1);
    });

    test('Hayvan açıklaması korunur', () async {
      await load();

      expect(provider.animal?.description, 'Oyuncu ve sevecen bir dost.');
    });

    test('Hayvan doğum tarihi korunur', () async {
      await load();

      expect(provider.animal?.birthDate, DateTime(2024, 5, 10));
    });

    test('Barınak bilgileri yüklenir', () async {
      await load();

      expect(provider.hasShelter, isTrue);
      expect(provider.shelter?.name, 'PatiYuva Barınağı');
      expect(provider.shelter?.city, 'Gaziantep');
    });

    test('Barınak sorgusu doğru kimliği kullanır', () async {
      await load();

      expect(repository.lastShelterId, 'shelter-1');
    });

    test('Bakım ihtiyaçları yüklenir', () async {
      await load();

      expect(provider.hasAnimalNeeds, isTrue);

      expect(provider.animalNeeds?.requiredDailyMinutes, 30);

      expect(provider.animalNeeds?.apartmentFriendly, isTrue);

      expect(provider.animalNeeds?.needsGarden, isFalse);
    });

    test('Başarılı yükleme sonunda hata bulunmaz', () async {
      await load();

      expect(provider.hasError, isFalse);
      expect(provider.isNotFound, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('Başarılı yükleme sonunda bekleme durumu kapanır', () async {
      await load();

      expect(provider.isLoading, isFalse);
      expect(provider.isRefreshing, isFalse);
    });

    test('Gerekli sorgular birer kez gerçekleştirilir', () async {
      await load();

      expect(repository.animalCallCount, 1);
      expect(repository.typeCallCount, 1);
      expect(repository.breedCallCount, 1);
      expect(repository.photoCallCount, 1);
      expect(repository.needCallCount, 1);
      expect(repository.shelterCallCount, 1);
    });
  });

  // Fotoğraf yönetimi

  group('Hayvan fotoğrafları', () {
    test('Bütün fotoğraflar yüklenir', () async {
      await load();

      expect(provider.photos.length, 3);
      expect(provider.hasPhotos, isTrue);
    });

    test('Ana fotoğraf ilk sıraya alınır', () async {
      await load();

      expect(provider.photos.first.id, 'photo-2');

      expect(provider.photos.first.isPrimary, isTrue);
    });

    test('Ana fotoğraf getter doğru kaydı döndürür', () async {
      await load();

      expect(provider.primaryPhoto?.id, 'photo-2');

      expect(provider.primaryPhoto?.photoPath, 'animal-1/photo2.jpg');
    });

    test('Ana fotoğraf dışındaki görsellerin sırası korunur', () async {
      await load();

      expect(provider.photos.map((photo) => photo.id).toList(), [
        'photo-2',
        'photo-1',
        'photo-3',
      ]);
    });

    test('Ana fotoğraf yoksa ilk görsel kullanılır', () async {
      repository.photos = const [
        AnimalPhoto(
          id: 'photo-5',
          animalId: 'animal-1',
          photoPath: 'animal-1/photo5.jpg',
          isPrimary: false,
        ),
      ];

      await load();

      expect(provider.primaryPhoto?.id, 'photo-5');
    });

    test('Fotoğraf bulunmaması yüklemeyi engellemez', () async {
      repository.photos = [];

      await load();

      expect(provider.hasAnimal, isTrue);
      expect(provider.hasPhotos, isFalse);
      expect(provider.primaryPhoto, isNull);
      expect(provider.hasError, isFalse);
    });

    test('Fotoğraf listesi dışarıdan değiştirilemez', () async {
      await load();

      expect(() => provider.photos.clear(), throwsUnsupportedError);

      expect(provider.photos.length, 3);
    });
  });

  // Eksik ilişkili kayıtlar

  group('Eksik ilişkili kayıtların yönetimi', () {
    test('Irk bilgisi olmayan hayvan yüklenebilir', () async {
      repository.animal = createDetailAnimal(breedId: null);

      await load();

      expect(provider.hasAnimal, isTrue);
      expect(provider.hasBreed, isFalse);

      expect(provider.breedName, 'Irk bilgisi bulunmuyor');
    });

    test('Irk kimliği yoksa gereksiz sorgu gönderilmez', () async {
      repository.animal = createDetailAnimal(breedId: null);

      await load();

      expect(repository.breedCallCount, 0);
    });

    test('Eşleşen ırk bulunmazsa ekran verisi korunur', () async {
      repository.breeds = [];

      await load();

      expect(provider.hasAnimal, isTrue);
      expect(provider.breed, isNull);
      expect(provider.hasError, isFalse);
    });

    test('Farklı türe ait ırk kullanılmaz', () async {
      repository.breeds = const [
        Breed(id: 10, animalTypeId: 2, name: 'Golden Retriever'),
      ];

      await load();

      expect(provider.breed, isNull);
      expect(provider.hasBreed, isFalse);
    });

    test('Tür bilgisi eksik olduğunda varsayılan metin kullanılır', () async {
      repository.types = [];

      await load();

      expect(provider.animalType, isNull);

      expect(provider.typeName, 'Tür bilgisi bulunmuyor');
    });

    test('Bakım bilgisi bulunmaması yüklemeyi engellemez', () async {
      repository.needs = null;

      await load();

      expect(provider.hasAnimal, isTrue);
      expect(provider.hasAnimalNeeds, isFalse);
      expect(provider.hasError, isFalse);
    });

    test('Barınak bilgisi eksik olduğunda durum korunur', () async {
      repository.shelter = null;

      await load();

      expect(provider.hasAnimal, isTrue);
      expect(provider.hasShelter, isFalse);
      expect(provider.hasError, isFalse);
    });

    test('Birden fazla eksik bilgi birlikte yönetilebilir', () async {
      repository.animal = createDetailAnimal(breedId: null);

      repository.photos = [];
      repository.needs = null;

      await load();

      expect(provider.hasAnimal, isTrue);
      expect(provider.hasPhotos, isFalse);
      expect(provider.hasBreed, isFalse);
      expect(provider.hasAnimalNeeds, isFalse);
      expect(provider.hasError, isFalse);
    });
  });

  // Sahiplendirme durumları

  group('Hayvan durum bilgileri', () {
    test('Sahiplendirilmeye uygun hayvan belirlenir', () async {
      await load();

      expect(provider.isAvailable, isTrue);
      expect(provider.isAdopted, isFalse);
      expect(provider.isUnderTreatment, isFalse);
    });

    test('Sahiplendirilmiş hayvan belirlenir', () async {
      repository.animal = createDetailAnimal(status: 'adopted');

      await load();

      expect(provider.isAvailable, isFalse);
      expect(provider.isAdopted, isTrue);
      expect(provider.isUnderTreatment, isFalse);
    });

    test('Tedavi altındaki hayvan belirlenir', () async {
      repository.animal = createDetailAnimal(status: 'under_treatment');

      await load();

      expect(provider.isAvailable, isFalse);
      expect(provider.isAdopted, isFalse);
      expect(provider.isUnderTreatment, isTrue);
    });

    test('Bilinmeyen durum sahiplendirmeye uygun kabul edilmez', () async {
      repository.animal = createDetailAnimal(status: 'unknown');

      await load();

      expect(provider.isAvailable, isFalse);
      expect(provider.isAdopted, isFalse);
      expect(provider.isUnderTreatment, isFalse);
    });
  });

  // Hata yönetimi

  group('Detay hata yönetimi', () {
    test('Boş hayvan kimliği reddedilir', () async {
      await provider.loadAnimalDetail('');

      expect(provider.hasError, isTrue);
      expect(repository.animalCallCount, 0);

      expect(provider.errorMessage, 'Geçersiz hayvan bilgisi.');
    });

    test('Yalnızca boşluk içeren kimlik reddedilir', () async {
      await provider.loadAnimalDetail('   ');

      expect(provider.hasError, isTrue);
      expect(repository.animalCallCount, 0);
    });

    test('Bulunamayan hayvan için uygun hata gösterilir', () async {
      repository.animal = null;

      await load();

      expect(provider.isNotFound, isTrue);
      expect(provider.hasAnimal, isFalse);

      expect(provider.errorMessage, 'Hayvan kaydı bulunamadı.');
    });

    test('Hayvan bulunamazsa ilişkili sorgular gönderilmez', () async {
      repository.animal = null;

      await load();

      expect(repository.typeCallCount, 0);
      expect(repository.breedCallCount, 0);
      expect(repository.photoCallCount, 0);
      expect(repository.needCallCount, 0);
      expect(repository.shelterCallCount, 0);
    });

    test('Hayvan sorgusu hatası güvenli şekilde yönetilir', () async {
      repository.failAnimal = true;

      await load();

      expect(provider.hasError, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.isNotFound, isFalse);
    });

    test('Tür sorgusu hatası yönetilir', () async {
      repository.failTypes = true;

      await load();

      expect(provider.hasError, isTrue);
      expect(provider.isLoading, isFalse);
    });

    test('Irk sorgusu hatası yönetilir', () async {
      repository.failBreeds = true;

      await load();

      expect(provider.hasError, isTrue);
      expect(provider.isLoading, isFalse);
    });

    test('Fotoğraf sorgusu hatası yönetilir', () async {
      repository.failPhotos = true;

      await load();

      expect(provider.hasError, isTrue);
      expect(provider.isLoading, isFalse);
    });

    test('Bakım sorgusu hatası yönetilir', () async {
      repository.failNeeds = true;

      await load();

      expect(provider.hasError, isTrue);
      expect(provider.isLoading, isFalse);
    });

    test('Barınak sorgusu hatası yönetilir', () async {
      repository.failShelter = true;

      await load();

      expect(provider.hasError, isTrue);
      expect(provider.isLoading, isFalse);
    });

    test('Teknik hata ayrıntıları kullanıcıya gösterilmez', () async {
      repository.failAnimal = true;

      await load();

      expect(
        provider.errorMessage,
        'Hayvan bilgileri yüklenemedi. '
        'Lütfen tekrar deneyiniz.',
      );
    });

    test('Hata mesajı temizlenebilir', () async {
      repository.failAnimal = true;

      await load();

      provider.clearError();

      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('Başarısız sorgu tekrar denenebilir', () async {
      repository.failAnimal = true;

      await load();

      repository.failAnimal = false;

      await provider.retry();

      expect(provider.hasAnimal, isTrue);
      expect(provider.hasError, isFalse);
      expect(repository.animalCallCount, 2);
    });
  });

  // Yenileme ve sorgu kontrolü

  group('Yenileme ve sorgu yönetimi', () {
    test('Aynı hayvan gereksiz yere sorgulanmaz', () async {
      await load();
      await load();

      expect(repository.animalCallCount, 1);
      expect(repository.photoCallCount, 1);
    });

    test('Zorunlu yenileme tekrar sorgu gönderir', () async {
      await load();

      await provider.loadAnimalDetail('animal-1', forceRefresh: true);

      expect(repository.animalCallCount, 2);
    });

    test('Yenileme güncel hayvan bilgilerini getirir', () async {
      await load();

      repository.animal = createDetailAnimal(name: 'Boncuk');

      await provider.refreshAnimalDetail();

      expect(provider.animal?.name, 'Boncuk');
    });

    test('Başarısız yenilemede önceki bilgiler korunur', () async {
      await load();

      repository.failAnimal = true;

      await provider.refreshAnimalDetail();

      expect(provider.animal?.name, 'Pamuk');

      expect(provider.hasError, isTrue);
      expect(provider.isRefreshing, isFalse);
    });

    test('Kayıt seçilmeden yenileme sorgusu gönderilmez', () async {
      await provider.refreshAnimalDetail();

      expect(repository.animalCallCount, 0);
    });

    test('Kayıt seçilmeden tekrar deneme sorgusu gönderilmez', () async {
      await provider.retry();

      expect(repository.animalCallCount, 0);
    });

    test('Reset bütün detay bilgilerini temizler', () async {
      await load();

      provider.reset();

      expect(provider.animal, isNull);
      expect(provider.animalType, isNull);
      expect(provider.breed, isNull);
      expect(provider.photos, isEmpty);
      expect(provider.animalNeeds, isNull);
      expect(provider.shelter, isNull);
      expect(provider.currentAnimalId, isNull);
      expect(provider.hasError, isFalse);
      expect(provider.isLoading, isFalse);
    });

    test('Reset sonrasında aynı hayvan tekrar yüklenebilir', () async {
      await load();

      provider.reset();

      await load();

      expect(repository.animalCallCount, 2);
      expect(provider.hasAnimal, isTrue);
    });
  });

  // Asenkron işlem güvenliği

  group('Asenkron sorgu yönetimi', () {
    test('Sorgu devam ederken yüklenme durumu açıktır', () async {
      final completer = Completer<Animal?>();

      repository.customAnimalHandler = (_) {
        return completer.future;
      };

      final operation = load();

      expect(provider.isLoading, isTrue);

      completer.complete(createDetailAnimal());

      await operation;

      expect(provider.isLoading, isFalse);
    });

    test('Aynı hayvan için eş zamanlı sorgu engellenir', () async {
      final completer = Completer<Animal?>();

      repository.customAnimalHandler = (_) {
        return completer.future;
      };

      final first = load();

      await load();

      expect(repository.animalCallCount, 1);

      completer.complete(createDetailAnimal());

      await first;

      expect(provider.hasAnimal, isTrue);
    });

    test('Bağımsız detay sorguları paralel başlatılır', () async {
      final gate = Completer<void>();

      repository.detailGate = gate;

      final operation = load();

      await Future<void>.delayed(Duration.zero);

      expect(repository.typeCallCount, 1);
      expect(repository.breedCallCount, 1);
      expect(repository.photoCallCount, 1);
      expect(repository.needCallCount, 1);
      expect(repository.shelterCallCount, 1);

      expect(provider.isLoading, isTrue);

      gate.complete();

      await operation;

      expect(provider.hasAnimal, isTrue);
    });

    test('Eski sorgu yeni hayvan bilgisinin üzerine yazamaz', () async {
      final first = Completer<Animal?>();
      final second = Completer<Animal?>();

      repository.customAnimalHandler = (id) {
        if (id == 'animal-1') {
          return first.future;
        }

        return second.future;
      };

      final firstOperation = provider.loadAnimalDetail('animal-1');

      final secondOperation = provider.loadAnimalDetail('animal-2');

      second.complete(createDetailAnimal(id: 'animal-2', name: 'Boncuk'));

      await secondOperation;

      first.complete(createDetailAnimal(id: 'animal-1', name: 'Pamuk'));

      await firstOperation;

      expect(provider.animal?.id, 'animal-2');
      expect(provider.animal?.name, 'Boncuk');

      expect(provider.currentAnimalId, 'animal-2');
    });

    test('Reset sonrasında eski sorgu sonucu kullanılmaz', () async {
      final completer = Completer<Animal?>();

      repository.customAnimalHandler = (_) {
        return completer.future;
      };

      final operation = load();

      provider.reset();

      completer.complete(createDetailAnimal());

      await operation;

      expect(provider.hasAnimal, isFalse);
      expect(provider.currentAnimalId, isNull);
      expect(provider.isLoading, isFalse);
    });

    test('Yenileme sırasında mevcut bilgiler korunur', () async {
      await load();

      final completer = Completer<Animal?>();

      repository.customAnimalHandler = (_) {
        return completer.future;
      };

      final operation = provider.refreshAnimalDetail();

      expect(provider.isRefreshing, isTrue);
      expect(provider.isLoading, isFalse);

      expect(provider.animal?.name, 'Pamuk');

      completer.complete(createDetailAnimal(name: 'Boncuk'));

      await operation;

      expect(provider.isRefreshing, isFalse);
      expect(provider.animal?.name, 'Boncuk');
    });

    test('Dispose sonrasında bekleyen sorgu hata oluşturmaz', () async {
      final localProvider = AnimalDetailProvider(repository);

      final completer = Completer<Animal?>();

      repository.customAnimalHandler = (_) {
        return completer.future;
      };

      final operation = localProvider.loadAnimalDetail('animal-1');

      localProvider.dispose();

      completer.complete(createDetailAnimal());

      await expectLater(operation, completes);

      expect(localProvider.animal, isNull);
    });

    test('Dispose sonrasında yeni sorgu gönderilmez', () async {
      final localProvider = AnimalDetailProvider(repository);

      localProvider.dispose();

      await localProvider.loadAnimalDetail('animal-1');

      expect(repository.animalCallCount, 0);
    });
  });
}
