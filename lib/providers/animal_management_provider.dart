// P-6.8 - Barınak hayvan yönetimi durum yönetimi

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/animal_card_data.dart';
import '../models/animal_type.dart';
import '../models/shelter.dart';
import '../repositories/animal_repository.dart';
import '../repositories/shelter_repository.dart';

class AnimalManagementProvider extends ChangeNotifier {
  final AnimalRepository _animalRepository;
  final ShelterRepository _shelterRepository;

  AnimalManagementProvider(this._animalRepository, this._shelterRepository);

  // Barınak bilgileri

  List<Shelter> _shelters = [];
  Shelter? _selectedShelter;

  int? _occupancy;

  // Hayvan bilgileri

  List<AnimalCardData> _animals = [];
  List<AnimalType> _animalTypes = [];

  // Arama ve filtreleme

  String _searchQuery = '';
  int? _selectedTypeId;
  String? _selectedStatus;

  // Sayfalama

  static const int _pageSize = 12;

  int _currentPage = 1;
  int _totalCount = 0;
  bool _hasMore = false;

  // Yüklenme durumları

  bool _isInitializing = false;
  bool _isLoadingAnimals = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  bool _isLoadingOccupancy = false;
  bool _isInitialized = false;

  // Hata durumları

  String? _initializationError;
  String? _animalsError;
  String? _occupancyError;
  String? _loadMoreError;

  // Eş zamanlı sorguların kontrolü

  int _initializationRequestId = 0;
  int _animalRequestId = 0;
  int _occupancyRequestId = 0;

  bool _isDisposed = false;

  Timer? _searchTimer;
  // P-6.11 - Hayvan silme durumları

  String? _deletionAnimalId;
  AnimalDeletionStatus? _deletionStatus;
  String? _deletionError;

  bool _isCheckingDeletion = false;
  bool _isDeleting = false;

  int _deletionRequestId = 0;

  final Set<String> _pendingDeletionIds = {};

  // Salt okunur getter metotları

  AnimalRepository get repository => _animalRepository;

  List<Shelter> get shelters => List.unmodifiable(_shelters);

  Shelter? get selectedShelter => _selectedShelter;

  List<AnimalCardData> get animals => List.unmodifiable(_animals);

  List<AnimalType> get animalTypes => List.unmodifiable(_animalTypes);

  bool get hasSelectedShelter => _selectedShelter != null;

  bool get hasMultipleShelters => _shelters.length > 1;

  bool get hasNoShelters =>
      _isInitialized && _initializationError == null && _shelters.isEmpty;

  // Kapasite bilgileri

  int get totalCapacity => _selectedShelter?.capacity ?? 0;

  int get occupancy => _occupancy ?? 0;

  bool get hasOccupancy => _occupancy != null;

  int get availableCapacity {
    if (!hasOccupancy) return 0;

    final remaining = totalCapacity - occupancy;

    return remaining < 0 ? 0 : remaining;
  }

  double get occupancyRatio {
    if (totalCapacity <= 0 || !hasOccupancy) {
      return 0;
    }

    return (occupancy / totalCapacity).clamp(0.0, 1.0).toDouble();
  }

  bool get isCapacityFull =>
      hasSelectedShelter && hasOccupancy && occupancy >= totalCapacity;

  bool get canAddAnimal =>
      hasSelectedShelter &&
      hasOccupancy &&
      !_isInitializing &&
      !_isLoadingOccupancy &&
      _occupancyError == null &&
      !isCapacityFull;

  // Arama ve filtre bilgileri

  String get searchQuery => _searchQuery;

  int? get selectedTypeId => _selectedTypeId;

  String? get selectedStatus => _selectedStatus;

  bool get hasActiveFilters =>
      _selectedTypeId != null || _selectedStatus != null;

  bool get hasSearchQuery => _searchQuery.isNotEmpty;

  // Sayfalama bilgileri

  int get currentPage => _currentPage;

  int get pageSize => _pageSize;

  int get totalCount => _totalCount;

  bool get hasMore => _hasMore;

  // Yüklenme bilgileri

  bool get isInitializing => _isInitializing;

  bool get isInitialized => _isInitialized;

  bool get isLoadingAnimals => _isLoadingAnimals;

  bool get isLoadingMore => _isLoadingMore;

  bool get isRefreshing => _isRefreshing;

  bool get isLoadingOccupancy => _isLoadingOccupancy;

  // Hata mesajları

  String? get initializationError => _initializationError;

  String? get animalsError => _animalsError;

  String? get occupancyError => _occupancyError;

  String? get loadMoreError => _loadMoreError;
  // Hayvan silme bilgileri

  String? get deletionAnimalId => _deletionAnimalId;

  AnimalDeletionStatus? get deletionStatus => _deletionStatus;

  String? get deletionError => _deletionError;

  bool get isCheckingDeletion => _isCheckingDeletion;

  bool get isDeleting => _isDeleting;

  bool get canDeleteAnimal =>
      _deletionStatus == AnimalDeletionStatus.allowed &&
      !_isCheckingDeletion &&
      !_isDeleting;

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  String _errorMessage(Object error, String fallback) {
    if (error is ShelterAccessException) {
      return error.message;
    }

    return fallback;
  }

  // Barınak ve hayvan türlerini yükler.

  Future<void> initialize() async {
    if (_isDisposed) return;

    final requestId = ++_initializationRequestId;

    _resetShelterState();

    _isInitializing = true;
    _isInitialized = false;
    _initializationError = null;

    _shelters = [];
    _animalTypes = [];

    _notify();

    try {
      final shelters = await _shelterRepository.getManagedShelters();

      if (_isDisposed || requestId != _initializationRequestId) {
        return;
      }

      if (shelters.isNotEmpty) {
        final types = await _animalRepository.getAnimalTypes();

        if (_isDisposed || requestId != _initializationRequestId) {
          return;
        }

        _animalTypes = List.of(types);
      }

      _shelters = List.of(shelters);
      _isInitialized = true;

      // Tek barınak varsa otomatik seçilir.

      if (_shelters.length == 1) {
        await selectShelter(_shelters.first.id);
      }
    } catch (error) {
      if (_isDisposed || requestId != _initializationRequestId) {
        return;
      }

      _initializationError = _errorMessage(
        error,
        'Barınak bilgileri yüklenemedi. Lütfen tekrar deneyiniz.',
      );
    } finally {
      if (!_isDisposed && requestId == _initializationRequestId) {
        _isInitializing = false;

        _notify();
      }
    }
  }

  // Önceki barınağa ait bilgileri temizler.

  void _resetShelterState() {
    _resetDeletionState();
    _searchTimer?.cancel();
    _searchTimer = null;

    _animalRequestId++;
    _occupancyRequestId++;

    _selectedShelter = null;
    _occupancy = null;

    _searchQuery = '';
    _selectedTypeId = null;
    _selectedStatus = null;

    _isLoadingOccupancy = false;
    _occupancyError = null;

    _resetAnimalList();
  }

  // Liste ve sayfalama durumunu sıfırlar.

  void _resetAnimalList() {
    _animals = [];

    _currentPage = 1;
    _totalCount = 0;
    _hasMore = false;

    _isLoadingAnimals = false;
    _isLoadingMore = false;
    _isRefreshing = false;

    _animalsError = null;
    _loadMoreError = null;
  }

  // Yönetim yetkisi bulunan barınağı seçer.

  Future<void> selectShelter(String shelterId) async {
    if (_isDisposed) return;

    final id = shelterId.trim();

    final index = _shelters.indexWhere((shelter) => shelter.id == id);

    if (index == -1) {
      throw const ShelterAccessException();
    }

    if (_selectedShelter?.id == id) return;

    _resetShelterState();

    _selectedShelter = _shelters[index];

    _notify();

    await Future.wait([loadAnimals(), refreshOccupancy()]);
  }

  // Barınağın güncel doluluk bilgisini getirir.

  Future<void> refreshOccupancy() async {
    final shelter = _selectedShelter;

    if (_isDisposed || shelter == null) return;

    final requestId = ++_occupancyRequestId;

    _isLoadingOccupancy = true;
    _occupancyError = null;

    _notify();

    try {
      final count = await _shelterRepository.getShelterOccupancy(shelter.id);

      if (_isDisposed || requestId != _occupancyRequestId) {
        return;
      }

      _occupancy = count;
    } catch (error) {
      if (_isDisposed || requestId != _occupancyRequestId) {
        return;
      }

      _occupancy = null;

      _occupancyError = _errorMessage(
        error,
        'Barınak doluluk bilgisi yüklenemedi.',
      );
    } finally {
      if (!_isDisposed && requestId == _occupancyRequestId) {
        _isLoadingOccupancy = false;

        _notify();
      }
    }
  }

  // İlk sayfadaki hayvanları yükler.

  Future<void> loadAnimals() async {
    await _fetchAnimals();
  }

  // Sonraki sayfayı yükler.

  Future<void> loadMoreAnimals() async {
    if (_isDisposed ||
        _selectedShelter == null ||
        !_hasMore ||
        _isLoadingAnimals ||
        _isLoadingMore ||
        _isRefreshing ||
        (_searchTimer?.isActive ?? false)) {
      return;
    }

    await _fetchAnimals(loadMore: true);
  }

  // Hayvan listesini ve kapasiteyi yeniler.

  Future<void> refreshAnimals() async {
    if (_isDisposed || _selectedShelter == null) return;

    await Future.wait([_fetchAnimals(refresh: true), refreshOccupancy()]);
  }

  // Filtreleme ve sayfalama işlemlerini gerçekleştirir.

  Future<void> _fetchAnimals({
    bool loadMore = false,
    bool refresh = false,
  }) async {
    final shelter = _selectedShelter;

    if (_isDisposed || shelter == null) return;

    _searchTimer?.cancel();
    _searchTimer = null;

    final requestId = ++_animalRequestId;

    final page = loadMore ? _currentPage + 1 : 1;

    _isLoadingAnimals = !loadMore && !refresh;
    _isLoadingMore = loadMore;
    _isRefreshing = refresh;

    _animalsError = null;
    _loadMoreError = null;

    _notify();

    try {
      final result = await _animalRepository.getShelterAnimals(
        shelterId: shelter.id,
        searchQuery: _searchQuery,
        animalTypeId: _selectedTypeId,
        status: _selectedStatus,
        page: page,
        pageSize: _pageSize,
      );

      if (_isDisposed || requestId != _animalRequestId) {
        return;
      }

      if (loadMore) {
        final existingIds = _animals.map((item) => item.animal.id).toSet();

        final newItems = result.items.where(
          (item) => existingIds.add(item.animal.id),
        );

        _animals = [..._animals, ...newItems];
      } else {
        _animals = List.of(result.items);
      }

      _currentPage = result.page;
      _totalCount = result.totalCount;
      _hasMore = result.hasMore;
    } catch (error) {
      if (_isDisposed || requestId != _animalRequestId) {
        return;
      }

      if (error is ShelterAccessException) {
        _resetAnimalList();

        _animalsError = error.message;
        _occupancyRequestId++;
        _occupancy = null;
        _isLoadingOccupancy = false;
        _occupancyError = error.message;
      } else if (loadMore) {
        _loadMoreError =
            'Diğer hayvanlar yüklenemedi. Lütfen tekrar deneyiniz.';
      } else {
        _animalsError = 'Hayvanlar yüklenemedi. Lütfen tekrar deneyiniz.';
      }
    } finally {
      if (!_isDisposed && requestId == _animalRequestId) {
        _isLoadingAnimals = false;
        _isLoadingMore = false;
        _isRefreshing = false;

        _notify();
      }
    }
  }

  // 400 milisaniye gecikmeli isim araması

  void setSearchQuery(String value) {
    if (_isDisposed || _selectedShelter == null) return;

    final query = value.trim();

    if (_searchQuery == query) return;

    _searchTimer?.cancel();

    _animalRequestId++;

    _searchQuery = query;

    _resetAnimalList();

    _isLoadingAnimals = true;

    _notify();

    _searchTimer = Timer(const Duration(milliseconds: 400), () {
      if (!_isDisposed) {
        unawaited(loadAnimals());
      }
    });
  }

  // Hayvan türü ve durum filtrelerini uygular.

  Future<void> applyFilters({
    required int? animalTypeId,
    required String? status,
  }) async {
    if (_isDisposed || _selectedShelter == null) return;

    const validStatuses = {'available', 'under_treatment', 'adopted'};

    if (status != null && !validStatuses.contains(status)) {
      throw ArgumentError('Geçersiz hayvan durumu.');
    }

    if (animalTypeId != null &&
        !_animalTypes.any((type) => type.id == animalTypeId)) {
      throw ArgumentError('Geçersiz hayvan türü.');
    }

    if (_selectedTypeId == animalTypeId && _selectedStatus == status) {
      return;
    }

    _searchTimer?.cancel();

    _selectedTypeId = animalTypeId;
    _selectedStatus = status;

    _resetAnimalList();

    await loadAnimals();
  }

  // Arama metnini ve bütün filtreleri temizler.

  Future<void> clearFilters() async {
    if (_isDisposed || _selectedShelter == null) return;

    _searchTimer?.cancel();

    _searchQuery = '';
    _selectedTypeId = null;
    _selectedStatus = null;

    _resetAnimalList();

    await loadAnimals();
  }
  // P-6.11 - Hayvan silme işlemleri

  void _resetDeletionState() {
    _deletionRequestId++;

    _deletionAnimalId = null;
    _deletionStatus = null;
    _deletionError = null;

    _isCheckingDeletion = false;
    _isDeleting = false;
  }

  // Silme durumunu temizler.

  void clearDeletionState() {
    if (_isDisposed || _isDeleting) return;

    _resetDeletionState();

    _notify();
  }

  // Hayvanın silinmeye uygun olup olmadığını kontrol eder.

  Future<AnimalDeletionStatus?> checkAnimalDeletion(String animalId) async {
    final shelter = _selectedShelter;
    final id = animalId.trim();

    if (_isDisposed ||
        shelter == null ||
        _isCheckingDeletion ||
        _isDeleting ||
        _pendingDeletionIds.contains(id)) {
      return null;
    }

    final requestId = ++_deletionRequestId;

    _deletionAnimalId = id;
    _deletionStatus = null;
    _deletionError = null;

    final exists = _animals.any(
      (item) => item.animal.id == id && item.animal.shelterId == shelter.id,
    );

    if (id.isEmpty || !exists) {
      _deletionStatus = AnimalDeletionStatus.notFound;
      _deletionError = 'Hayvan kaydı bulunamadı.';

      _notify();

      return _deletionStatus;
    }

    _isCheckingDeletion = true;

    _notify();

    try {
      final status = await _animalRepository.checkAnimalDeletion(id);

      if (_isDisposed ||
          requestId != _deletionRequestId ||
          _selectedShelter?.id != shelter.id) {
        return null;
      }

      _deletionStatus = status;

      _deletionError = switch (status) {
        AnimalDeletionStatus.allowed => null,

        AnimalDeletionStatus.unauthorized =>
          'Bu hayvanı silme yetkiniz bulunmamaktadır.',

        AnimalDeletionStatus.notFound => 'Hayvan kaydı bulunamadı.',

        AnimalDeletionStatus.adopted =>
          'Sahiplendirilmiş hayvan kayıtları silinemez.',

        AnimalDeletionStatus.hasHistory =>
          'Bu hayvana ait ilişkili kayıtlar bulunduğu '
              'için silme işlemi gerçekleştirilemez.',

        AnimalDeletionStatus.hasPhotos =>
          'Bu hayvanın kayıtlı fotoğrafları bulunmaktadır. '
              'Öncelikle fotoğrafları kaldırınız.',
      };

      return status;
    } catch (error) {
      if (_isDisposed || requestId != _deletionRequestId) {
        return null;
      }

      _deletionError = error is AnimalDeletionException
          ? error.message
          : 'Silme uygunluğu kontrol edilemedi. '
                'Lütfen tekrar deneyiniz.';

      return null;
    } finally {
      if (!_isDisposed && requestId == _deletionRequestId) {
        _isCheckingDeletion = false;

        _notify();
      }
    }
  }

  // Kullanıcı onayından sonra hayvan kaydını siler.

  Future<bool> deleteAnimal(String animalId) async {
    final shelter = _selectedShelter;
    final id = animalId.trim();

    if (_isDisposed ||
        shelter == null ||
        id.isEmpty ||
        !canDeleteAnimal ||
        _deletionAnimalId != id ||
        _pendingDeletionIds.contains(id)) {
      return false;
    }

    final exists = _animals.any(
      (item) => item.animal.id == id && item.animal.shelterId == shelter.id,
    );

    if (!exists) {
      _deletionStatus = AnimalDeletionStatus.notFound;
      _deletionError = 'Hayvan kaydı bulunamadı.';

      _notify();

      return false;
    }

    final requestId = ++_deletionRequestId;

    _pendingDeletionIds.add(id);

    _isDeleting = true;
    _deletionError = null;

    _notify();

    try {
      await _animalRepository.deleteAnimal(id);

      if (_isDisposed ||
          requestId != _deletionRequestId ||
          _selectedShelter?.id != shelter.id) {
        return false;
      }

      // Silinen kaydı mevcut listeden kaldırır.

      final previousLength = _animals.length;

      _animals = _animals.where((item) => item.animal.id != id).toList();

      if (_animals.length < previousLength && _totalCount > 0) {
        _totalCount--;
      }

      _deletionStatus = null;
      _deletionAnimalId = null;

      _notify();

      // Mevcut filtreleri koruyarak listeyi ve
      // barınak doluluğunu yeniler.

      await refreshAnimals();

      return !_isDisposed &&
          requestId == _deletionRequestId &&
          _selectedShelter?.id == shelter.id;
    } catch (error) {
      if (_isDisposed || requestId != _deletionRequestId) {
        return false;
      }

      _deletionStatus = null;

      _deletionError = error is AnimalDeletionException
          ? error.message
          : 'Silme işlemi gerçekleştirilemedi. '
                'Lütfen tekrar deneyiniz.';

      return false;
    } finally {
      _pendingDeletionIds.remove(id);

      if (!_isDisposed && requestId == _deletionRequestId) {
        _isDeleting = false;

        _notify();
      }
    }
  }

  @override
  @override
  void dispose() {
    _isDisposed = true;

    _searchTimer?.cancel();

    _initializationRequestId++;
    _animalRequestId++;
    _occupancyRequestId++;
    _deletionRequestId++;

    _pendingDeletionIds.clear();

    super.dispose();
  }
}
