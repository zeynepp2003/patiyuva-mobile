// P-6.3 - Hayvan listeleme, filtreleme ve durum yönetimi

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/animal_card_data.dart';
import '../models/animal_type.dart';
import '../repositories/animal_repository.dart';
import '../utils/animal_validators.dart';

enum AnimalCategory { all, cat, dog, other }

class AnimalProvider extends ChangeNotifier {
  final AnimalRepository _repository;

  AnimalProvider(this._repository);

  // Hayvan listeleri
  List<AnimalCardData> _recentAnimals = [];
  List<AnimalCardData> _animals = [];
  List<AnimalType> _animalTypes = [];

  // Kategori durumları
  AnimalCategory _selectedCategory = AnimalCategory.all;
  AnimalCategory _exploreCategory = AnimalCategory.all;

  List<int>? _selectedTypeIds;

  // Arama ve filtreler
  String _searchQuery = '';
  int? _minAge;
  int? _maxAge;
  String? _gender;

  // Sayfalama
  static const int _pageSize = 12;

  int _currentPage = 1;
  int _totalCount = 0;
  bool _hasMore = false;

  // Yüklenme durumları
  bool _isLoadingRecent = false;
  bool _isLoadingAnimals = false;
  bool _isLoadingTypes = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  bool _isRefreshingRecent = false;

  bool _recentLoaded = false;
  bool _animalsLoaded = false;
  bool _typesLoaded = false;

  // Hata mesajları
  String? _recentError;
  String? _animalsError;
  String? _typesError;
  String? _loadMoreError;
  String? _filterError;

  // Eş zamanlı isteklerin yönetimi
  int _recentRequestId = 0;
  int _exploreRequestId = 0;

  bool _isDisposed = false;
  bool _queryChanged = false;

  Timer? _searchTimer;
  Future<void>? _typesFuture;

  // Salt okunur getter metotları
  AnimalRepository get repository => _repository;

  List<AnimalCardData> get recentAnimals => List.unmodifiable(_recentAnimals);

  List<AnimalCardData> get animals => List.unmodifiable(_animals);

  List<AnimalType> get animalTypes => List.unmodifiable(_animalTypes);

  AnimalCategory get selectedCategory => _selectedCategory;

  AnimalCategory get exploreCategory => _exploreCategory;

  List<int>? get selectedTypeIds =>
      _selectedTypeIds == null ? null : List.unmodifiable(_selectedTypeIds!);

  String get searchQuery => _searchQuery;
  int? get minAge => _minAge;
  int? get maxAge => _maxAge;
  String? get gender => _gender;

  int get currentPage => _currentPage;
  int get totalCount => _totalCount;
  int get pageSize => _pageSize;

  bool get hasMore => _hasMore;

  bool get isLoadingRecent => _isLoadingRecent;
  bool get isLoadingAnimals => _isLoadingAnimals;
  bool get isLoadingTypes => _isLoadingTypes;
  bool get isLoadingMore => _isLoadingMore;
  bool get isRefreshing => _isRefreshing;
  bool get isRefreshingRecent => _isRefreshingRecent;

  String? get recentError => _recentError;
  String? get animalsError => _animalsError;
  String? get typesError => _typesError;
  String? get loadMoreError => _loadMoreError;
  String? get filterError => _filterError;

  bool get hasActiveFilters => activeFilterCount > 0;

  int get activeFilterCount {
    int count = 0;

    if (_selectedTypeIds != null) {
      count++;
    }

    if (_minAge != null || _maxAge != null) {
      count++;
    }

    if (_gender != null) {
      count++;
    }

    return count;
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // Hayvan türlerinin yüklenmesi

  Future<void> loadAnimalTypes({bool forceRefresh = false}) async {
    if (_isDisposed) return;

    if (_typesLoaded && !forceRefresh) return;

    if (_typesFuture != null) {
      await _typesFuture;
      return;
    }

    _typesFuture = _fetchAnimalTypes();

    try {
      await _typesFuture;
    } finally {
      _typesFuture = null;
    }
  }

  Future<void> _fetchAnimalTypes() async {
    _isLoadingTypes = true;
    _typesError = null;
    _notify();

    try {
      final types = await _repository.getAnimalTypes();

      if (_isDisposed) return;

      _animalTypes = types;
      _typesLoaded = true;
    } catch (error) {
      if (_isDisposed) return;

      _typesError = 'Hayvan türleri yüklenemedi.';
    } finally {
      _isLoadingTypes = false;
      _notify();
    }
  }

  // Kategoriye uygun tür kimlikleri

  List<int>? _getCategoryIds(AnimalCategory category) {
    switch (category) {
      case AnimalCategory.all:
        return null;

      case AnimalCategory.cat:
        return _animalTypes
            .where((type) => type.name == 'Kedi')
            .map((type) => type.id)
            .toList();

      case AnimalCategory.dog:
        return _animalTypes
            .where((type) => type.name == 'Köpek')
            .map((type) => type.id)
            .toList();

      case AnimalCategory.other:
        return _animalTypes
            .where((type) => type.name != 'Kedi' && type.name != 'Köpek')
            .map((type) => type.id)
            .toList();
    }
  }

  // Ana sayfa hayvanlarının yüklenmesi

  Future<void> loadRecentAnimals({bool forceRefresh = false}) async {
    if (_isDisposed) return;

    if (!forceRefresh && (_recentLoaded || _isLoadingRecent)) {
      return;
    }

    final requestId = ++_recentRequestId;

    _isLoadingRecent = !forceRefresh || _recentAnimals.isEmpty;
    _isRefreshingRecent = forceRefresh;
    _recentError = null;

    _notify();

    try {
      if (_selectedCategory != AnimalCategory.all) {
        await loadAnimalTypes();

        if (_isDisposed || requestId != _recentRequestId) {
          return;
        }

        if (!_typesLoaded) {
          _recentError = 'Hayvan türleri yüklenemedi.';
          return;
        }
      }

      final ids = _getCategoryIds(_selectedCategory);

      final result = await _repository.getRecentAnimals(animalTypeIds: ids);

      if (_isDisposed || requestId != _recentRequestId) {
        return;
      }

      _recentAnimals = result;
      _recentLoaded = true;
    } catch (error) {
      if (_isDisposed || requestId != _recentRequestId) {
        return;
      }

      _recentError = 'Hayvanlar yüklenemedi. Lütfen tekrar deneyiniz.';
    } finally {
      if (!_isDisposed && requestId == _recentRequestId) {
        _isLoadingRecent = false;
        _isRefreshingRecent = false;
        _notify();
      }
    }
  }

  // Ana sayfa kategori seçimi

  Future<void> selectCategory(AnimalCategory category) async {
    if (_isDisposed) return;

    if (_selectedCategory == category && (_recentLoaded || _isLoadingRecent)) {
      return;
    }

    _selectedCategory = category;
    _recentLoaded = false;
    _recentAnimals = [];

    await loadRecentAnimals(forceRefresh: true);
  }

  // Ana sayfayı yenileme

  Future<void> refreshRecentAnimals() async {
    await loadRecentAnimals(forceRefresh: true);
  }

  // Keşfet ekranı kategori seçimi

  Future<void> selectExploreCategory(AnimalCategory category) async {
    if (_isDisposed) return;

    final requestId = ++_exploreRequestId;

    _searchTimer?.cancel();

    if (category != AnimalCategory.all) {
      await loadAnimalTypes();

      if (_isDisposed || requestId != _exploreRequestId) {
        return;
      }

      if (!_typesLoaded) {
        _animalsError = 'Hayvan türleri yüklenemedi.';
        _isLoadingAnimals = false;
        _isLoadingMore = false;
        _isRefreshing = false;
        _notify();
        return;
      }
    }

    final ids = _getCategoryIds(category);

    final sameSelection =
        _exploreCategory == category && listEquals(_selectedTypeIds, ids);

    if (sameSelection &&
        _animalsLoaded &&
        !_queryChanged &&
        !_isLoadingMore &&
        !_isRefreshing) {
      return;
    }

    _exploreCategory = category;
    _selectedTypeIds = ids;

    await _resetAndLoad();
  }

  // Keşfet ekranı ilk yükleme

  Future<void> loadAnimals({bool forceRefresh = false}) async {
    if (_isDisposed) return;

    if (!forceRefresh && (_animalsLoaded || _isLoadingAnimals)) {
      return;
    }

    await _fetchFirstPage(refresh: false);
  }

  Future<void> _fetchFirstPage({required bool refresh}) async {
    if (_isDisposed) return;

    _searchTimer?.cancel();

    final requestId = ++_exploreRequestId;

    _isLoadingAnimals = !refresh;
    _isRefreshing = refresh;
    _isLoadingMore = false;
    _animalsError = null;
    _loadMoreError = null;
    _queryChanged = false;

    _notify();

    try {
      final result = await _repository.getAvailableAnimalsPage(
        searchQuery: _searchQuery,
        animalTypeIds: _selectedTypeIds,
        minAge: _minAge,
        maxAge: _maxAge,
        gender: _gender,
        page: 1,
        pageSize: _pageSize,
      );

      if (_isDisposed || requestId != _exploreRequestId) {
        return;
      }

      _animals = result.items.toList();
      _currentPage = result.page;
      _totalCount = result.totalCount;
      _hasMore = result.hasMore;
      _animalsLoaded = true;
    } catch (error) {
      if (_isDisposed || requestId != _exploreRequestId) {
        return;
      }

      _animalsError = 'Hayvanlar yüklenemedi. Lütfen tekrar deneyiniz.';
    } finally {
      if (!_isDisposed && requestId == _exploreRequestId) {
        _isLoadingAnimals = false;
        _isRefreshing = false;
        _notify();
      }
    }
  }

  // Yeni filtre veya arama sonrasında listeyi sıfırlar.

  Future<void> _resetAndLoad() async {
    if (_isDisposed) return;

    _searchTimer?.cancel();

    _currentPage = 1;
    _totalCount = 0;
    _hasMore = false;
    _animalsLoaded = false;

    _animals = [];

    await _fetchFirstPage(refresh: false);
  }

  // Arama işlemleri

  void setSearchQuery(String value) {
    if (_isDisposed) return;

    final query = value.trim();

    if (_searchQuery == query) return;

    _searchQuery = query;
    _queryChanged = true;

    _searchTimer?.cancel();

    // Önceki sorguların sonuçlarını geçersiz kılar.
    _exploreRequestId++;

    _isLoadingAnimals = false;
    _isLoadingMore = false;
    _isRefreshing = false;

    _notify();

    _searchTimer = Timer(const Duration(milliseconds: 400), () {
      unawaited(_resetAndLoad());
    });
  }

  Future<void> submitSearch() async {
    if (_isDisposed) return;

    _searchTimer?.cancel();

    await _resetAndLoad();
  }

  // Filtrelerin uygulanması

  Future<void> applyFilters({
    List<int>? animalTypeIds,
    int? minAge,
    int? maxAge,
    String? gender,
    AnimalCategory category = AnimalCategory.all,
  }) async {
    if (_isDisposed) return;

    _filterError = AnimalValidators.validateAgeRange(minAge, maxAge);

    if (_filterError != null) {
      _notify();
      return;
    }

    if (gender != null) {
      _filterError = AnimalValidators.validateGender(gender);

      if (_filterError != null) {
        _notify();
        return;
      }
    }

    final ids = animalTypeIds?.toSet().toList();

    final unchanged =
        listEquals(_selectedTypeIds, ids) &&
        _minAge == minAge &&
        _maxAge == maxAge &&
        _gender == gender &&
        _exploreCategory == category;

    if (unchanged && !_queryChanged && _animalsLoaded) {
      _notify();
      return;
    }

    _selectedTypeIds = ids;
    _minAge = minAge;
    _maxAge = maxAge;
    _gender = gender;
    _exploreCategory = category;

    await _resetAndLoad();
  }

  // Arama metnini koruyarak filtreleri temizler.

  Future<void> clearFilters() async {
    if (_isDisposed) return;

    _selectedTypeIds = null;
    _minAge = null;
    _maxAge = null;
    _gender = null;
    _filterError = null;

    _exploreCategory = AnimalCategory.all;

    await _resetAndLoad();
  }

  // Arama metni ve filtrelerin tamamını temizler.

  Future<void> resetSearchAndFilters() async {
    if (_isDisposed) return;

    _searchTimer?.cancel();
    _searchQuery = '';

    await clearFilters();
  }

  // Sonraki sayfanın yüklenmesi

  Future<void> loadMoreAnimals() async {
    if (_isDisposed ||
        _isLoadingAnimals ||
        _isLoadingMore ||
        _isRefreshing ||
        _queryChanged ||
        !_hasMore) {
      return;
    }

    final requestId = _exploreRequestId;

    _isLoadingMore = true;
    _loadMoreError = null;

    _notify();

    try {
      final result = await _repository.getAvailableAnimalsPage(
        searchQuery: _searchQuery,
        animalTypeIds: _selectedTypeIds,
        minAge: _minAge,
        maxAge: _maxAge,
        gender: _gender,
        page: _currentPage + 1,
        pageSize: _pageSize,
      );

      if (_isDisposed || requestId != _exploreRequestId) {
        return;
      }

      final existingIds = _animals.map((item) => item.animal.id).toSet();

      final newItems = result.items.where(
        (item) => existingIds.add(item.animal.id),
      );

      _animals.addAll(newItems);

      _currentPage = result.page;
      _totalCount = result.totalCount;
      _hasMore = result.hasMore;
    } catch (error) {
      if (_isDisposed || requestId != _exploreRequestId) {
        return;
      }

      _loadMoreError = 'Daha fazla hayvan yüklenemedi.';
    } finally {
      if (!_isDisposed && requestId == _exploreRequestId) {
        _isLoadingMore = false;
        _notify();
      }
    }
  }

  // Mevcut filtrelerle keşfet listesini yeniler.

  Future<void> refreshAnimals() async {
    if (_isDisposed) return;

    if (_queryChanged) {
      await _resetAndLoad();
      return;
    }

    await _fetchFirstPage(refresh: true);
  }

  // Hata mesajlarını temizler.

  void clearErrors() {
    if (_isDisposed) return;

    _recentError = null;
    _animalsError = null;
    _typesError = null;
    _loadMoreError = null;
    _filterError = null;

    _notify();
  }

  // Kaynakların serbest bırakılması

  @override
  void dispose() {
    _isDisposed = true;

    _searchTimer?.cancel();

    _recentRequestId++;
    _exploreRequestId++;

    super.dispose();
  }
}
