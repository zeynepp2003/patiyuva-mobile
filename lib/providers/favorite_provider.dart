// P-7.3 - Favori durum yönetimi

import 'package:flutter/foundation.dart';

import '../models/animal_card_data.dart';
import '../repositories/favorite_repository.dart';

class FavoriteProvider extends ChangeNotifier {
  final FavoriteRepository _repository;

  FavoriteProvider(this._repository);

  static const int _pageSize = 12;

  Set<String> _favoriteAnimalIds = {};
  List<AnimalCardData> _favoriteAnimals = [];
  final Set<String> _processingIds = {};

  bool _isInitialized = false;
  bool _isInitializing = false;
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  bool _isDisposed = false;
  bool _listRequested = false;

  int _currentPage = 0;
  int _sessionId = 0;
  int _listRequestId = 0;
  int _idsRequestId = 0;
  int _mutationVersion = 0;

  String? _errorMessage;
  String? _loadMoreError;
  String? _actionError;

  // Favori bilgileri

  Set<String> get favoriteAnimalIds => Set.unmodifiable(_favoriteAnimalIds);

  List<AnimalCardData> get favoriteAnimals =>
      List.unmodifiable(_favoriteAnimals);

  int get favoriteCount => _favoriteAnimalIds.length;

  // Yükleme durumları

  bool get isInitialized => _isInitialized;

  bool get isInitializing => _isInitializing;

  bool get isLoading => _isLoading;

  bool get isRefreshing => _isRefreshing;

  bool get isLoadingMore => _isLoadingMore;

  bool get hasMore => _hasMore;

  int get currentPage => _currentPage;

  // Hata mesajları

  String? get errorMessage => _errorMessage;

  String? get loadMoreError => _loadMoreError;

  String? get actionError => _actionError;

  // Hayvanın favori durumunu kontrol eder.

  bool isFavorite(String animalId) {
    return _favoriteAnimalIds.contains(animalId.trim());
  }

  // Devam eden favori işlemini kontrol eder.

  bool isProcessing(String animalId) {
    return _processingIds.contains(animalId.trim());
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  String _message(Object error, String fallback) {
    if (error is FavoriteException) {
      return error.message;
    }

    return fallback;
  }

  // Kullanıcının favori kimliklerini yükler.

  Future<void> initialize() async {
    if (_isDisposed || _isInitialized || _isInitializing || _isRefreshing) {
      return;
    }

    final requestId = ++_idsRequestId;

    _isInitializing = true;
    _errorMessage = null;

    _notify();

    try {
      final ids = await _repository.getFavoriteAnimalIds();

      if (_isDisposed || requestId != _idsRequestId) {
        return;
      }

      _favoriteAnimalIds = Set.of(ids);
      _isInitialized = true;
    } catch (error) {
      if (_isDisposed || requestId != _idsRequestId) {
        return;
      }

      _errorMessage = _message(error, 'Favorileriniz yüklenemedi.');
    } finally {
      if (!_isDisposed && requestId == _idsRequestId) {
        _isInitializing = false;
        _notify();
      }
    }
  }

  // Favori listesinin ilk sayfasını yükler.

  Future<void> loadFavorites() async {
    if (_isDisposed || _isLoading || _isRefreshing) {
      return;
    }

    if (_listRequested && _currentPage > 0 && _errorMessage == null) {
      return;
    }

    _listRequested = true;

    await _fetchFavorites();
  }

  // Sonraki favori sayfasını yükler.

  Future<void> loadMoreFavorites() async {
    if (_isDisposed ||
        !_hasMore ||
        _isLoading ||
        _isLoadingMore ||
        _isRefreshing) {
      return;
    }

    await _fetchFavorites(loadMore: true);
  }

  // Liste ve kimlik bilgilerini yeniler.

  Future<void> refreshFavorites() async {
    if (_isDisposed || _isRefreshing || _isInitializing) {
      return;
    }

    _listRequested = true;

    final sessionId = _sessionId;
    final requestId = ++_idsRequestId;
    final version = _mutationVersion;

    _isRefreshing = true;
    _errorMessage = null;

    _notify();

    try {
      final ids = await _repository.getFavoriteAnimalIds();

      if (_isDisposed ||
          sessionId != _sessionId ||
          requestId != _idsRequestId) {
        return;
      }

      if (version == _mutationVersion) {
        _favoriteAnimalIds = Set.of(ids);
        _isInitialized = true;
      }

      await _fetchFavorites(refresh: true);
    } catch (error) {
      if (_isDisposed ||
          sessionId != _sessionId ||
          requestId != _idsRequestId) {
        return;
      }

      _errorMessage = _message(error, 'Favorileriniz yenilenemedi.');
    } finally {
      if (!_isDisposed &&
          sessionId == _sessionId &&
          requestId == _idsRequestId) {
        _isRefreshing = false;
        _notify();
      }
    }
  }

  // Favori listesini sayfalı olarak getirir.

  Future<void> _fetchFavorites({
    bool loadMore = false,
    bool refresh = false,
  }) async {
    if (_isDisposed) return;

    final requestId = ++_listRequestId;
    final page = loadMore ? _currentPage + 1 : 1;

    _isLoading = !loadMore && !refresh;
    _isLoadingMore = loadMore;
    _loadMoreError = null;
    _errorMessage = null;

    _notify();

    try {
      final result = await _repository.getFavoriteAnimals(
        page: page,
        pageSize: _pageSize,
      );

      if (_isDisposed || requestId != _listRequestId) {
        return;
      }

      if (loadMore) {
        final existingIds = _favoriteAnimals
            .map((item) => item.animal.id)
            .toSet();

        final newItems = result.where(
          (item) => existingIds.add(item.animal.id),
        );

        _favoriteAnimals = [..._favoriteAnimals, ...newItems];
      } else {
        _favoriteAnimals = List.of(result);
      }

      _currentPage = page;
      _hasMore = result.length == _pageSize;
    } catch (error) {
      if (_isDisposed || requestId != _listRequestId) {
        return;
      }

      if (loadMore) {
        _loadMoreError = _message(error, 'Diğer favoriler yüklenemedi.');
      } else {
        _errorMessage = _message(error, 'Favorileriniz yüklenemedi.');
      }
    } finally {
      if (!_isDisposed && requestId == _listRequestId) {
        _isLoading = false;
        _isLoadingMore = false;

        _notify();
      }
    }
  }

  // Favori durumunu değiştirir.

  Future<bool> toggleFavorite(String animalId) async {
    final id = animalId.trim();

    if (_isDisposed ||
        !_isInitialized ||
        id.isEmpty ||
        _processingIds.contains(id)) {
      return false;
    }

    final sessionId = _sessionId;
    final wasFavorite = _favoriteAnimalIds.contains(id);

    _processingIds.add(id);
    _actionError = null;

    _notify();

    try {
      if (wasFavorite) {
        await _repository.removeFavorite(id);
      } else {
        await _repository.addFavorite(id);
      }

      if (_isDisposed || sessionId != _sessionId) {
        return false;
      }

      _mutationVersion++;

      if (wasFavorite) {
        _favoriteAnimalIds.remove(id);

        _favoriteAnimals = _favoriteAnimals
            .where((item) => item.animal.id != id)
            .toList();
      } else {
        _favoriteAnimalIds.add(id);
      }

      _notify();

      // Liste daha önce açılmışsa güncel verileri getirir.

      if (_listRequested) {
        await _fetchFavorites(refresh: true);
      }

      return !_isDisposed && sessionId == _sessionId;
    } catch (error) {
      if (_isDisposed || sessionId != _sessionId) {
        return false;
      }

      _actionError = _message(
        error,
        wasFavorite
            ? 'Hayvan favorilerden çıkarılamadı.'
            : 'Hayvan favorilere eklenemedi.',
      );

      return false;
    } finally {
      if (!_isDisposed && sessionId == _sessionId) {
        _processingIds.remove(id);
        _notify();
      }
    }
  }

  // Favori işlem hatasını temizler.

  void clearActionError() {
    if (_isDisposed || _actionError == null) return;

    _actionError = null;
    _notify();
  }

  // Oturum kapatıldığında belleği temizler.

  void reset() {
    if (_isDisposed) return;

    _sessionId++;
    _listRequestId++;
    _idsRequestId++;
    _mutationVersion++;

    _favoriteAnimalIds = {};
    _favoriteAnimals = [];
    _processingIds.clear();

    _isInitialized = false;
    _isInitializing = false;
    _isLoading = false;
    _isRefreshing = false;
    _isLoadingMore = false;
    _hasMore = false;
    _listRequested = false;

    _currentPage = 0;

    _errorMessage = null;
    _loadMoreError = null;
    _actionError = null;

    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;

    _sessionId++;
    _listRequestId++;
    _idsRequestId++;

    super.dispose();
  }
}
