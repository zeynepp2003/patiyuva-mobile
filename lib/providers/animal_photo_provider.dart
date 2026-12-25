// P-6.10 - Hayvan fotoğrafları durum yönetimi

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/animal_photo.dart';
import '../repositories/animal_photo_repository.dart';
import '../repositories/shelter_repository.dart';

class AnimalPhotoProvider extends ChangeNotifier {
  final AnimalPhotoRepository _repository;

  final String animalId;
  final String shelterId;

  AnimalPhotoProvider(
    this._repository, {
    required this.animalId,
    required this.shelterId,
  });

  // Fotoğraf bilgileri
  List<AnimalPhoto> _photos = [];

  Map<String, String> _photoUrls = {};

  Uint8List? _selectedPhoto;

  // İşlem durumları
  bool _isLoading = false;
  bool _isUploading = false;
  bool _isValidating = false;
  bool _isInitialized = false;
  bool _isDisposed = false;
  bool _hasChanges = false;

  String? _deletingPhotoId;
  String? _changingPrimaryId;

  String? _error;
  String? _urlError;

  Timer? _refreshTimer;

  int _requestId = 0;

  // Salt okunur bilgiler
  List<AnimalPhoto> get photos => List.unmodifiable(_photos);

  Map<String, String> get photoUrls => Map.unmodifiable(_photoUrls);

  Uint8List? get selectedPhoto => _selectedPhoto?.asUnmodifiableView();

  bool get hasSelectedPhoto => _selectedPhoto != null;

  bool get hasPhotos => _photos.isNotEmpty;

  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  bool get isValidating => _isValidating;
  bool get isInitialized => _isInitialized;
  bool get hasChanges => _hasChanges;

  String? get deletingPhotoId => _deletingPhotoId;

  String? get changingPrimaryId => _changingPrimaryId;

  String? get error => _error;
  String? get urlError => _urlError;

  bool get isDeleting => _deletingPhotoId != null;

  bool get isChangingPrimary => _changingPrimaryId != null;

  bool get isProcessing =>
      _isUploading || _isValidating || isDeleting || isChangingPrimary;

  bool get canUpload =>
      _isInitialized && !_isLoading && !isProcessing && hasSelectedPhoto;

  // Ana fotoğraf
  AnimalPhoto? get primaryPhoto {
    for (final photo in _photos) {
      if (photo.isPrimary) {
        return photo;
      }
    }

    return null;
  }

  // Fotoğrafın imzalı bağlantısını getirir.
  String? getPhotoUrl(AnimalPhoto photo) {
    return _photoUrls[photo.photoPath];
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // Başlangıç verilerini yükler.
  Future<void> initialize() async {
    if (_isDisposed || _isLoading || _isInitialized) {
      return;
    }

    await loadPhotos();
  }

  // Fotoğraf listesini yeniler.
  Future<void> loadPhotos() async {
    if (_isDisposed || isProcessing || _isLoading) {
      return;
    }

    await _fetchPhotos();
  }

  Future<void> _fetchPhotos() async {
    if (_isDisposed) return;

    final requestId = ++_requestId;

    _refreshTimer?.cancel();

    _isLoading = true;
    _error = null;
    _urlError = null;

    _notify();

    try {
      final result = await _repository.getAnimalPhotos(animalId);

      if (_isDisposed || requestId != _requestId) {
        return;
      }

      _photos = result;

      _isInitialized = true;

      final paths = result.map((photo) => photo.photoPath).toSet();

      _photoUrls.removeWhere((path, url) => !paths.contains(path));

      if (_photos.isEmpty) {
        _photoUrls = {};
        return;
      }

      await _loadPhotoUrls(requestId);
    } catch (error) {
      if (_isDisposed || requestId != _requestId) {
        return;
      }

      _error = _getErrorMessage(
        error,
        'Fotoğraflar yüklenemedi. Lütfen tekrar deneyiniz.',
      );
    } finally {
      if (!_isDisposed && requestId == _requestId) {
        _isLoading = false;

        _scheduleUrlRefresh();

        _notify();
      }
    }
  }

  // Fotoğraf bağlantılarını toplu olarak oluşturur.
  Future<void> _loadPhotoUrls(int requestId) async {
    try {
      final urls = await _repository.getPhotoUrls(
        _photos.map((photo) => photo.photoPath),
      );

      if (_isDisposed || requestId != _requestId) {
        return;
      }

      _photoUrls = Map.of(urls);

      if (_photos.any((photo) => !urls.containsKey(photo.photoPath))) {
        _urlError = 'Bazı fotoğraflar görüntülenemedi.';
      } else {
        _urlError = null;
      }
    } catch (_) {
      if (_isDisposed || requestId != _requestId) {
        return;
      }

      _urlError = 'Fotoğraf bağlantıları oluşturulamadı.';
    }
  }

  // İmzalı bağlantıları yeniler.
  Future<void> refreshPhotoUrls() async {
    if (_isDisposed || _photos.isEmpty) return;

    if (_isLoading || isProcessing) {
      _scheduleUrlRefresh(retry: true);
      return;
    }

    _refreshTimer?.cancel();

    final requestId = ++_requestId;

    await _loadPhotoUrls(requestId);

    if (_isDisposed || requestId != _requestId) {
      return;
    }

    _scheduleUrlRefresh();

    _notify();
  }

  // Bir saatlik bağlantıları 55 dakika sonra yeniler.
  void _scheduleUrlRefresh({bool retry = false}) {
    _refreshTimer?.cancel();

    if (_isDisposed || _photos.isEmpty) return;

    final duration = retry || _urlError != null
        ? const Duration(minutes: 1)
        : const Duration(
            seconds: AnimalPhotoRepository.signedUrlDuration - 300,
          );

    _refreshTimer = Timer(duration, refreshPhotoUrls);
  }

  // Seçilen fotoğrafı doğrular ve önizlemeye hazırlar.
  Future<bool> selectPhoto(Uint8List bytes) async {
    if (_isDisposed || isProcessing || _isLoading) {
      return false;
    }

    _isValidating = true;
    _error = null;

    _notify();

    try {
      final selectedBytes = Uint8List.fromList(bytes);

      await AnimalPhotoRepository.validatePhoto(selectedBytes);

      if (_isDisposed) return false;

      _selectedPhoto = selectedBytes;

      return true;
    } catch (error) {
      _error = _getErrorMessage(error, 'Fotoğraf seçilemedi.');

      return false;
    } finally {
      _isValidating = false;
      _notify();
    }
  }

  // Seçilen fotoğrafı önizlemeden kaldırır.
  void clearSelectedPhoto() {
    if (_isDisposed || isProcessing) return;

    _selectedPhoto = null;
    _error = null;

    _notify();
  }

  // Seçilen fotoğrafı yükler.
  Future<bool> uploadPhoto() async {
    if (_isDisposed || !canUpload) return false;

    final bytes = _selectedPhoto!;

    _isUploading = true;
    _error = null;

    _notify();

    try {
      await _repository.uploadPhoto(
        shelterId: shelterId,
        animalId: animalId,
        bytes: bytes,
      );

      if (_isDisposed) return false;

      _selectedPhoto = null;
      _hasChanges = true;

      await _fetchPhotos();

      return true;
    } catch (error) {
      if (error is AnimalPhotoCleanupException) {
        _hasChanges = true;

        await _fetchPhotos();
      }

      _error = _getErrorMessage(
        error,
        'Fotoğraf yüklenemedi. Lütfen tekrar deneyiniz.',
      );

      return false;
    } finally {
      _isUploading = false;
      _notify();
    }
  }

  // Ana fotoğrafı değiştirir.
  Future<bool> setPrimaryPhoto(String photoId) async {
    if (_isDisposed || isProcessing || _isLoading) {
      return false;
    }

    final exists = _photos.any(
      (photo) => photo.id == photoId && photo.animalId == animalId,
    );

    if (!exists) {
      _error = 'Fotoğraf bulunamadı.';
      _notify();

      return false;
    }

    if (primaryPhoto?.id == photoId) {
      return true;
    }

    _changingPrimaryId = photoId;
    _error = null;

    _notify();

    try {
      await _repository.setPrimaryPhoto(animalId: animalId, photoId: photoId);

      if (_isDisposed) return false;

      _hasChanges = true;

      await _fetchPhotos();

      return true;
    } catch (error) {
      _error = _getErrorMessage(error, 'Ana fotoğraf değiştirilemedi.');

      return false;
    } finally {
      _changingPrimaryId = null;
      _notify();
    }
  }

  // Fotoğrafı siler.
  Future<bool> deletePhoto(String photoId) async {
    if (_isDisposed || isProcessing || _isLoading) {
      return false;
    }

    final exists = _photos.any(
      (photo) => photo.id == photoId && photo.animalId == animalId,
    );

    if (!exists) {
      _error = 'Fotoğraf bulunamadı.';
      _notify();

      return false;
    }

    _deletingPhotoId = photoId;
    _error = null;

    _notify();

    try {
      await _repository.deletePhoto(animalId: animalId, photoId: photoId);

      if (_isDisposed) return false;

      _hasChanges = true;

      await _fetchPhotos();

      return true;
    } catch (error) {
      // Veritabanı kaydı silinmiş ancak Storage
      // temizliği başarısız olmuş olabilir.
      if (error is AnimalPhotoCleanupException) {
        _hasChanges = true;

        await _fetchPhotos();
      }

      _error = _getErrorMessage(
        error,
        'Fotoğraf silinemedi. Lütfen tekrar deneyiniz.',
      );

      return false;
    } finally {
      _deletingPhotoId = null;
      _notify();
    }
  }

  // Kullanıcıya gösterilecek hata mesajları
  String _getErrorMessage(Object error, String fallback) {
    if (error is FormatException) {
      return error.message;
    }

    if (error is AnimalPhotoCleanupException) {
      return error.message;
    }

    if (error is ShelterAccessException) {
      return 'Bu işlem için yetkiniz bulunmamaktadır.';
    }

    if (error is PostgrestException) {
      if (error.code == '42501') {
        return 'Bu işlem için yetkiniz bulunmamaktadır.';
      }

      if (error.code == 'P0002') {
        return 'Fotoğraf bulunamadı.';
      }

      if (error.code == '22023') {
        return 'Geçersiz fotoğraf bilgileri.';
      }

      if (error.code == '23505') {
        return 'Fotoğraf kaydı zaten bulunmaktadır.';
      }
    }

    if (error is StorageException) {
      if (error.statusCode == '403' || error.statusCode == '401') {
        return 'Bu işlem için yetkiniz bulunmamaktadır.';
      }

      if (error.statusCode == '413') {
        return 'Fotoğraf boyutu 5 MB değerini aşamaz.';
      }
    }

    return fallback;
  }

  void clearError() {
    if (_isDisposed || _error == null) return;

    _error = null;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;

    _requestId++;

    _refreshTimer?.cancel();

    _selectedPhoto = null;

    super.dispose();
  }
}
