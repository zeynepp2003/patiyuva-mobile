// P-6.8 - Hayvan yönetimi durum yönetimi testleri

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal.dart';
import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/models/animal_page_result.dart';
import 'package:patiyuva_mobile/models/animal_type.dart';
import 'package:patiyuva_mobile/models/shelter.dart';
import 'package:patiyuva_mobile/providers/animal_management_provider.dart';
import 'package:patiyuva_mobile/repositories/animal_repository.dart';
import 'package:patiyuva_mobile/repositories/shelter_repository.dart';

// Örnek barınak

Shelter createManagementShelter(
  String id, {
  String name = 'PatiYuva Barınağı',
  int capacity = 100,
}) {
  return Shelter(
    id: id,
    name: name,
    city: 'Gaziantep',
    address: 'Şahinbey',
    phone: '00000000000',
    capacity: capacity,
    createdAt: DateTime(2026, 1, 1),
  );
}

// Örnek hayvan kartı

AnimalCardData createManagementAnimal(
  String id, {
  String shelterId = 'shelter-1',
  String name = 'Pamuk',
  String status = 'available',
}) {
  return AnimalCardData(
    animal: Animal(
      id: id,
      shelterId: shelterId,
      animalTypeId: 1,
      name: name,
      birthDate: DateTime(2024, 5, 10),
      gender: 'female',
      status: status,
      createdAt: DateTime(2026, 1, 1),
    ),
    typeName: 'Kedi',
    shelterCity: 'Gaziantep',
  );
}

// Sahte barınak repository

class FakeManagementShelterRepository extends Fake
    implements ShelterRepository {
  List<Shelter> shelters = [createManagementShelter('shelter-1')];

  int occupancy = 6;

  bool failShelters = false;
  bool failOccupancy = false;
  bool unauthorized = false;

  @override
  Future<List<Shelter>> getManagedShelters() async {
    if (unauthorized) {
      throw const ShelterAccessException();
    }

    if (failShelters) {
      throw Exception('Barınaklar yüklenemedi.');
    }

    return shelters;
  }

  @override
  Future<int> getShelterOccupancy(String shelterId) async {
    if (unauthorized) {
      throw const ShelterAccessException();
    }

    if (failOccupancy) {
      throw Exception('Doluluk bilgisi yüklenemedi.');
    }

    return occupancy;
  }
}

// Sahte hayvan repository

class FakeManagementAnimalRepository extends Fake implements AnimalRepository {
  List<AnimalCardData> items = [createManagementAnimal('animal-1')];

  int totalCount = 1;
  int callCount = 0;

  bool failAnimals = false;
  bool unauthorized = false;

  String? lastShelterId;
  String? lastSearchQuery;
  String? lastStatus;

  int? lastTypeId;
  int? lastPage;

  Future<AnimalPageResult> Function(String)? customHandler;

  @override
  Future<List<AnimalType>> getAnimalTypes() async {
    return const [
      AnimalType(id: 1, name: 'Kedi'),
      AnimalType(id: 2, name: 'Köpek'),
      AnimalType(id: 3, name: 'Kuş'),
    ];
  }

  @override
  Future<AnimalPageResult> getShelterAnimals({
    required String shelterId,
    String searchQuery = '',
    int? animalTypeId,
    String? status,
    int page = 1,
    int pageSize = 12,
  }) async {
    callCount++;

    lastShelterId = shelterId;
    lastSearchQuery = searchQuery;
    lastTypeId = animalTypeId;
    lastStatus = status;
    lastPage = page;

    if (unauthorized) {
      throw const ShelterAccessException();
    }

    if (failAnimals) {
      throw Exception('Hayvanlar yüklenemedi.');
    }

    if (customHandler != null) {
      return customHandler!(shelterId);
    }

    return AnimalPageResult(
      items: items,
      totalCount: totalCount,
      page: page,
      pageSize: pageSize,
    );
  }
}

void main() {
  late FakeManagementShelterRepository shelterRepository;
  late FakeManagementAnimalRepository animalRepository;
  late AnimalManagementProvider provider;

  setUp(() {
    shelterRepository = FakeManagementShelterRepository();

    animalRepository = FakeManagementAnimalRepository();

    provider = AnimalManagementProvider(animalRepository, shelterRepository);
  });

  tearDown(() {
    provider.dispose();
  });

  group('AnimalManagementProvider', () {
    test('Tek barınak otomatik seçilir ve veriler yüklenir', () async {
      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.isInitializing, isFalse);

      expect(provider.shelters.length, 1);
      expect(provider.selectedShelter?.id, 'shelter-1');

      expect(provider.animals.length, 1);
      expect(provider.animals.first.animal.name, 'Pamuk');

      expect(provider.animalTypes.length, 3);

      expect(provider.totalCapacity, 100);
      expect(provider.occupancy, 6);
      expect(provider.availableCapacity, 94);

      expect(provider.occupancyRatio, closeTo(0.06, 0.001));

      expect(provider.canAddAnimal, isTrue);
    });

    test('Birden fazla barınakta seçim beklenir', () async {
      shelterRepository.shelters = [
        createManagementShelter('shelter-1'),
        createManagementShelter(
          'shelter-2',
          name: 'Umut Barınağı',
          capacity: 50,
        ),
      ];

      await provider.initialize();

      expect(provider.hasMultipleShelters, isTrue);
      expect(provider.selectedShelter, isNull);
      expect(animalRepository.callCount, 0);

      await provider.selectShelter('shelter-2');

      expect(provider.selectedShelter?.name, 'Umut Barınağı');
      expect(provider.totalCapacity, 50);
      expect(animalRepository.lastShelterId, 'shelter-2');
    });

    test('Atanmamış yönetici için boş durum oluşturulur', () async {
      shelterRepository.shelters = [];

      await provider.initialize();

      expect(provider.hasNoShelters, isTrue);
      expect(provider.selectedShelter, isNull);
      expect(provider.animals, isEmpty);
      expect(provider.canAddAnimal, isFalse);
      expect(animalRepository.callCount, 0);
    });

    test('Yetkisiz barınak seçimi engellenir', () async {
      await provider.initialize();

      await expectLater(
        provider.selectShelter('other-shelter'),
        throwsA(isA<ShelterAccessException>()),
      );

      expect(provider.selectedShelter?.id, 'shelter-1');
      expect(animalRepository.callCount, 1);
    });

    test('Dolu kapasitede hayvan ekleme engellenir', () async {
      shelterRepository.occupancy = 100;

      await provider.initialize();

      expect(provider.isCapacityFull, isTrue);
      expect(provider.availableCapacity, 0);
      expect(provider.occupancyRatio, 1.0);
      expect(provider.canAddAnimal, isFalse);

      shelterRepository.occupancy = 80;

      await provider.refreshOccupancy();

      expect(provider.availableCapacity, 20);
      expect(provider.isCapacityFull, isFalse);
      expect(provider.canAddAnimal, isTrue);
    });

    test('Doluluk bilgisi alınamazsa ekleme engellenir', () async {
      shelterRepository.failOccupancy = true;

      await provider.initialize();

      expect(provider.hasOccupancy, isFalse);
      expect(provider.occupancyError, isNotNull);
      expect(provider.canAddAnimal, isFalse);

      shelterRepository.failOccupancy = false;

      await provider.refreshOccupancy();

      expect(provider.hasOccupancy, isTrue);
      expect(provider.occupancyError, isNull);
      expect(provider.canAddAnimal, isTrue);
    });

    testWidgets('Arama 400 milisaniye gecikmeli çalışır', (tester) async {
      await provider.initialize();

      final initialCount = animalRepository.callCount;

      provider.setSearchQuery('Pa');
      provider.setSearchQuery('Pam');
      provider.setSearchQuery('  Pamuk  ');

      await tester.pump(const Duration(milliseconds: 399));

      expect(animalRepository.callCount, initialCount);

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();

      expect(animalRepository.callCount, initialCount + 1);
      expect(animalRepository.lastSearchQuery, 'Pamuk');
      expect(provider.searchQuery, 'Pamuk');
    });

    test('Tür ve durum filtreleri birlikte uygulanıp temizlenir', () async {
      await provider.initialize();

      await provider.applyFilters(animalTypeId: 1, status: 'under_treatment');

      expect(provider.hasActiveFilters, isTrue);

      expect(animalRepository.lastTypeId, 1);

      expect(animalRepository.lastStatus, 'under_treatment');

      expect(provider.currentPage, 1);

      await provider.clearFilters();

      expect(provider.selectedTypeId, isNull);
      expect(provider.selectedStatus, isNull);
      expect(provider.searchQuery, isEmpty);
      expect(provider.hasActiveFilters, isFalse);

      expect(animalRepository.lastTypeId, isNull);
      expect(animalRepository.lastStatus, isNull);
    });

    test('Barınak değişiminde önceki liste ve filtreler temizlenir', () async {
      shelterRepository.shelters = [
        createManagementShelter('shelter-1'),
        createManagementShelter('shelter-2'),
      ];

      await provider.initialize();

      await provider.selectShelter('shelter-1');

      provider.setSearchQuery('Pamuk');

      await provider.applyFilters(animalTypeId: 1, status: 'available');

      animalRepository.items = [
        createManagementAnimal(
          'animal-2',
          shelterId: 'shelter-2',
          name: 'Luna',
        ),
      ];

      shelterRepository.occupancy = 15;

      await provider.selectShelter('shelter-2');

      expect(provider.searchQuery, isEmpty);
      expect(provider.selectedTypeId, isNull);
      expect(provider.selectedStatus, isNull);
      expect(provider.currentPage, 1);

      expect(provider.animals.length, 1);
      expect(provider.animals.first.animal.name, 'Luna');

      expect(provider.occupancy, 15);
    });

    test('Sayfalama ve yenileme doğru çalışır', () async {
      animalRepository.totalCount = 13;

      animalRepository.items = List.generate(
        12,
        (index) => createManagementAnimal('animal-$index'),
      );

      await provider.initialize();

      expect(provider.animals.length, 12);
      expect(provider.hasMore, isTrue);
      expect(provider.currentPage, 1);

      animalRepository.items = [createManagementAnimal('animal-12')];

      await provider.loadMoreAnimals();

      expect(provider.animals.length, 13);
      expect(provider.currentPage, 2);
      expect(provider.hasMore, isFalse);

      animalRepository.items = [createManagementAnimal('new-animal')];

      animalRepository.totalCount = 1;

      await provider.refreshAnimals();

      expect(provider.currentPage, 1);
      expect(provider.animals.length, 1);
      expect(provider.animals.first.animal.id, 'new-animal');
      expect(provider.isRefreshing, isFalse);
    });

    test('Eski sorgu yeni barınağın sonuçlarını değiştiremez', () async {
      shelterRepository.shelters = [
        createManagementShelter('shelter-1'),
        createManagementShelter('shelter-2'),
      ];

      await provider.initialize();

      final gate = Completer<AnimalPageResult>();

      animalRepository.customHandler = (shelterId) async {
        if (shelterId == 'shelter-1') {
          return gate.future;
        }

        return AnimalPageResult(
          items: [
            createManagementAnimal(
              'animal-2',
              shelterId: 'shelter-2',
              name: 'Luna',
            ),
          ],
          totalCount: 1,
          page: 1,
          pageSize: 12,
        );
      };

      final firstRequest = provider.selectShelter('shelter-1');

      await provider.selectShelter('shelter-2');

      gate.complete(
        AnimalPageResult(
          items: [createManagementAnimal('animal-1', name: 'Pamuk')],
          totalCount: 1,
          page: 1,
          pageSize: 12,
        ),
      );

      await firstRequest;

      expect(provider.selectedShelter?.id, 'shelter-2');
      expect(provider.animals.length, 1);
      expect(provider.animals.first.animal.name, 'Luna');
    });

    test('Bağlantı hatası, tekrar deneme ve yetki kaybı yönetilir', () async {
      shelterRepository.failShelters = true;

      await provider.initialize();

      expect(provider.initializationError, isNotNull);
      expect(provider.isInitializing, isFalse);

      shelterRepository.failShelters = false;

      await provider.initialize();

      expect(provider.initializationError, isNull);
      expect(provider.animals, isNotEmpty);

      animalRepository.failAnimals = true;

      await provider.refreshAnimals();

      expect(provider.animalsError, isNotNull);
      expect(provider.isRefreshing, isFalse);

      animalRepository.failAnimals = false;

      await provider.loadAnimals();

      expect(provider.animalsError, isNull);

      animalRepository.unauthorized = true;

      await provider.loadAnimals();

      expect(provider.animals, isEmpty);
      expect(provider.canAddAnimal, isFalse);

      expect(provider.animalsError, 'Bu işlem için yetkiniz bulunmamaktadır.');
    });
  });
}
