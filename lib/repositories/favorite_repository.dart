// P-7.2 - Favori veri erişim katmanı

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/animal_card_data.dart';

// Favori işlemlerine özel hata sınıfı

class FavoriteException implements Exception {
  final String message;

  const FavoriteException(this.message);

  @override
  String toString() => message;
}

class FavoriteRepository {
  final SupabaseClient _client;

  FavoriteRepository(this._client);

  // Aktif kullanıcı oturumunu doğrular.

  String _requireUserId() {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw const FavoriteException(
        'Oturumunuz sona ermiştir. Lütfen tekrar giriş yapınız.',
      );
    }

    return user.id;
  }

  // Hayvan kimliğini doğrular.

  String _validateAnimalId(String animalId) {
    final id = animalId.trim();

    final uuidPattern = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );

    if (!uuidPattern.hasMatch(id)) {
      throw const FavoriteException('Geçersiz hayvan kimliği.');
    }

    return id;
  }

  // Veritabanı hatalarını kullanıcı mesajlarına dönüştürür.

  FavoriteException _mapError(Object error, String fallback) {
    if (error is FavoriteException) {
      return error;
    }

    if (error is AuthException) {
      return const FavoriteException(
        'Oturumunuz sona ermiştir. Lütfen tekrar giriş yapınız.',
      );
    }

    if (error is PostgrestException) {
      return switch (error.code) {
        '23505' => const FavoriteException('Bu hayvan zaten favorilerinizde.'),
        '23503' => const FavoriteException('Hayvan kaydı bulunamadı.'),
        '42501' => const FavoriteException(
          'Bu işlem için yetkiniz bulunmamaktadır.',
        ),
        '22P02' => const FavoriteException('Geçersiz hayvan kimliği.'),
        'PGRST301' => const FavoriteException(
          'Oturumunuz sona ermiştir. Lütfen tekrar giriş yapınız.',
        ),
        _ => FavoriteException(fallback),
      };
    }

    if (error is TimeoutException) {
      return const FavoriteException('İnternet bağlantınızı kontrol ediniz.');
    }

    return FavoriteException(fallback);
  }

  // Kullanıcının favori hayvan kimliklerini getirir.

  Future<Set<String>> getFavoriteAnimalIds() async {
    final userId = _requireUserId();

    const batchSize = 500;

    final ids = <String>{};

    String? lastAnimalId;

    try {
      while (true) {
        var query = _client
            .from('favorites')
            .select('animal_id')
            .eq('user_id', userId);

        if (lastAnimalId != null) {
          query = query.gt('animal_id', lastAnimalId);
        }

        final data = await query.order('animal_id').limit(batchSize);

        if (data.isEmpty) {
          break;
        }

        for (final row in data) {
          ids.add(row['animal_id'] as String);
        }

        lastAnimalId = data.last['animal_id'] as String;
      }

      return ids;
    } catch (error) {
      throw _mapError(error, 'Favorileriniz yüklenemedi.');
    }
  }

  // Favori hayvanları sayfalı olarak getirir.

  Future<List<AnimalCardData>> getFavoriteAnimals({
    int page = 1,
    int pageSize = 12,
  }) async {
    final userId = _requireUserId();

    if (page < 1 || pageSize < 1) {
      throw ArgumentError('Sayfa ve sayfa boyutu pozitif olmalıdır.');
    }

    final offset = (page - 1) * pageSize;

    try {
      final data = await _client
          .from('favorites')
          .select('''
            id,
            created_at,
            animals!inner(
              *,
              animal_types(name),
              shelters(city),
              animal_photos(photo_path, is_primary)
            )
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .order('id', ascending: true)
          .range(offset, offset + pageSize - 1);

      return data.map((row) {
        final animal = Map<String, dynamic>.from(row['animals'] as Map);

        return AnimalCardData.fromJson(animal);
      }).toList();
    } catch (error) {
      throw _mapError(error, 'Favorileriniz yüklenemedi.');
    }
  }

  // Hayvanı aktif kullanıcının favorilerine ekler.

  Future<void> addFavorite(String animalId) async {
    final userId = _requireUserId();
    final id = _validateAnimalId(animalId);

    try {
      await _client.from('favorites').insert({
        'user_id': userId,
        'animal_id': id,
      });
    } catch (error) {
      throw _mapError(error, 'Hayvan favorilere eklenemedi.');
    }
  }

  // Hayvanı aktif kullanıcının favorilerinden çıkarır.

  Future<void> removeFavorite(String animalId) async {
    final userId = _requireUserId();
    final id = _validateAnimalId(animalId);

    try {
      await _client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('animal_id', id);
    } catch (error) {
      throw _mapError(error, 'Hayvan favorilerden çıkarılamadı.');
    }
  }
}
