// P-6.8 - Barınak yönetimi repository testleri

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:patiyuva_mobile/repositories/animal_repository.dart';
import 'package:patiyuva_mobile/repositories/shelter_repository.dart';

void main() {
  late SupabaseClient client;
  late ShelterRepository shelterRepository;
  late AnimalRepository animalRepository;

  late List<http.Request> requests;

  late String role;
  late bool hasMembership;
  late bool fail;
  late int occupancy;
  late int total;

  late List<Map<String, dynamic>> memberships;
  late List<Map<String, dynamic>> animals;

  // Örnek barınak üyeliği

  Map<String, dynamic> createMembership(
    String id,
    String name, {
    int capacity = 100,
  }) {
    return {
      'id': 'member-$id',
      'shelter_id': id,
      'user_id': 'manager-1',
      'joined_at': '2026-01-01T12:00:00Z',
      'shelters': {
        'id': id,
        'name': name,
        'city': 'Gaziantep',
        'address': 'Şahinbey',
        'phone': '00000000000',
        'capacity': capacity,
        'created_at': '2026-01-01T12:00:00Z',
      },
    };
  }

  // Örnek hayvan kaydı

  Map<String, dynamic> createAnimal(String status) {
    return {
      'id': 'animal-1',
      'shelter_id': 'shelter-1',
      'animal_type_id': 1,
      'name': 'Pamuk',
      'gender': 'female',
      'status': status,
      'created_at': '2026-01-01T12:00:00Z',
      'animal_types': {'name': 'Kedi'},
      'shelters': {'city': 'Gaziantep'},
      'animal_photos': [],
    };
  }

  // Kontrollü HTTP yanıtı

  http.Response response(
    http.Request request,
    Object data, {
    int statusCode = 200,
    int? count,
  }) {
    return http.Response.bytes(
      utf8.encode(jsonEncode(data)),
      statusCode,
      request: request,
      headers: {
        'content-type': 'application/json',
        if (count != null) 'content-range': count == 0 ? '*/0' : '0-0/$count',
      },
    );
  }

  // Sahte oturum oluşturur.

  Future<void> signIn() async {
    await client.auth.signInWithPassword(
      email: 'manager@example.com',
      password: 'Test12345',
    );

    requests.clear();
  }

  setUp(() {
    requests = [];

    role = 'shelter_manager';
    hasMembership = true;
    fail = false;
    occupancy = 6;
    total = 0;

    memberships = [createMembership('shelter-1', 'PatiYuva Barınağı')];

    animals = [];

    client = SupabaseClient(
      'https://example.invalid',
      'test-key',
      httpClient: MockClient((request) async {
        requests.add(request);

        final path = request.url.path;
        final params = request.url.queryParameters;

        // Sahte kimlik doğrulama yanıtı

        if (path.endsWith('/auth/v1/token')) {
          return response(request, {
            'access_token': 'test-access-token',
            'refresh_token': 'test-refresh-token',
            'token_type': 'bearer',
            'expires_in': 3600,
            'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
            'user': {
              'id': 'manager-1',
              'aud': 'authenticated',
              'role': 'authenticated',
              'email': 'manager@example.com',
              'app_metadata': {'provider': 'email'},
              'user_metadata': {},
              'created_at': '2026-01-01T12:00:00Z',
            },
          });
        }

        // Bağlantı hatası

        if (fail) {
          throw http.ClientException('Bağlantı kurulamadı.');
        }

        // Kullanıcı profili ve rolü

        if (path.endsWith('/profiles')) {
          return response(request, [
            {
              'id': 'manager-1',
              'roles': {'name': role},
            },
          ]);
        }

        // Barınak üyelikleri

        if (path.endsWith('/shelter_members')) {
          if (params.containsKey('shelter_id')) {
            return response(
              request,
              hasMembership
                  ? [
                      {'id': 'member-1'},
                    ]
                  : [],
            );
          }

          return response(request, memberships);
        }

        // Hayvan sayısı ve hayvan listesi

        if (path.endsWith('/animals')) {
          if (request.method == 'HEAD') {
            return http.Response(
              '',
              200,
              request: request,
              headers: {
                'content-type': 'application/json',
                'content-range': '*/$occupancy',
              },
            );
          }

          return response(request, animals, count: total);
        }

        return response(request, {
          'message': 'Beklenmeyen sorgu',
        }, statusCode: 404);
      }),
    );

    shelterRepository = ShelterRepository(client);
    animalRepository = AnimalRepository(client);
  });

  tearDown(() async {
    await client.dispose();
  });

  group('ShelterRepository', () {
    test('Oturum olmadan yönetim verilerine erişilemez', () async {
      await expectLater(
        shelterRepository.getManagedShelters(),
        throwsA(isA<ShelterAccessException>()),
      );

      expect(requests, isEmpty);
    });

    test('Yöneticinin barınakları alfabetik sıralanır', () async {
      await signIn();

      memberships = [
        createMembership('shelter-1', 'Zeytin Barınağı'),
        createMembership('shelter-2', 'Ada Barınağı'),
      ];

      final result = await shelterRepository.getManagedShelters();

      expect(result.length, 2);

      expect(result.first.name, 'Ada Barınağı');
      expect(result.last.name, 'Zeytin Barınağı');

      expect(result.first.capacity, 100);

      final membershipRequest = requests.last;

      expect(membershipRequest.url.queryParameters['user_id'], 'eq.manager-1');
    });

    test('Atanmamış yönetici için boş liste döner', () async {
      await signIn();

      memberships = [];

      final result = await shelterRepository.getManagedShelters();

      expect(result, isEmpty);
    });

    test('Yönetici olmayan roller yönetim yetkisi kazanamaz', () async {
      await signIn();

      for (final currentRole in ['user', 'volunteer', 'veterinarian']) {
        role = currentRole;

        await expectLater(
          shelterRepository.getManagedShelters(),
          throwsA(isA<ShelterAccessException>()),
        );
      }

      expect(
        requests.any(
          (request) => request.url.path.endsWith('/shelter_members'),
        ),
        isFalse,
      );
    });

    test('Üyelik bulunmayan barınağa erişim engellenir', () async {
      await signIn();

      hasMembership = false;

      await expectLater(
        shelterRepository.getShelterOccupancy('shelter-2'),
        throwsA(isA<ShelterAccessException>()),
      );

      await expectLater(
        animalRepository.getShelterAnimals(shelterId: 'shelter-2'),
        throwsA(isA<ShelterAccessException>()),
      );

      expect(
        requests.any((request) => request.url.path.endsWith('/animals')),
        isFalse,
      );
    });

    test('Doluluk hesabı yalnızca aktif hayvanları sorgular', () async {
      await signIn();

      occupancy = 6;

      final result = await shelterRepository.getShelterOccupancy('shelter-1');

      expect(result, 6);

      final request = requests.last;

      expect(request.method, 'HEAD');

      expect(request.url.queryParameters['shelter_id'], 'eq.shelter-1');

      expect(
        request.url.queryParameters['status'],
        'in.("available","under_treatment")',
      );

      expect(request.url.queryParameters['status'], isNot(contains('adopted')));
    });

    test('Bağlantı hatası sonrasında tekrar sorgu yapılabilir', () async {
      await signIn();

      fail = true;

      await expectLater(
        shelterRepository.getManagedShelters(),
        throwsA(isA<Exception>()),
      );

      fail = false;

      final result = await shelterRepository.getManagedShelters();

      expect(result.length, 1);
      expect(result.first.name, 'PatiYuva Barınağı');
    });
  });

  group('AnimalRepository - Hayvan yönetimi', () {
    test('Bütün hayvan durumları listelenebilir', () async {
      await signIn();

      animals = [
        createAnimal('available'),
        {...createAnimal('under_treatment'), 'id': 'animal-2'},
        {...createAnimal('adopted'), 'id': 'animal-3'},
      ];

      total = 3;

      final result = await animalRepository.getShelterAnimals(
        shelterId: 'shelter-1',
      );

      expect(result.items.length, 3);

      expect(result.items[0].animal.status, 'available');
      expect(result.items[1].animal.status, 'under_treatment');
      expect(result.items[2].animal.status, 'adopted');

      final params = requests.last.url.queryParameters;

      expect(params['shelter_id'], 'eq.shelter-1');
      expect(params.containsKey('status'), isFalse);
      expect(params['limit'], '12');
    });

    test('Arama, tür, durum ve sayfalama birlikte uygulanır', () async {
      await signIn();

      animals = [createAnimal('available')];
      total = 30;

      final result = await animalRepository.getShelterAnimals(
        shelterId: 'shelter-1',
        searchQuery: '  Pamuk  ',
        animalTypeId: 1,
        status: 'available',
        page: 2,
        pageSize: 12,
      );

      final params = requests.last.url.queryParameters;

      expect(params['name'], 'ilike.%Pamuk%');
      expect(params['animal_type_id'], 'eq.1');
      expect(params['status'], 'eq.available');
      expect(params['shelter_id'], 'eq.shelter-1');

      expect(params['offset'], '12');
      expect(params['limit'], '12');

      expect(result.page, 2);
      expect(result.pageSize, 12);
      expect(result.totalCount, 30);
      expect(result.hasMore, isTrue);
    });

    test('Geçersiz parametrelerle sorgu gönderilmez', () async {
      await signIn();

      await expectLater(
        animalRepository.getShelterAnimals(shelterId: ''),
        throwsA(isA<ShelterAccessException>()),
      );

      await expectLater(
        animalRepository.getShelterAnimals(shelterId: 'shelter-1', page: 0),
        throwsArgumentError,
      );

      await expectLater(
        animalRepository.getShelterAnimals(
          shelterId: 'shelter-1',
          animalTypeId: -1,
        ),
        throwsArgumentError,
      );

      await expectLater(
        animalRepository.getShelterAnimals(
          shelterId: 'shelter-1',
          status: 'invalid',
        ),
        throwsArgumentError,
      );

      expect(requests, isEmpty);
    });
  });
}
