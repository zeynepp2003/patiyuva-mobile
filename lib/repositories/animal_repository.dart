// P-6.1 - Hayvan verilerine erişim ve filtreleme

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/animal.dart';
import '../models/animal_card_data.dart';
import '../models/animal_need.dart';
import '../models/animal_page_result.dart';
import '../models/animal_photo.dart';
import '../models/animal_type.dart';
import '../models/breed.dart';
import '../models/shelter.dart';
import 'shelter_repository.dart';

// P-6.11 - Hayvan silme uygunluk durumları

enum AnimalDeletionStatus {
  allowed,
  unauthorized,
  notFound,
  adopted,
  hasHistory,
  hasPhotos,
}

// Hayvan silme işlemine özel hata sınıfı

class AnimalDeletionException implements Exception {
  final String message;

  const AnimalDeletionException(this.message);

  @override
  String toString() => message;
}

class AnimalRepository {
  final SupabaseClient _client;
  final DateTime Function() _today;

  AnimalRepository(this._client, {DateTime Function()? today})
    : _today = today ?? DateTime.now;

  // Hayvan türlerini getirir.
  Future<List<AnimalType>> getAnimalTypes() async {
    final data = await _client.from('animal_types').select().order('name');

    return data.map(AnimalType.fromJson).toList();
  }

  // Seçilen türe ait ırkları getirir.
  Future<List<Breed>> getBreedsByType(int animalTypeId) async {
    final data = await _client
        .from('breeds')
        .select()
        .eq('animal_type_id', animalTypeId)
        .order('name');

    return data.map(Breed.fromJson).toList();
  }

  // Ana sayfada gösterilecek son 6 hayvanı getirir.
  Future<List<AnimalCardData>> getRecentAnimals({
    Iterable<int>? animalTypeIds,
  }) async {
    final result = await getAvailableAnimalsPage(
      animalTypeIds: animalTypeIds,
      pageSize: 6,
    );

    return result.items;
  }

  // Sahiplendirilmeye uygun hayvanları filtreleyerek getirir.
  Future<AnimalPageResult> getAvailableAnimalsPage({
    String searchQuery = '',
    Iterable<int>? animalTypeIds,
    int? minAge,
    int? maxAge,
    String? gender,
    int page = 1,
    int pageSize = 12,
  }) async {
    if (page < 1 || pageSize < 1) {
      throw ArgumentError('Sayfa ve sayfa boyutu pozitif olmalıdır.');
    }

    final today = _today();

    for (final age in [minAge, maxAge]) {
      if (age != null && (age < 0 || age >= today.year - 1)) {
        throw ArgumentError('Geçersiz yaş değeri.');
      }
    }

    if (minAge != null && maxAge != null && minAge > maxAge) {
      throw ArgumentError('Minimum yaş maksimum yaştan büyük olamaz.');
    }

    final ids = animalTypeIds?.toSet().toList();

    if (ids != null && ids.isEmpty) {
      return AnimalPageResult(
        items: const [],
        totalCount: 0,
        page: page,
        pageSize: pageSize,
      );
    }

    var query = _client
        .from('animals')
        .select('''
          *,
          animal_types(name),
          shelters(city),
          animal_photos(photo_path, is_primary)
        ''')
        .eq('status', 'available')
        .eq('animal_photos.is_primary', true);

    // Hayvan türü filtresi
    if (ids != null) {
      query = query.inFilter('animal_type_id', ids);
    }

    // Cinsiyet filtresi
    if (gender != null) {
      query = query.eq('gender', gender);
    }

    // İsme göre arama
    final name = searchQuery.trim();

    if (name.isNotEmpty) {
      final literal = name
          .replaceAll('\\', '\\\\')
          .replaceAll('%', '\\%')
          .replaceAll('_', '\\_');

      query = query.ilike('name', '%$literal%');
    }

    // Minimum yaş filtresi
    if (minAge != null) {
      query = query.lte('birth_date', _cutoff(today, minAge));
    }

    // Maksimum yaş filtresi
    if (maxAge != null) {
      query = query.gt('birth_date', _cutoff(today, maxAge + 1));
    }

    final offset = (page - 1) * pageSize;

    final result = await query
        .order('created_at', ascending: false)
        .order('id')
        .range(offset, offset + pageSize - 1)
        .count(CountOption.exact);

    return AnimalPageResult(
      items: result.data.map(AnimalCardData.fromJson),
      totalCount: result.count,
      page: page,
      pageSize: pageSize,
    );
  }

  // Yaş filtreleri için doğum tarihi sınırını hesaplar.
  static String _cutoff(DateTime today, int years) {
    final year = today.year - years;
    final month = today.month;

    final lastDay = DateTime.utc(year, month + 1, 0).day;

    final isFebruaryEnd =
        month == 2 && today.day == DateTime.utc(today.year, 3, 0).day;

    final day = isFebruaryEnd ? lastDay : today.day.clamp(1, lastDay).toInt();

    return DateTime.utc(year, month, day).toIso8601String().split('T').first;
  }

  // Hayvanın detay bilgilerini getirir.
  Future<Animal?> getAnimalById(String animalId) async {
    final data = await _client
        .from('animals')
        .select()
        .eq('id', animalId)
        .maybeSingle();

    return data == null ? null : Animal.fromJson(data);
  }

  // Hayvana ait fotoğrafları getirir.
  Future<List<AnimalPhoto>> getAnimalPhotos(String animalId) async {
    final data = await _client
        .from('animal_photos')
        .select()
        .eq('animal_id', animalId)
        .order('is_primary', ascending: false)
        .order('id');

    return data.map(AnimalPhoto.fromJson).toList();
  }

  // Hayvanın bakım ihtiyaçlarını getirir.
  Future<AnimalNeed?> getAnimalNeeds(String animalId) async {
    final data = await _client
        .from('animal_needs')
        .select()
        .eq('animal_id', animalId)
        .maybeSingle();

    return data == null ? null : AnimalNeed.fromJson(data);
  }

  // Hayvanın bulunduğu barınağı getirir.
  Future<Shelter?> getShelterById(String shelterId) async {
    final data = await _client
        .from('shelters')
        .select()
        .eq('id', shelterId)
        .maybeSingle();

    return data == null ? null : Shelter.fromJson(data);
  }
  // P-6.8 - Yöneticinin barınağındaki hayvanları getirir.

  Future<AnimalPageResult> getShelterAnimals({
    required String shelterId,
    String searchQuery = '',
    int? animalTypeId,
    String? status,
    int page = 1,
    int pageSize = 12,
  }) async {
    final id = shelterId.trim();

    if (id.isEmpty) {
      throw const ShelterAccessException();
    }

    if (page < 1 || pageSize < 1) {
      throw ArgumentError('Sayfa ve sayfa boyutu pozitif olmalıdır.');
    }

    if (animalTypeId != null && animalTypeId <= 0) {
      throw ArgumentError('Geçersiz hayvan türü.');
    }

    const validStatuses = {'available', 'under_treatment', 'adopted'};

    if (status != null && !validStatuses.contains(status)) {
      throw ArgumentError('Geçersiz hayvan durumu.');
    }

    // Yönetici rolünü ve barınak üyeliğini doğrular.

    final shelterRepository = ShelterRepository(_client);

    await shelterRepository.requireManagementAccess(id);

    // Seçilen barınağın hayvanlarını getirir.

    var query = _client
        .from('animals')
        .select('''
          *,
          animal_types(name),
          shelters(city),
          animal_photos(photo_path, is_primary)
        ''')
        .eq('shelter_id', id)
        .eq('animal_photos.is_primary', true);

    // Hayvan adına göre arama

    final name = searchQuery.trim();

    if (name.isNotEmpty) {
      final literal = name
          .replaceAll('\\', '\\\\')
          .replaceAll('%', '\\%')
          .replaceAll('_', '\\_');

      query = query.ilike('name', '%$literal%');
    }

    // Hayvan türüne göre filtreleme

    if (animalTypeId != null) {
      query = query.eq('animal_type_id', animalTypeId);
    }

    // Hayvan durumuna göre filtreleme

    if (status != null) {
      query = query.eq('status', status);
    }

    // Sıralama ve sayfalama

    final offset = (page - 1) * pageSize;

    final result = await query
        .order('created_at', ascending: false)
        .order('id')
        .range(offset, offset + pageSize - 1)
        .count(CountOption.exact);

    return AnimalPageResult(
      items: result.data.map(AnimalCardData.fromJson),
      totalCount: result.count,
      page: page,
      pageSize: pageSize,
    );
  }

  // P-6.9 - Hayvan ve bakım bilgilerini birlikte oluşturur.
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
    final result = await _client.rpc(
      'create_animal_with_needs',
      params: {
        'p_shelter_id': shelterId,
        'p_animal_type_id': animalTypeId,
        'p_breed_id': breedId,
        'p_name': name.trim(),
        'p_birth_date': birthDate?.toIso8601String().split('T').first,
        'p_gender': gender,
        'p_description': description?.trim(),
        'p_apartment_friendly': apartmentFriendly,
        'p_needs_garden': needsGarden,
        'p_child_friendly': childFriendly,
        'p_pet_friendly': petFriendly,
        'p_required_daily_minutes': requiredDailyMinutes,
        'p_requires_experience': requiresExperience,
      },
    );

    if (result is! String || result.isEmpty) {
      throw StateError('Hayvan kaydı oluşturulamadı.');
    }

    return result;
  }

  // P-6.9 - Hayvan ve bakım bilgilerini birlikte günceller.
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
    await _client.rpc(
      'update_animal_with_needs',
      params: {
        'p_animal_id': animalId,
        'p_animal_type_id': animalTypeId,
        'p_breed_id': breedId,
        'p_name': name.trim(),
        'p_birth_date': birthDate?.toIso8601String().split('T').first,
        'p_gender': gender,
        'p_description': description?.trim(),
        'p_apartment_friendly': apartmentFriendly,
        'p_needs_garden': needsGarden,
        'p_child_friendly': childFriendly,
        'p_pet_friendly': petFriendly,
        'p_required_daily_minutes': requiredDailyMinutes,
        'p_requires_experience': requiresExperience,
      },
    );
  }
  // P-6.11 - Hayvan silme uygunluğunu kontrol eder.

  Future<AnimalDeletionStatus> checkAnimalDeletion(String animalId) async {
    final id = animalId.trim();

    if (id.isEmpty) {
      return AnimalDeletionStatus.notFound;
    }

    final result = await _client.rpc(
      'check_animal_deletion',
      params: {'p_animal_id': id},
    );

    return switch (result) {
      'allowed' => AnimalDeletionStatus.allowed,
      'unauthorized' => AnimalDeletionStatus.unauthorized,
      'not_found' => AnimalDeletionStatus.notFound,
      'adopted' => AnimalDeletionStatus.adopted,
      'has_history' => AnimalDeletionStatus.hasHistory,
      'has_photos' => AnimalDeletionStatus.hasPhotos,
      _ => throw const AnimalDeletionException(
        'Silme uygunluğu kontrol edilemedi. '
        'Lütfen tekrar deneyiniz.',
      ),
    };
  }

  // Hayvan kaydını sunucu kontrolleriyle siler.

  Future<void> deleteAnimal(String animalId) async {
    final id = animalId.trim();

    if (id.isEmpty) {
      throw const AnimalDeletionException('Hayvan kaydı bulunamadı.');
    }

    try {
      final result = await _client.rpc(
        'delete_animal',
        params: {'p_animal_id': id},
      );

      if (result != true) {
        throw const AnimalDeletionException(
          'Silme işlemi gerçekleştirilemedi. '
          'Lütfen tekrar deneyiniz.',
        );
      }
    } on PostgrestException catch (error) {
      throw AnimalDeletionException(_getDeletionErrorMessage(error));
    }
  }

  // Veritabanı hatalarını kullanıcı mesajlarına dönüştürür.

  String _getDeletionErrorMessage(PostgrestException error) {
    if (error.code == '42501') {
      return 'Bu hayvanı silme yetkiniz bulunmamaktadır.';
    }

    if (error.code == '23503') {
      return 'Bu hayvana ait ilişkili kayıtlar bulunduğu '
          'için silme işlemi gerçekleştirilemez.';
    }

    return switch (error.message) {
      'ANIMAL_DELETE_UNAUTHORIZED' =>
        'Bu hayvanı silme yetkiniz bulunmamaktadır.',

      'ANIMAL_NOT_FOUND' => 'Hayvan kaydı bulunamadı.',

      'ANIMAL_ALREADY_ADOPTED' =>
        'Sahiplendirilmiş hayvan kayıtları silinemez.',

      'ANIMAL_HAS_HISTORY' =>
        'Bu hayvana ait ilişkili kayıtlar bulunduğu '
            'için silme işlemi gerçekleştirilemez.',

      'ANIMAL_HAS_PHOTOS' =>
        'Bu hayvanın kayıtlı fotoğrafları bulunmaktadır. '
            'Öncelikle fotoğrafları kaldırınız.',

      _ =>
        'Silme işlemi gerçekleştirilemedi. '
            'Lütfen tekrar deneyiniz.',
    };
  }
}
