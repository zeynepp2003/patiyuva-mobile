// P-7.2 - Favori repository birim testleri

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:patiyuva_mobile/repositories/favorite_repository.dart';

void main() {
  late SupabaseClient client;
  late FavoriteRepository repository;
  late List<http.Request> requests;
  late List<Map<String, dynamic>> rows;

  String? errorCode;
  bool timeout = false;
  bool connectionError = false;

  const userId = '11111111-1111-4111-8111-111111111111';
  const animalId = '22222222-2222-4222-8222-222222222222';
  const secondAnimalId = '33333333-3333-4333-8333-333333333333';

  http.Response response(
    http.Request request,
    Object data, {
    int statusCode = 200,
  }) {
    return http.Response.bytes(
      utf8.encode(jsonEncode(data)),
      statusCode,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }

  Future<void> signIn() async {
    await client.auth.signInWithPassword(
      email: 'user@example.com',
      password: 'Test12345',
    );
  }

  Map<String, dynamic> createFavorite({
    String status = 'available',
    bool hasPhoto = true,
  }) {
    return {
      'id': 'favorite-1',
      'created_at': '2026-12-26T12:00:00Z',
      'animals': {
        'id': animalId,
        'shelter_id': 'shelter-1',
        'animal_type_id': 1,
        'name': 'Pamuk',
        'gender': 'female',
        'status': status,
        'created_at': '2026-12-25T12:00:00Z',
        'animal_types': {'name': 'Kedi'},
        'shelters': {'city': 'Gaziantep'},
        'animal_photos': [
          if (hasPhoto)
            {'photo_path': 'shelter-1/animal-1/photo.jpg', 'is_primary': true},
        ],
      },
    };
  }

  setUp(() {
    requests = [];
    rows = [];
    errorCode = null;
    timeout = false;
    connectionError = false;

    client = SupabaseClient(
      'https://example.invalid',
      'test-key',
      httpClient: MockClient((request) async {
        final path = request.url.path;
        final params = request.url.queryParameters;

        if (path.endsWith('/auth/v1/token')) {
          return response(request, {
            'access_token': 'test-access-token',
            'refresh_token': 'test-refresh-token',
            'token_type': 'bearer',
            'expires_in': 3600,
            'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
            'user': {
              'id': userId,
              'aud': 'authenticated',
              'role': 'authenticated',
              'email': 'user@example.com',
              'app_metadata': {'provider': 'email'},
              'user_metadata': {},
              'created_at': '2026-01-01T12:00:00Z',
            },
          });
        }

        requests.add(request);

        if (timeout) {
          throw TimeoutException('Zaman aşımı');
        }

        if (connectionError) {
          throw http.ClientException('Bağlantı kurulamadı.');
        }

        if (errorCode != null) {
          return response(request, {
            'code': errorCode,
            'message': 'Test error',
            'details': null,
            'hint': null,
          }, statusCode: errorCode == '42501' ? 403 : 409);
        }

        if (request.method == 'GET') {
          if (params['select'] == 'animal_id') {
            final cursor = params['animal_id'];

            final filtered = rows
                .where((row) {
                  if (cursor == null) return true;

                  final lastId = cursor.substring(3);

                  return (row['animal_id'] as String).compareTo(lastId) > 0;
                })
                .take(500)
                .toList();

            return response(request, filtered);
          }

          return response(request, rows);
        }

        return http.Response(
          '',
          request.method == 'POST' ? 201 : 204,
          request: request,
        );
      }),
    );

    repository = FavoriteRepository(client);
  });

  tearDown(() async {
    await client.dispose();
  });

  group('Favori kimlikleri', () {
    test('Favori hayvan kimlikleri getirilir', () async {
      await signIn();

      rows = [
        {'animal_id': animalId},
        {'animal_id': secondAnimalId},
      ];

      final result = await repository.getFavoriteAnimalIds();

      expect(result, {animalId, secondAnimalId});
    });

    test('Favori bulunmadığında boş küme döner', () async {
      await signIn();

      final result = await repository.getFavoriteAnimalIds();

      expect(result, isEmpty);
    });

    test('Yalnızca aktif kullanıcının favorileri sorgulanır', () async {
      await signIn();

      await repository.getFavoriteAnimalIds();

      final params = requests.single.url.queryParameters;

      expect(params['user_id'], 'eq.$userId');
      expect(params['select'], 'animal_id');
      expect(requests.single.url.path, '/rest/v1/favorites');
    });

    test('500 üzerindeki favori kimlikleri eksiksiz alınır', () async {
      await signIn();

      rows = List.generate(
        501,
        (index) => {'animal_id': 'animal-${index.toString().padLeft(4, '0')}'},
      );

      final result = await repository.getFavoriteAnimalIds();

      expect(result.length, 501);
      expect(requests.length, 3);
      expect(requests[1].url.queryParameters['animal_id'], 'gt.animal-0499');
    });
  });

  group('Favori hayvanları listeleme', () {
    test('Favori hayvan bilgileri doğru oluşturulur', () async {
      await signIn();

      rows = [createFavorite()];

      final result = await repository.getFavoriteAnimals();

      expect(result.length, 1);
      expect(result.first.animal.name, 'Pamuk');
      expect(result.first.typeName, 'Kedi');
      expect(result.first.shelterCity, 'Gaziantep');
      expect(result.first.primaryPhotoPath, 'shelter-1/animal-1/photo.jpg');
    });

    test('Boş favori listesi desteklenir', () async {
      await signIn();

      final result = await repository.getFavoriteAnimals();

      expect(result, isEmpty);
    });

    test('Fotoğrafsız hayvan listede korunur', () async {
      await signIn();

      rows = [createFavorite(hasPhoto: false)];

      final result = await repository.getFavoriteAnimals();

      expect(result.length, 1);
      expect(result.first.primaryPhotoPath, isNull);
    });

    test('Sahiplendirilen favori hayvan korunur', () async {
      await signIn();

      rows = [createFavorite(status: 'adopted')];

      final result = await repository.getFavoriteAnimals();

      expect(result.first.animal.status, 'adopted');
    });

    test('Varsayılan sayfa boyutu 12 olur', () async {
      await signIn();

      await repository.getFavoriteAnimals();

      final params = requests.single.url.queryParameters;

      expect(params['limit'], '12');
      expect(params['offset'], '0');
      expect(params['user_id'], 'eq.$userId');
    });

    test('İkinci sayfa doğru başlangıç değerini kullanır', () async {
      await signIn();

      await repository.getFavoriteAnimals(page: 2);

      final params = requests.single.url.queryParameters;

      expect(params['offset'], '12');
      expect(params['limit'], '12');
    });

    test('Favoriler eklenme tarihine göre sıralanır', () async {
      await signIn();

      await repository.getFavoriteAnimals();

      final order = requests.single.url.queryParameters['order'];

      expect(order, contains('created_at.desc'));
      expect(order, contains('id.asc'));
    });

    test('Geçersiz sayfa numarası reddedilir', () async {
      await signIn();

      await expectLater(
        repository.getFavoriteAnimals(page: 0),
        throwsArgumentError,
      );

      expect(requests, isEmpty);
    });

    test('Geçersiz sayfa boyutu reddedilir', () async {
      await signIn();

      await expectLater(
        repository.getFavoriteAnimals(pageSize: 0),
        throwsArgumentError,
      );

      expect(requests, isEmpty);
    });
  });

  group('Favorilere ekleme ve çıkarma', () {
    test('Favori kaydı doğru kullanıcıyla oluşturulur', () async {
      await signIn();

      await repository.addFavorite(animalId);

      final request = requests.single;
      final body = jsonDecode(request.body);

      expect(request.method, 'POST');
      expect(request.url.path, '/rest/v1/favorites');

      expect(body, {'user_id': userId, 'animal_id': animalId});
    });

    test('Favori silinirken kullanıcı ve hayvan kontrol edilir', () async {
      await signIn();

      await repository.removeFavorite(animalId);

      final request = requests.single;
      final params = request.url.queryParameters;

      expect(request.method, 'DELETE');
      expect(request.url.path, '/rest/v1/favorites');
      expect(params['user_id'], 'eq.$userId');
      expect(params['animal_id'], 'eq.$animalId');
    });

    test('Boş hayvan kimliği reddedilir', () async {
      await signIn();

      await expectLater(
        repository.addFavorite('   '),
        throwsA(isA<FavoriteException>()),
      );

      expect(requests, isEmpty);
    });

    test('Geçersiz UUID ile silme yapılamaz', () async {
      await signIn();

      await expectLater(
        repository.removeFavorite('invalid-id'),
        throwsA(isA<FavoriteException>()),
      );

      expect(requests, isEmpty);
    });

    test('Hayvan kimliğinin çevresindeki boşluklar temizlenir', () async {
      await signIn();

      await repository.addFavorite('  $animalId  ');

      final body = jsonDecode(requests.single.body);

      expect(body['animal_id'], animalId);
    });
  });

  group('Oturum ve hata yönetimi', () {
    test('Oturumsuz kullanıcı favori ekleyemez', () async {
      await expectLater(
        repository.addFavorite(animalId),
        throwsA(isA<FavoriteException>()),
      );

      expect(requests, isEmpty);
    });

    test('Oturumsuz kullanıcı favorileri listeleyemez', () async {
      await expectLater(
        repository.getFavoriteAnimals(),
        throwsA(isA<FavoriteException>()),
      );

      expect(requests, isEmpty);
    });

    test('Oturumsuz kullanıcı favori silemez', () async {
      await expectLater(
        repository.removeFavorite(animalId),
        throwsA(isA<FavoriteException>()),
      );

      expect(requests, isEmpty);
    });

    test('Tekrarlanan favori kaydı yönetilir', () async {
      await signIn();

      errorCode = '23505';

      await expectLater(
        repository.addFavorite(animalId),
        throwsA(
          isA<FavoriteException>().having(
            (error) => error.message,
            'message',
            'Bu hayvan zaten favorilerinizde.',
          ),
        ),
      );
    });

    test('Yetkisiz işlem hatası yönetilir', () async {
      await signIn();

      errorCode = '42501';

      await expectLater(
        repository.addFavorite(animalId),
        throwsA(
          isA<FavoriteException>().having(
            (error) => error.message,
            'message',
            'Bu işlem için yetkiniz bulunmamaktadır.',
          ),
        ),
      );
    });

    test('Silinmiş hayvan kaydı hatası yönetilir', () async {
      await signIn();

      errorCode = '23503';

      await expectLater(
        repository.addFavorite(animalId),
        throwsA(
          isA<FavoriteException>().having(
            (error) => error.message,
            'message',
            'Hayvan kaydı bulunamadı.',
          ),
        ),
      );
    });

    test('Zaman aşımı hatası yönetilir', () async {
      await signIn();

      timeout = true;

      await expectLater(
        repository.getFavoriteAnimals(),
        throwsA(isA<FavoriteException>()),
      );
    });

    test('Bağlantı hatası boş listeye dönüştürülmez', () async {
      await signIn();

      connectionError = true;

      await expectLater(
        repository.getFavoriteAnimals(),
        throwsA(isA<FavoriteException>()),
      );
    });
  });
}
