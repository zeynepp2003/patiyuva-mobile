// P-6.11 - Hayvan silme işlemleri testleri

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/providers/animal_management_provider.dart';
import 'package:patiyuva_mobile/repositories/animal_repository.dart';

import 'animal_management_provider_test.dart'
    show
        FakeManagementAnimalRepository,
        FakeManagementShelterRepository,
        createManagementAnimal;

class FakeDeletionRepository extends FakeManagementAnimalRepository {
  AnimalDeletionStatus status = AnimalDeletionStatus.allowed;

  int deleteCount = 0;
  bool failDelete = false;

  Completer<void>? pendingDelete;

  @override
  Future<AnimalDeletionStatus> checkAnimalDeletion(String animalId) async {
    return status;
  }

  @override
  Future<void> deleteAnimal(String animalId) async {
    deleteCount++;

    if (failDelete) {
      throw const AnimalDeletionException('Silme işlemi gerçekleştirilemedi.');
    }

    if (pendingDelete != null) {
      await pendingDelete!.future;
    }

    items = items.where((item) => item.animal.id != animalId).toList();

    totalCount = items.length;
  }
}

void main() {
  late FakeDeletionRepository repository;
  late FakeManagementShelterRepository shelterRepository;
  late AnimalManagementProvider provider;

  setUp(() async {
    repository = FakeDeletionRepository();

    shelterRepository = FakeManagementShelterRepository();

    provider = AnimalManagementProvider(repository, shelterRepository);

    await provider.initialize();
  });

  tearDown(() {
    provider.dispose();
  });

  group('Hayvan silme işlemleri', () {
    test('Ön kontrol yapılmadan hayvan silinemez', () async {
      final result = await provider.deleteAnimal('animal-1');

      expect(result, isFalse);
      expect(repository.deleteCount, 0);
      expect(provider.animals, hasLength(1));
    });

    test('Başarılı silme listeyi ve doluluğu yeniler', () async {
      final initialCalls = repository.callCount;

      final status = await provider.checkAnimalDeletion('animal-1');

      expect(status, AnimalDeletionStatus.allowed);
      expect(provider.canDeleteAnimal, isTrue);

      shelterRepository.occupancy = 5;

      final result = await provider.deleteAnimal('animal-1');

      expect(result, isTrue);
      expect(repository.deleteCount, 1);
      expect(provider.animals, isEmpty);
      expect(provider.totalCount, 0);
      expect(provider.occupancy, 5);
      expect(repository.callCount, greaterThan(initialCalls));
      expect(provider.isDeleting, isFalse);
      expect(provider.deletionError, isNull);
    });

    test('Silme engelleri bulunan hayvanlar korunur', () async {
      const blockedStatuses = [
        AnimalDeletionStatus.unauthorized,
        AnimalDeletionStatus.adopted,
        AnimalDeletionStatus.hasHistory,
        AnimalDeletionStatus.hasPhotos,
        AnimalDeletionStatus.notFound,
      ];

      for (final status in blockedStatuses) {
        repository.status = status;

        final result = await provider.checkAnimalDeletion('animal-1');

        expect(result, status);
        expect(provider.canDeleteAnimal, isFalse);
        expect(provider.deletionError, isNotNull);

        expect(await provider.deleteAnimal('animal-1'), isFalse);
      }

      expect(repository.deleteCount, 0);
      expect(provider.animals, hasLength(1));
    });

    test('Başka barınağa ait hayvan silinemez', () async {
      repository.items = [
        createManagementAnimal('animal-2', shelterId: 'shelter-2'),
      ];

      await provider.refreshAnimals();

      final status = await provider.checkAnimalDeletion('animal-2');

      expect(status, AnimalDeletionStatus.notFound);

      expect(await provider.deleteAnimal('animal-2'), isFalse);

      expect(repository.deleteCount, 0);
    });

    test('Tekrarlanan silme isteği engellenir', () async {
      await provider.checkAnimalDeletion('animal-1');

      repository.pendingDelete = Completer<void>();

      final firstRequest = provider.deleteAnimal('animal-1');

      expect(provider.isDeleting, isTrue);

      final secondRequest = await provider.deleteAnimal('animal-1');

      expect(secondRequest, isFalse);
      expect(repository.deleteCount, 1);

      repository.pendingDelete!.complete();

      expect(await firstRequest, isTrue);
      expect(provider.isDeleting, isFalse);
    });

    test('Silme hatasında mevcut liste korunur', () async {
      repository.failDelete = true;

      await provider.checkAnimalDeletion('animal-1');

      final result = await provider.deleteAnimal('animal-1');

      expect(result, isFalse);
      expect(provider.animals, hasLength(1));
      expect(provider.animals.first.animal.id, 'animal-1');
      expect(provider.deletionError, isNotNull);
      expect(provider.isDeleting, isFalse);
    });
  });
}
