// P-6.1 - Hayvan repository birim testleri

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:patiyuva_mobile/repositories/animal_repository.dart';

void main() {
  late SupabaseClient client;
  late AnimalRepository repository;
  late List<http.Request> requests;
  late List<Map<String, dynamic>> rows;
  late int total;
  late bool fail;

  setUp(() {
    requests = [];
    rows = [];
    total = 0;
    fail = false;

    client = SupabaseClient(
      'https://example.invalid',
      'test-key',
      httpClient: MockClient((request) async {
        requests.add(request);

        if (fail) {
          return http.Response(
            '{"message":"Test error","code":"42501"}',
            403,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }

        final range = rows.isEmpty ? '*' : '0-${rows.length - 1}';

        return http.Response.bytes(
          utf8.encode(jsonEncode(rows)),
          200,
          request: request,
          headers: {
            'content-type': 'application/json',
            'content-range': '$range/$total',
          },
        );
      }),
    );

    repository = AnimalRepository(client, today: () => DateTime(2026, 12, 25));
  });

  tearDown(() async {
    await client.dispose();
  });

  group('AnimalRepository', () {
    test('Hayvan türleri doğru şekilde getirilir', () async {
      rows = [
        {'id': 1, 'name': 'Kedi'},
        {'id': 2, 'name': 'Köpek'},
      ];

      final result = await repository.getAnimalTypes();

      expect(result.length, 2);
      expect(result.first.name, 'Kedi');
      expect(result.last.name, 'Köpek');
    });

    test('Seçilen türe ait ırklar getirilir', () async {
      rows = [
        {'id': 5, 'animal_type_id': 1, 'name': 'Tekir'},
      ];

      final result = await repository.getBreedsByType(1);

      expect(result.length, 1);
      expect(result.first.name, 'Tekir');
      expect(result.first.animalTypeId, 1);

      expect(requests.single.url.queryParameters['animal_type_id'], 'eq.1');
    });

    test('Son eklenen hayvanlar 6 kayıtla sınırlandırılır', () async {
      await repository.getRecentAnimals();

      final params = requests.single.url.queryParameters;

      expect(params['limit'], '6');
      expect(params['status'], 'eq.available');
    });

    test('Birden fazla hayvan türü filtrelenebilir', () async {
      await repository.getRecentAnimals(animalTypeIds: [1, 2]);

      final params = requests.single.url.queryParameters;

      expect(params['animal_type_id'], 'in.(1,2)');
    });

    test('Boş tür listesinde sorgu gönderilmez', () async {
      final result = await repository.getRecentAnimals(animalTypeIds: []);

      expect(result, isEmpty);
      expect(requests, isEmpty);
    });

    test('Hayvan kartı ilişkili verilerle oluşturulur', () async {
      rows = [
        {
          'id': 'animal-1',
          'shelter_id': 'shelter-1',
          'animal_type_id': 1,
          'name': 'Tarçın',
          'gender': 'male',
          'status': 'available',
          'created_at': '2026-12-01T12:00:00Z',
          'animal_types': {'name': 'Kedi'},
          'shelters': {'city': 'Ankara'},
          'animal_photos': [
            {'is_primary': true, 'photo_path': 'shelter-1/animal-1/photo.jpg'},
          ],
        },
      ];

      total = 1;

      final result = await repository.getAvailableAnimalsPage();

      final card = result.items.first;

      expect(card.animal.name, 'Tarçın');
      expect(card.typeName, 'Kedi');
      expect(card.shelterCity, 'Ankara');
      expect(card.primaryPhotoPath, 'shelter-1/animal-1/photo.jpg');
    });

    test('Fotoğrafsız hayvan kartı oluşturulabilir', () async {
      rows = [
        {
          'id': 'animal-2',
          'shelter_id': 'shelter-1',
          'animal_type_id': 2,
          'name': 'Badem',
          'gender': 'female',
          'status': 'available',
          'created_at': '2026-12-01T12:00:00Z',
          'animal_types': {'name': 'Köpek'},
          'shelters': {'city': 'İstanbul'},
          'animal_photos': [],
        },
      ];

      total = 1;

      final result = await repository.getAvailableAnimalsPage();

      expect(result.items.length, 1);
      expect(result.items.first.primaryPhotoPath, isNull);
    });

    test('Arama metninin çevresindeki boşluklar temizlenir', () async {
      await repository.getAvailableAnimalsPage(searchQuery: '  Luna  ');

      expect(requests.single.url.queryParameters['name'], 'ilike.%Luna%');
    });

    test('Boş arama metninde isim filtresi uygulanmaz', () async {
      await repository.getAvailableAnimalsPage(searchQuery: '   ');

      expect(requests.single.url.queryParameters.containsKey('name'), isFalse);
    });

    test('Cinsiyet filtresi doğru uygulanır', () async {
      await repository.getAvailableAnimalsPage(gender: 'female');

      expect(requests.single.url.queryParameters['gender'], 'eq.female');
    });

    test('Minimum ve maksimum yaş filtreleri uygulanır', () async {
      await repository.getAvailableAnimalsPage(minAge: 1, maxAge: 3);

      final dates = requests.single.url.queryParametersAll['birth_date'];

      expect(dates, unorderedEquals(['lte.2025-12-25', 'gt.2022-12-25']));
    });

    test('Sıfır yaş filtresi desteklenir', () async {
      await repository.getAvailableAnimalsPage(minAge: 0, maxAge: 0);

      final dates = requests.single.url.queryParametersAll['birth_date'];

      expect(dates, unorderedEquals(['lte.2026-12-25', 'gt.2025-12-25']));
    });

    test('Geçersiz yaş aralığı reddedilir', () async {
      await expectLater(
        repository.getAvailableAnimalsPage(minAge: 5, maxAge: 2),
        throwsArgumentError,
      );

      expect(requests, isEmpty);
    });

    test('Negatif yaş değeri reddedilir', () async {
      await expectLater(
        repository.getAvailableAnimalsPage(minAge: -1),
        throwsArgumentError,
      );
    });

    test('Geçersiz sayfa numarası reddedilir', () async {
      await expectLater(
        repository.getAvailableAnimalsPage(page: 0),
        throwsArgumentError,
      );
    });

    test('Geçersiz sayfa boyutu reddedilir', () async {
      await expectLater(
        repository.getAvailableAnimalsPage(pageSize: 0),
        throwsArgumentError,
      );
    });

    test('İkinci sayfa doğru başlangıç konumunu kullanır', () async {
      total = 30;

      final result = await repository.getAvailableAnimalsPage(
        page: 2,
        pageSize: 12,
      );

      final params = requests.single.url.queryParameters;

      expect(params['offset'], '12');
      expect(params['limit'], '12');
      expect(result.totalCount, 30);
      expect(result.hasMore, isTrue);
    });

    test('Son sayfada hasMore false olur', () async {
      total = 24;

      final result = await repository.getAvailableAnimalsPage(
        page: 2,
        pageSize: 12,
      );

      expect(result.hasMore, isFalse);
    });

    test('Bulunamayan hayvan null döndürür', () async {
      final result = await repository.getAnimalById('animal-1');

      expect(result, isNull);
    });

    test('Bakım kaydı bulunmadığında null döndürür', () async {
      final result = await repository.getAnimalNeeds('animal-1');

      expect(result, isNull);
    });

    test('Barınak bulunmadığında null döndürür', () async {
      final result = await repository.getShelterById('shelter-1');

      expect(result, isNull);
    });

    test('Fotoğraf bulunmadığında boş liste döndürür', () async {
      final result = await repository.getAnimalPhotos('animal-1');

      expect(result, isEmpty);
    });

    test('Supabase hatası boş listeye dönüştürülmez', () async {
      fail = true;

      await expectLater(
        repository.getAnimalTypes(),
        throwsA(isA<PostgrestException>()),
      );
    });
  });
}
