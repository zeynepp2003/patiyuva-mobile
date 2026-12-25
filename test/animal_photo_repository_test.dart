// P-6.10 - Hayvan fotoğrafı repository testleri

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:patiyuva_mobile/repositories/animal_photo_repository.dart';
import 'package:patiyuva_mobile/repositories/animal_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SupabaseClient client;
  late AnimalPhotoRepository repository;

  late List<http.Request> requests;

  // Geçerli 2x2 piksel PNG
  final validPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAAAAABX3VL4'
    'AAAADklEQVR42mNsYGBiYAAAApIAhOoU7S4AAAAASUVORK5CYII=',
  );

  // Geçerli 2x2 piksel JPEG
  // Geçerli 2x2 piksel JPEG
  final validJpeg = base64Decode(
    '/9j/4AAQSkZJ'
    'RgABAQAAAQAB'
    'AAD/2wBDAAgG'
    'BgcGBQgHBwcJ'
    'CQgKDBQNDAsL'
    'DBkSEw8UHRof'
    'Hh0aHBwgJC4n'
    'ICIsIxwcKDcp'
    'LDAxNDQ0Hyc5'
    'PTgyPC4zNDL/'
    'wAALCAACAAIB'
    'AREA/8QAFAAB'
    'AAAAAAAAAAAA'
    'AAAAAAAAAP/E'
    'ABQQAQAAAAAA'
    'AAAAAAAAAAAA'
    'AAD/2gAIAQEA'
    'AD8AP//Z',
  );

  setUp(() {
    requests = [];

    client = SupabaseClient(
      'https://example.invalid',
      'test-key',
      httpClient: MockClient((request) async {
        requests.add(request);

        final path = request.url.path;

        if (path.endsWith('/animal_photos')) {
          return http.Response(
            jsonEncode([
              {
                'id': 'photo-1',
                'animal_id': 'animal-1',
                'photo_path': 'shelter-1/animal-1/photo.jpg',
                'is_primary': true,
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }

        if (path.endsWith('/rpc/set_primary_animal_photo')) {
          return http.Response('', 204, request: request);
        }

        return http.Response(
          '{"message":"Beklenmeyen istek"}',
          400,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );

    repository = AnimalPhotoRepository(client, AnimalRepository(client));
  });

  tearDown(() async {
    await client.dispose();
  });

  group('Hayvan fotoğrafı doğrulama', () {
    test('Geçerli JPEG ve PNG dosyaları kabul edilir', () async {
      expect(await AnimalPhotoRepository.validatePhoto(validJpeg), 'jpg');

      expect(await AnimalPhotoRepository.validatePhoto(validPng), 'png');
    });

    test('Boş dosya reddedilir', () async {
      await expectLater(
        AnimalPhotoRepository.validatePhoto(Uint8List(0)),
        throwsA(isA<FormatException>()),
      );
    });

    test('5 MB üzerindeki dosya reddedilir', () async {
      final bytes = Uint8List(AnimalPhotoRepository.maxFileSize + 1);

      await expectLater(
        AnimalPhotoRepository.validatePhoto(bytes),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            'Fotoğraf boyutu 5 MB değerini aşamaz.',
          ),
        ),
      );
    });

    test('Desteklenmeyen dosya biçimi reddedilir', () async {
      final bytes = Uint8List.fromList(
        utf8.encode('Bu bir fotoğraf değildir.'),
      );

      await expectLater(
        AnimalPhotoRepository.validatePhoto(bytes),
        throwsA(isA<FormatException>()),
      );
    });

    test('JPEG başlığı bulunan bozuk dosya reddedilir', () async {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00, 0x01, 0x02]);

      await expectLater(
        AnimalPhotoRepository.validatePhoto(bytes),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Hayvan fotoğrafı işlemleri', () {
    test('Hayvana ait fotoğraflar doğru şekilde getirilir', () async {
      final photos = await repository.getAnimalPhotos('animal-1');

      expect(photos, hasLength(1));

      expect(photos.first.id, 'photo-1');
      expect(photos.first.animalId, 'animal-1');
      expect(photos.first.isPrimary, isTrue);

      expect(photos.first.photoPath, 'shelter-1/animal-1/photo.jpg');

      expect(requests.last.url.queryParameters['animal_id'], 'eq.animal-1');
    });

    test('Boş fotoğraf yolu reddedilir', () async {
      await expectLater(
        repository.getPhotoUrl('   '),
        throwsA(isA<FormatException>()),
      );

      expect(requests, isEmpty);
    });

    test('Boş liste için Storage isteği gönderilmez', () async {
      final result = await repository.getPhotoUrls(['', '   ']);

      expect(result, isEmpty);
      expect(requests, isEmpty);
    });

    test('Ana fotoğraf değiştirme doğru RPC ile yapılır', () async {
      await repository.setPrimaryPhoto(
        animalId: 'animal-1',
        photoId: 'photo-2',
      );

      final request = requests.last;

      expect(request.method, 'POST');

      expect(request.url.path, endsWith('/rpc/set_primary_animal_photo'));

      final body = jsonDecode(request.body);

      expect(body['p_animal_id'], 'animal-1');
      expect(body['p_photo_id'], 'photo-2');
    });
  });
}
