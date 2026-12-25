// P-6.9 - Hayvan formu durum yönetimi testleri

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/models/animal.dart';
import 'package:patiyuva_mobile/models/animal_need.dart';
import 'package:patiyuva_mobile/models/breed.dart';
import 'package:patiyuva_mobile/providers/animal_form_provider.dart';

import 'animal_management_provider_test.dart'
    show
        FakeManagementAnimalRepository,
        FakeManagementShelterRepository,
        createManagementAnimal;

class FakeAnimalFormRepository extends FakeManagementAnimalRepository {
  int createCount = 0;
  int updateCount = 0;

  bool failSave = false;

  String? savedName;
  String? savedAnimalId;
  int? savedMinutes;

  Completer<String>? saveCompleter;
  Completer<List<Breed>>? delayedBreeds;

  @override
  Future<List<Breed>> getBreedsByType(int animalTypeId) async {
    if (animalTypeId == 1 && delayedBreeds != null) {
      return delayedBreeds!.future;
    }

    if (animalTypeId == 1) {
      return const [Breed(id: 1, animalTypeId: 1, name: 'Tekir')];
    }

    if (animalTypeId == 2) {
      return const [Breed(id: 2, animalTypeId: 2, name: 'Labrador')];
    }

    return [];
  }

  @override
  Future<Animal?> getAnimalById(String animalId) async {
    return createManagementAnimal(animalId).animal;
  }

  @override
  Future<AnimalNeed?> getAnimalNeeds(String animalId) async {
    return AnimalNeed(
      id: 'need-1',
      animalId: animalId,
      apartmentFriendly: true,
      needsGarden: false,
      childFriendly: true,
      petFriendly: false,
      requiredDailyMinutes: 30,
      requiresExperience: false,
    );
  }

  @override
  Future<String> createAnimal({
    required String shelterId,
    required int animalTypeId,
    int? breedId,
    required String name,
    DateTime? birthDate,
    required String gender,
    String? description,
    required bool apartmentFriendly,
    required bool needsGarden,
    required bool childFriendly,
    required bool petFriendly,
    required int requiredDailyMinutes,
    required bool requiresExperience,
  }) async {
    createCount++;

    savedName = name;
    savedMinutes = requiredDailyMinutes;

    if (failSave) {
      throw Exception('Kayıt başarısız.');
    }

    if (saveCompleter != null) {
      return saveCompleter!.future;
    }

    return 'new-animal-id';
  }

  @override
  Future<void> updateAnimal({
    required String animalId,
    required int animalTypeId,
    int? breedId,
    required String name,
    DateTime? birthDate,
    required String gender,
    String? description,
    required bool apartmentFriendly,
    required bool needsGarden,
    required bool childFriendly,
    required bool petFriendly,
    required int requiredDailyMinutes,
    required bool requiresExperience,
  }) async {
    updateCount++;

    savedAnimalId = animalId;
    savedName = name;
    savedMinutes = requiredDailyMinutes;

    if (failSave) {
      throw Exception('Güncelleme başarısız.');
    }
  }
}

void main() {
  late FakeAnimalFormRepository animalRepository;
  late FakeManagementShelterRepository shelterRepository;
  late AnimalFormProvider provider;

  setUp(() {
    animalRepository = FakeAnimalFormRepository();

    shelterRepository = FakeManagementShelterRepository();

    provider = AnimalFormProvider(
      animalRepository,
      shelterRepository,
      shelterId: 'shelter-1',
    );
  });

  tearDown(() {
    provider.dispose();
  });

  Future<void> prepareValidForm() async {
    await provider.initialize();

    provider.setName('Pamuk');

    await provider.selectAnimalType(1);

    provider.selectBreed(1);
    provider.setGender('female');

    provider.updateAnimalNeeds(
      apartmentFriendly: true,
      childFriendly: true,
      dailyMinutes: '30',
    );
  }

  Future<void> prepareEditForm() async {
    provider.dispose();

    provider = AnimalFormProvider(
      animalRepository,
      shelterRepository,
      shelterId: 'shelter-1',
      animalId: 'animal-1',
    );

    await provider.initialize();
  }

  group('Hayvan formu', () {
    test('Ekleme formu başlangıç bilgilerini yükler', () async {
      await provider.initialize();

      expect(provider.isEditMode, isFalse);
      expect(provider.isInitialized, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.shelter?.id, 'shelter-1');
      expect(provider.animalTypes, hasLength(3));
      expect(provider.status, 'available');
      expect(provider.name, isEmpty);
      expect(provider.hasChanges, isFalse);
      expect(provider.error, isNull);
    });

    test('Düzenleme formu mevcut bilgileri yükler', () async {
      await prepareEditForm();

      expect(provider.isEditMode, isTrue);
      expect(provider.name, 'Pamuk');
      expect(provider.selectedTypeId, 1);
      expect(provider.gender, 'female');
      expect(provider.birthDate, DateTime(2024, 5, 10));
      expect(provider.apartmentFriendly, isTrue);
      expect(provider.childFriendly, isTrue);
      expect(provider.dailyMinutes, '30');
      expect(provider.hasChanges, isFalse);
    });

    test('Tür değiştiğinde önceki ırk temizlenir', () async {
      await provider.initialize();

      await provider.selectAnimalType(1);

      provider.selectBreed(1);

      expect(provider.breeds.first.name, 'Tekir');
      expect(provider.selectedBreedId, 1);

      await provider.selectAnimalType(2);

      expect(provider.selectedTypeId, 2);
      expect(provider.selectedBreedId, isNull);
      expect(provider.breeds.first.name, 'Labrador');
    });

    test('Eski ırk sorgusu yeni seçimi değiştiremez', () async {
      await provider.initialize();

      final completer = Completer<List<Breed>>();

      animalRepository.delayedBreeds = completer;

      final firstRequest = provider.selectAnimalType(1);

      await provider.selectAnimalType(2);

      completer.complete(const [Breed(id: 1, animalTypeId: 1, name: 'Tekir')]);

      await firstRequest;

      expect(provider.selectedTypeId, 2);
      expect(provider.breeds.single.name, 'Labrador');
      expect(provider.isLoadingBreeds, isFalse);
    });

    test('Geçersiz bilgilerle kayıt oluşturulamaz', () async {
      await provider.initialize();

      expect(await provider.saveAnimal(), isNull);
      expect(provider.error, isNotNull);

      await prepareValidForm();

      provider.setBirthDate(DateTime.now().add(const Duration(days: 2)));

      expect(await provider.saveAnimal(), isNull);

      provider.setBirthDate(null);

      provider.updateAnimalNeeds(dailyMinutes: '1441');

      expect(await provider.saveAnimal(), isNull);

      expect(animalRepository.createCount, 0);
    });

    test('Geçerli hayvan ve bakım bilgileri kaydedilir', () async {
      await prepareValidForm();

      expect(provider.hasChanges, isTrue);

      final result = await provider.saveAnimal();

      expect(result, 'new-animal-id');
      expect(animalRepository.createCount, 1);
      expect(animalRepository.savedName, 'Pamuk');
      expect(animalRepository.savedMinutes, 30);
      expect(provider.hasChanges, isFalse);
      expect(provider.isSaving, isFalse);
      expect(provider.error, isNull);
    });

    test('Dolu barınakta yeni hayvan eklenemez', () async {
      shelterRepository.occupancy = 100;

      await prepareValidForm();

      final result = await provider.saveAnimal();

      expect(result, isNull);
      expect(provider.error, 'Barınak kapasitesi dolmuştur.');
      expect(animalRepository.createCount, 0);
      expect(provider.hasChanges, isTrue);
    });

    test('Dolu barınakta mevcut hayvan düzenlenebilir', () async {
      shelterRepository.occupancy = 100;

      await prepareEditForm();

      provider.setName('Minnoş');

      provider.updateAnimalNeeds(dailyMinutes: '45');

      final result = await provider.saveAnimal();

      expect(result, 'animal-1');
      expect(animalRepository.updateCount, 1);
      expect(animalRepository.createCount, 0);
      expect(animalRepository.savedName, 'Minnoş');
      expect(animalRepository.savedMinutes, 45);
      expect(provider.hasChanges, isFalse);
    });

    test('Yetkisiz erişimde form başlatılamaz', () async {
      shelterRepository.unauthorized = true;

      await provider.initialize();

      expect(provider.isInitialized, isFalse);

      expect(provider.error, 'Bu işlem için yetkiniz bulunmamaktadır.');

      expect(await provider.saveAnimal(), isNull);
      expect(animalRepository.createCount, 0);
    });

    test('Tekrarlanan kayıt engellenir ve hatada bilgiler korunur', () async {
      await prepareValidForm();

      final completer = Completer<String>();

      animalRepository.saveCompleter = completer;

      final firstSave = provider.saveAnimal();

      expect(provider.isSaving, isTrue);

      final secondSave = await provider.saveAnimal();

      expect(secondSave, isNull);

      completer.complete('new-animal-id');

      expect(await firstSave, 'new-animal-id');
      expect(animalRepository.createCount, 1);

      animalRepository.saveCompleter = null;
      animalRepository.failSave = true;

      provider.setName('Boncuk');

      final failedSave = await provider.saveAnimal();

      expect(failedSave, isNull);
      expect(provider.name, 'Boncuk');
      expect(provider.dailyMinutes, '30');
      expect(provider.hasChanges, isTrue);
      expect(provider.isSaving, isFalse);
      expect(provider.error, isNotNull);

      provider.clearError();

      expect(provider.error, isNull);
    });
  });
}
